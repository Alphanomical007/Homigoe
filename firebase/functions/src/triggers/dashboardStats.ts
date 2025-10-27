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

/**
 * Recalculate complete statistics (fallback method)
 */
async function recalculateAllStats(): Promise<DashboardStats> {
  const [ordersSnapshot, usersSnapshot] = await Promise.all([
    db.collection('orders').get(),
    db.collection('users').get(),
  ]);

  // Calculate Total Revenue
  let totalRevenue = 0;
  ordersSnapshot.docs.forEach((doc) => {
    const order = doc.data();
    if (order.status === 'completed' && order.pricing?.total) {
      totalRevenue += Number(order.pricing.total) || 0;
    }
  });

  // Count Active Jobs
  const activeJobs = ordersSnapshot.docs.filter((doc) => {
    const status = doc.data().status;
    return status === 'in_progress' || status === 'confirmed';
  }).length;

  // Count Online Providers
  const onlineProviders = usersSnapshot.docs.filter((doc) => {
    const user = doc.data();
    return user.role === 'provider' && user.isActive === true;
  }).length;

  // Count Pending Approvals
  const pendingApprovals = ordersSnapshot.docs.filter((doc) => {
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

    const dayBookings = ordersSnapshot.docs.filter((doc) => {
      const orderData = doc.data();
      const createdAt = orderData.createdAt?.toDate?.() || new Date(orderData.createdAt);
      return createdAt >= date && createdAt < nextDate;
    }).length;

    bookingTrends.push({
      date: date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
      bookings: dayBookings,
    });
  }

  // Calculate Service Popularity
  const serviceCounts = new Map<string, { name: string; count: number }>();

  ordersSnapshot.docs.forEach((doc) => {
    const order = doc.data();
    const serviceId = order.serviceId;
    const serviceName = order.serviceName || 'Unknown Service';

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
 */
export const updateDashboardStatsOnBookingChange = functions.firestore
  .document('orders/{orderId}')
  .onWrite(async (change, context) => {
    const before = change.before.exists ? change.before.data() : null;
    const after = change.after.exists ? change.after.data() : null;

    console.log('📊 Dashboard stats update triggered by order:', context.params.orderId);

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

      // Update Total Revenue (if order was completed)
      if (after && after.status === 'completed' && after.pricing?.total) {
        if (!before || before.status !== 'completed') {
          currentStats.totalRevenue += Number(after.pricing.total) || 0;
        }
      } else if (before && before.status === 'completed' && before.pricing?.total) {
        if (!after || after.status !== 'completed') {
          currentStats.totalRevenue -= Number(before.pricing.total) || 0;
        }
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
