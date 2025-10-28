import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

/**
 * Updates provider statistics when bookings are completed
 * Triggered by Firestore write on bookings collection
 */
export const updateProviderStats = functions
  .region('asia-south1')
  .firestore.document('bookings/{bookingId}')
  .onWrite(async (change: any, context: any) => {
    const bookingData = change.after.data();
    
    // Only process completed bookings
    if (!bookingData || bookingData.status !== 'completed') {
      return;
    }

    // Check if this is a status change to completed
    const wasCompleted = change.before.exists && 
                         change.before.data()?.status === 'completed';
    
    if (wasCompleted) {
      return; // Already processed
    }

    const { providerId, totalPrice = 0, scheduledDate } = bookingData;

    try {
      const db = admin.firestore();
      const providerRef = db.collection('providers').doc(providerId);
      const statsRef = db.collection('analytics').doc(`provider_${providerId}`);

      // Update provider's total completed jobs and revenue
      await providerRef.update({
        'stats.completedJobs': admin.firestore.FieldValue.increment(1),
        'stats.totalRevenue': admin.firestore.FieldValue.increment(totalPrice),
        'stats.lastJobDate': admin.firestore.FieldValue.serverTimestamp(),
      });

      // Update detailed analytics
      const month = scheduledDate?.toDate?.()?.toISOString().slice(0, 7) || 
                    new Date().toISOString().slice(0, 7);
      
      const statsDoc = await statsRef.get();
      const currentStats = statsDoc.data() || {};
      
      const monthlyData = currentStats.monthly || {};
      const currentMonthData = monthlyData[month] || {
        completedJobs: 0,
        revenue: 0,
        avgRating: 0,
      };

      monthlyData[month] = {
        completedJobs: (currentMonthData.completedJobs || 0) + 1,
        revenue: (currentMonthData.revenue || 0) + totalPrice,
        avgRating: currentMonthData.avgRating || 0,
      };

      await statsRef.set({
        providerId,
        monthly: monthlyData,
        totalCompletedJobs: admin.firestore.FieldValue.increment(1),
        totalRevenue: admin.firestore.FieldValue.increment(totalPrice),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      }, { merge: true });

      functions.logger.log(`Updated stats for provider: ${providerId}`);
    } catch (error) {
      functions.logger.error('Error updating provider stats:', error);
    }
  });
