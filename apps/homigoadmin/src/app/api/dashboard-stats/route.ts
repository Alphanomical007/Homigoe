import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

/**
 * Dashboard Statistics API
 * 
 * This endpoint provides cached statistics for the dashboard to improve performance.
 * Statistics are stored in a 'dashboard_stats' collection and updated periodically
 * or when significant events occur (new bookings, status changes, etc.)
 * 
 * Stats cached:
 * - Total revenue
 * - Active jobs count
 * - Online providers count
 * - Pending approvals count
 * - Booking trends (last 30 days)
 * - Service popularity
 */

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
 * Calculate fresh statistics from Firestore collections
 */
async function calculateFreshStats(): Promise<DashboardStats> {
  if (!firebaseAdminDb) {
    throw new Error('Firestore is not available');
  }

  // Fetch all necessary data in parallel
  const [ordersSnapshot, usersSnapshot, servicesSnapshot] = await Promise.all([
    firebaseAdminDb.collection('orders').get(),
    firebaseAdminDb.collection('users').get(),
    firebaseAdminDb.collection('services').get(),
  ]);

  // Calculate Total Revenue (from completed orders)
  let totalRevenue = 0;
  ordersSnapshot.docs.forEach((doc) => {
    const order = doc.data();
    if (order.status === 'completed' && order.pricing?.total) {
      totalRevenue += Number(order.pricing.total) || 0;
    }
  });

  // Count Active Jobs (in_progress + confirmed)
  const activeJobs = ordersSnapshot.docs.filter((doc) => {
    const status = doc.data().status;
    return status === 'in_progress' || status === 'confirmed';
  }).length;

  // Count Online Providers (active providers)
  const onlineProviders = usersSnapshot.docs.filter((doc) => {
    const user = doc.data();
    return user.role === 'provider' && user.isActive === true;
  }).length;

  // Count Pending Approvals (pending orders)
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

  // Calculate Service Popularity (top 5 services by booking count)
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
 * Get cached stats or calculate fresh if stale
 */
async function getStats(forceRefresh = false): Promise<DashboardStats> {
  if (!firebaseAdminDb) {
    throw new Error('Firestore is not available');
  }

  const statsDocRef = firebaseAdminDb.collection('dashboard_stats').doc('current');
  
  if (!forceRefresh) {
    const statsDoc = await statsDocRef.get();
    
    if (statsDoc.exists) {
      const cachedStats = statsDoc.data() as DashboardStats;
      const lastUpdated = new Date(cachedStats.lastUpdated);
      const now = new Date();
      
      // Cache is valid for 5 minutes
      const cacheAgeMinutes = (now.getTime() - lastUpdated.getTime()) / (1000 * 60);
      
      if (cacheAgeMinutes < 5) {
        console.log('[dashboard-stats] Returning cached stats (age: %d minutes)', Math.round(cacheAgeMinutes));
        return cachedStats;
      }
    }
  }

  // Calculate fresh stats
  console.log('[dashboard-stats] Calculating fresh stats...');
  const freshStats = await calculateFreshStats();
  
  // Update cache
  await statsDocRef.set(freshStats);
  console.log('[dashboard-stats] Cache updated');
  
  return freshStats;
}

export async function GET(request: NextRequest) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const { searchParams } = request.nextUrl;
    const forceRefresh = searchParams.get('refresh') === 'true';

    const stats = await getStats(forceRefresh);

    return NextResponse.json({
      success: true,
      data: stats,
      cached: !forceRefresh,
    });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[dashboard-stats][GET]', error);
    return NextResponse.json(
      { message: 'Failed to load dashboard statistics' },
      { status: 500 }
    );
  }
}

/**
 * POST endpoint to manually refresh stats cache
 */
export async function POST(request: NextRequest) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const freshStats = await calculateFreshStats();
    
    await firebaseAdminDb.collection('dashboard_stats').doc('current').set(freshStats);

    return NextResponse.json({
      success: true,
      message: 'Dashboard statistics refreshed',
      data: freshStats,
    });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[dashboard-stats][POST]', error);
    return NextResponse.json(
      { message: 'Failed to refresh dashboard statistics' },
      { status: 500 }
    );
  }
}
