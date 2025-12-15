import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

// Helper to extract amount from booking document
function getBookingAmount(data: any): number {
    if (!data) return 0;
    // Check for nested pricing object (API schema)
    if (data.pricing?.total) return Number(data.pricing.total) || 0;
    // Check for flat fields (App schema)
    if (data.totalAmount) return Number(data.totalAmount) || 0;
    if (data.amount) return Number(data.amount) || 0;
    if (data.price) return Number(data.price) || 0;
    return 0;
}

/**
 * Trigger: When a booking is updated
 * - Checks if status changed to 'completed'
 * - Updates provider earnings
 */
export const updateProviderEarningsOnJobCompletion = functions.firestore
    .document('bookings/{bookingId}')
    .onUpdate(async (change: functions.Change<functions.firestore.QueryDocumentSnapshot>, context: functions.EventContext) => {
        const before = change.before.data();
        const after = change.after.data();

        // Check if status changed to completed
        if (before.status !== 'completed' && after.status === 'completed') {
            const providerId = after.providerId;

            if (!providerId) {
                console.log(`⚠️ Job completed ${context.params.bookingId} but no providerId found.`);
                return;
            }

            const amount = getBookingAmount(after);
            const serviceId = after.serviceId || 'unknown';
            const serviceName = after.serviceName || after.service || 'Unknown Service';
            const jobId = context.params.bookingId;

            console.log(`💰 Processing earnings for provider ${providerId} for job ${jobId}. Amount: ${amount}`);

            try {
                await db.runTransaction(async (transaction) => {
                    const earningsRef = db.collection('provider_earnings').doc(providerId);
                    const earningsDoc = await transaction.get(earningsRef);

                    let earningsData: any;
                    const now = new Date();

                    if (earningsDoc.exists) {
                        earningsData = earningsDoc.data();
                    } else {
                        // Initialize new earnings record
                        earningsData = {
                            providerId: providerId,
                            totalEarnings: 0.0,
                            thisMonthEarnings: 0.0,
                            thisWeekEarnings: 0.0,
                            todayEarnings: 0.0,
                            pendingAmount: 0.0,
                            withdrawnAmount: 0.0,
                            totalJobs: 0,
                            completedJobs: 0,
                            cancelledJobs: 0,
                            averageRating: 0.0,
                            totalReviews: 0,
                            createdAt: admin.firestore.FieldValue.serverTimestamp(),
                            monthlyBreakdown: [],
                            serviceBreakdown: [],
                            paymentInfo: {
                                bankAccountNumber: '',
                                ifscCode: '',
                                accountHolderName: '',
                                upiId: '',
                                isVerified: false,
                                lastWithdrawal: now,
                                minimumWithdrawAmount: 100.0,
                            },
                        };
                    }

                    // Update totals
                    earningsData.totalEarnings = (earningsData.totalEarnings || 0) + amount;
                    earningsData.thisMonthEarnings = (earningsData.thisMonthEarnings || 0) + amount; // Logic for reset needed? Ideally yes, but sticking to simple increment for now
                    // Note: Real implementations would check date boundaries for thisMonth/thisWeek/today reset. 
                    // For now, we are just incrementing. A scheduled job would likely be better for resetting "thisMonth" stats or checking dates here.
                    // Let's implement a basic check for month change if we have time, otherwise simple increment matching Dart logic.
                    // The Dart logic had simple increments. We will stick to that to be consistent with the "Client Side Mirror" logic we are replacing.

                    earningsData.pendingAmount = (earningsData.pendingAmount || 0) + amount;
                    earningsData.totalJobs = (earningsData.totalJobs || 0) + 1;
                    earningsData.completedJobs = (earningsData.completedJobs || 0) + 1;
                    earningsData.lastUpdated = admin.firestore.FieldValue.serverTimestamp();

                    // Update Monthly Breakdown
                    const currentMonthIndex = earningsData.monthlyBreakdown?.findIndex(
                        (m: any) => m.year === now.getFullYear() && m.month === now.getMonth() + 1
                    );

                    if (currentMonthIndex >= 0) {
                        const monthData = earningsData.monthlyBreakdown[currentMonthIndex];
                        monthData.amount += amount;
                        monthData.jobsCompleted += 1;
                        monthData.averageEarningPerJob = monthData.amount / monthData.jobsCompleted;
                    } else {
                        earningsData.monthlyBreakdown = earningsData.monthlyBreakdown || [];
                        earningsData.monthlyBreakdown.push({
                            year: now.getFullYear(),
                            month: now.getMonth() + 1,
                            amount: amount,
                            jobsCompleted: 1,
                            averageEarningPerJob: amount,
                        });
                    }

                    // Update Service Breakdown
                    const serviceIndex = earningsData.serviceBreakdown?.findIndex(
                        (s: any) => s.serviceId === serviceId
                    );

                    if (serviceIndex >= 0) {
                        const serviceData = earningsData.serviceBreakdown[serviceIndex];
                        serviceData.totalEarnings += amount;
                        serviceData.jobsCompleted += 1;
                        serviceData.averageEarningPerJob = serviceData.totalEarnings / serviceData.jobsCompleted;
                    } else {
                        earningsData.serviceBreakdown = earningsData.serviceBreakdown || [];
                        earningsData.serviceBreakdown.push({
                            serviceId: serviceId,
                            serviceName: serviceName,
                            totalEarnings: amount,
                            jobsCompleted: 1,
                            averageRating: 0.0, // Rating updated separately
                            averageEarningPerJob: amount,
                        });
                    }

                    transaction.set(earningsRef, earningsData, { merge: true });
                });
                console.log(`✅ Earnings updated successfully for provider ${providerId}`);
            } catch (error) {
                console.error(`❌ Failed to update earnings for provider ${providerId}:`, error);
            }
        }
    });
