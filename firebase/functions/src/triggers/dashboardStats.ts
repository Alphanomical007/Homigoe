/**
 * Firebase Cloud Function: updateDashboardStatsOnBookingChange
 * 
 * This function automatically updates the dashboard statistics cache
 * whenever a booking is created, updated, or deleted.
 * 
 * This ensures the dashboard always shows accurate data while minimizing
 * expensive queries by using incremental updates.
 */

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

interface DashboardStats {
  totalRevenue: number;
  activeJobs: number;
  onlineProviders: number;
  pendingApprovals: number;
  bookingTrends: Array<{ date: string; bookings: number }>;
  servicePopularity: Array<{ name: string; value: number }>;
  lastUpdated: string;
}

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
 * Recalculate complete statistics (fallback method)
 */
async function recalculateAllStats(): Promise<DashboardStats> {
  // Query 'bookings' instead of 'orders'
  const [bookingsSnapshot, usersSnapshot] = await Promise.all([
    db.collection('bookings').get(),
    db.collection('users').get(),
  ]);

  // Calculate Total Revenue
  let totalRevenue = 0;
  bookingsSnapshot.docs.forEach((doc) => {
    const booking = doc.data();
    if (booking.status === 'completed') {
      totalRevenue += getBookingAmount(booking);
    }
  });

  // Count Active Jobs
  const activeJobs = bookingsSnapshot.docs.filter((doc) => {
    const status = doc.data().status;
    return status === 'in_progress' || status === 'confirmed';
  }).length;

  // Count Online Providers
  const onlineProviders = usersSnapshot.docs.filter((doc) => {
    const user = doc.data();
    return user.role === 'provider' && user.isActive === true;
  }).length;

  // Count Pending Approvals
  const pendingApprovals = bookingsSnapshot.docs.filter((doc) => {
    return doc.data().status === 'pending';
  }).length;

  // Calculate Booking Trends (last 30 days)
  const bookingTrends: Array<{ date: string; bookings: number }> = [];
  const today = new Date();

  for (let i = 29; i >= 0; i--) {
    const date = new Date(today);
    date.setDate(date.getDate() - i);
    date.setHours(0, 0, 0, 0);

    const nextDate = new Date(date);
    nextDate.setDate(nextDate.getDate() + 1);

    const dayBookings = bookingsSnapshot.docs.filter((doc) => {
      const data = doc.data();
      // Handle both Timestamp and Date objects
      const createdAt = data.createdAt?.toDate?.() || new Date(data.createdAt || Date.now());
      return createdAt >= date && createdAt < nextDate;
    }).length;

    bookingTrends.push({
      date: date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
      bookings: dayBookings,
    });
  }

  // Calculate Service Popularity
  const serviceCounts = new Map<string, { name: string; count: number }>();

  bookingsSnapshot.docs.forEach((doc) => {
    const data = doc.data();
    // Apps use 'serviceName', 'serviceId'
    const serviceId = data.serviceId || 'unknown';
    const serviceName = data.serviceName || data.service || 'Unknown Service';

    if (serviceId) {
      const current = serviceCounts.get(serviceId);
      if (current) {
        current.count++;
      } else {
        serviceCounts.set(serviceId, { name: serviceName, count: 1 });
      }
    }
  });

  const servicePopularity = Array.from(serviceCounts.values())
    .sort((a, b) => b.count - a.count)
    .slice(0, 5)
    .map((item) => ({ name: item.name, value: item.count }));

  return {
    totalRevenue,
    activeJobs,
    onlineProviders,
    pendingApprovals,
    bookingTrends,
    servicePopularity,
    lastUpdated: new Date().toISOString(),
  };
}

/**
 * Trigger: When a booking is created, updated, or deleted
 * CHANGED: Listening to 'bookings' instead of 'orders'
 */
export const updateDashboardStatsOnBookingChange = functions.firestore
  .document('bookings/{bookingId}')
  .onWrite(async (change: functions.Change<functions.firestore.DocumentSnapshot>, context: functions.EventContext) => {
    const before = change.before.exists ? change.before.data() : null;
    const after = change.after.exists ? change.after.data() : null;

    console.log('📊 Dashboard stats update triggered by booking:', context.params.bookingId);

    try {
      // Get current stats
      const statsRef = db.collection('dashboard_stats').doc('current');
      const currentStatsDoc = await statsRef.get();

      if (!currentStatsDoc.exists) {
        // No cache exists, calculate everything from scratch
        console.log('No cache found, recalculating all stats...');
        const freshStats = await recalculateAllStats();
        await statsRef.set(freshStats);
        console.log('✅ Dashboard stats initialized');
        return;
      }

      const currentStats = currentStatsDoc.data() as DashboardStats;

      // Incremental update logic
      let needsFullRecalc = false;

      // Update Total Revenue (if booking was completed)
      const afterAmount = getBookingAmount(after);
      const beforeAmount = getBookingAmount(before);

      if (after && after.status === 'completed') {
        if (!before || before.status !== 'completed') {
          // Just completed
          currentStats.totalRevenue += afterAmount;
        } else if (before && before.status === 'completed' && afterAmount !== beforeAmount) {
          // Both completed, but amount changed
          currentStats.totalRevenue = currentStats.totalRevenue - beforeAmount + afterAmount;
        }
      } else if (before && before.status === 'completed' && (!after || after.status !== 'completed')) {
        // Was completed, now not (or deleted)
        currentStats.totalRevenue -= beforeAmount;
      }

      // Update Active Jobs count
      const wasActive = before && (before.status === 'in_progress' || before.status === 'confirmed');
      const isActive = after && (after.status === 'in_progress' || after.status === 'confirmed');

      if (isActive && !wasActive) {
        currentStats.activeJobs++;
      } else if (!isActive && wasActive) {
        currentStats.activeJobs--;
      }

      // Update Pending Approvals count
      const wasPending = before && before.status === 'pending';
      const isPending = after && after.status === 'pending';

      if (isPending && !wasPending) {
        currentStats.pendingApprovals++;
      } else if (!isPending && wasPending) {
        currentStats.pendingApprovals--;
      }

      // For booking trends and service popularity, trigger full recalc
      // (These are complex and it's more reliable to recalculate)
      needsFullRecalc = true;

      // Also force full recalc if we suspect drift or simplified logic isn't enough
      // For now, minimizing reads is prioritized for trends/popularity

      if (needsFullRecalc) {
        console.log('Complex stats changed, triggering full recalculation...');
        const freshStats = await recalculateAllStats();
        await statsRef.set(freshStats);
        console.log('✅ Dashboard stats fully recalculated');
      } else {
        // Just update the simple counters
        currentStats.lastUpdated = new Date().toISOString();
        await statsRef.set(currentStats);
        console.log('✅ Dashboard stats incrementally updated');
      }
    } catch (error) {
      console.error('❌ Error updating dashboard stats:', error);
      // Don't throw - we don't want to fail the booking operation
    }
  });

/**
 * Scheduled function: Recalculate stats daily at midnight
 * This ensures long-term accuracy even if incremental updates have drift
 */
export const recalculateDashboardStatsDaily = functions.pubsub
  .schedule('0 0 * * *') // Every day at midnight
  .timeZone('UTC')
  .onRun(async (context) => {
    console.log('📊 Running scheduled dashboard stats recalculation...');

    try {
      const freshStats = await recalculateAllStats();
      await db.collection('dashboard_stats').doc('current').set(freshStats);
      console.log('✅ Daily dashboard stats recalculation complete');
    } catch (error) {
      console.error('❌ Error in daily stats recalculation:', error);
    }
  });
