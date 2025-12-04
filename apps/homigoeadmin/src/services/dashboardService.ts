import { 
  collection, 
  query, 
  where, 
  getDocs, 
  Timestamp,
  orderBy,
  limit 
} from 'firebase/firestore';
import { db } from '@/lib/firebase';
import { ProviderService } from './userService';

export interface DashboardStats {
  totalRevenue: number;
  activeJobs: number;
  onlineProviders: number;
  pendingApprovals: number;
}

export interface BookingTrend {
  date: string;
  count: number;
}

export interface ServiceDistribution {
  name: string;
  value: number;
  percentage: number;
}

/**
 * Fetch dashboard KPI statistics
 */
export async function getDashboardStats(): Promise<DashboardStats> {
  if (!db) {
    // Demo mode - count actual pending approvals from demo data
    const providers = await ProviderService.getProviders({ 
      page: 0, 
      pageSize: 1000 // Get all to count accurately
    });
    const pendingCount = providers.data.filter(p => p.status === 'Pending Approval').length;
    
    return {
      totalRevenue: 45680,
      activeJobs: 23,
      onlineProviders: 47,
      pendingApprovals: pendingCount,
    };
  }

  try {
    // Get current month start date
    const now = new Date();
    const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);
    const monthStartTimestamp = Timestamp.fromDate(monthStart);

    // Query bookings for revenue calculation (completed this month)
    const revenueQuery = query(
      collection(db, 'bookings'),
      where('status', '==', 'completed'),
      where('completedAt', '>=', monthStartTimestamp)
    );
    const revenueSnapshot = await getDocs(revenueQuery);
    const totalRevenue = revenueSnapshot.docs.reduce((sum, doc) => {
      const data = doc.data();
      return sum + (data.totalPrice || 0);
    }, 0);

    // Query active jobs
    const activeJobsQuery = query(
      collection(db, 'bookings'),
      where('status', 'in', ['pending', 'confirmed', 'in_progress'])
    );
    const activeJobsSnapshot = await getDocs(activeJobsQuery);
    const activeJobs = activeJobsSnapshot.size;

    // Query online providers
    const onlineProvidersQuery = query(
      collection(db, 'providers'),
      where('status', '==', 'online')
    );
    const onlineProvidersSnapshot = await getDocs(onlineProvidersQuery);
    const onlineProviders = onlineProvidersSnapshot.size;

    // Query pending provider approvals (status is 'Pending Approval' not verificationStatus)
    const pendingApprovalsQuery = query(
      collection(db, 'providers'),
      where('status', '==', 'Pending Approval')
    );
    const pendingApprovalsSnapshot = await getDocs(pendingApprovalsQuery);
    const pendingApprovals = pendingApprovalsSnapshot.size;

    return {
      totalRevenue: Math.round(totalRevenue),
      activeJobs,
      onlineProviders,
      pendingApprovals,
    };
  } catch (error) {
    console.error('Error fetching dashboard stats:', error);
    // Return demo data on error
    return {
      totalRevenue: 45680,
      activeJobs: 23,
      onlineProviders: 47,
      pendingApprovals: 12,
    };
  }
}

/**
 * Fetch bookings trend for the last 30 days
 */
export async function getBookingsTrend(): Promise<BookingTrend[]> {
  if (!db) {
    // Demo mode - return mock data
    return generateMockBookingsTrend();
  }

  try {
    const now = new Date();
    const thirtyDaysAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000);
    const thirtyDaysAgoTimestamp = Timestamp.fromDate(thirtyDaysAgo);

    const bookingsQuery = query(
      collection(db, 'bookings'),
      where('createdAt', '>=', thirtyDaysAgoTimestamp),
      orderBy('createdAt', 'asc')
    );

    const snapshot = await getDocs(bookingsQuery);
    
    // Group bookings by date
    const bookingsByDate: { [key: string]: number } = {};
    
    snapshot.docs.forEach((doc) => {
      const data = doc.data();
      const date = data.createdAt?.toDate();
      if (date) {
        const dateKey = date.toISOString().split('T')[0];
        bookingsByDate[dateKey] = (bookingsByDate[dateKey] || 0) + 1;
      }
    });

    // Fill in missing dates with 0
    const trend: BookingTrend[] = [];
    for (let i = 29; i >= 0; i--) {
      const date = new Date(now.getTime() - i * 24 * 60 * 60 * 1000);
      const dateKey = date.toISOString().split('T')[0];
      trend.push({
        date: dateKey,
        count: bookingsByDate[dateKey] || 0,
      });
    }

    return trend;
  } catch (error) {
    console.error('Error fetching bookings trend:', error);
    return generateMockBookingsTrend();
  }
}

/**
 * Fetch service distribution data
 */
export async function getServiceDistribution(): Promise<ServiceDistribution[]> {
  if (!db) {
    // Demo mode - return mock data
    return [
      { name: 'Cleaning', value: 45, percentage: 35 },
      { name: 'Plumbing', value: 30, percentage: 23 },
      { name: 'Electrical', value: 25, percentage: 19 },
      { name: 'Carpentry', value: 20, percentage: 15 },
      { name: 'Other', value: 10, percentage: 8 },
    ];
  }

  try {
    const completedBookingsQuery = query(
      collection(db, 'bookings'),
      where('status', '==', 'completed'),
      limit(500) // Limit for performance
    );

    const snapshot = await getDocs(completedBookingsQuery);
    
    // Count bookings by service type
    const serviceCount: { [key: string]: number } = {};
    let total = 0;

    snapshot.docs.forEach((doc) => {
      const data = doc.data();
      const serviceName = data.serviceName || 'Other';
      serviceCount[serviceName] = (serviceCount[serviceName] || 0) + 1;
      total++;
    });

    // Convert to array and calculate percentages
    const distribution: ServiceDistribution[] = Object.entries(serviceCount)
      .map(([name, value]) => ({
        name,
        value,
        percentage: Math.round((value / total) * 100),
      }))
      .sort((a, b) => b.value - a.value)
      .slice(0, 5); // Top 5 services

    return distribution;
  } catch (error) {
    console.error('Error fetching service distribution:', error);
    return [
      { name: 'Cleaning', value: 45, percentage: 35 },
      { name: 'Plumbing', value: 30, percentage: 23 },
      { name: 'Electrical', value: 25, percentage: 19 },
      { name: 'Carpentry', value: 20, percentage: 15 },
      { name: 'Other', value: 10, percentage: 8 },
    ];
  }
}

/**
 * Generate mock bookings trend data for demo mode
 */
function generateMockBookingsTrend(): BookingTrend[] {
  const trend: BookingTrend[] = [];
  const now = new Date();
  
  for (let i = 29; i >= 0; i--) {
    const date = new Date(now.getTime() - i * 24 * 60 * 60 * 1000);
    const dateKey = date.toISOString().split('T')[0];
    // Generate random count between 5 and 25
    const count = Math.floor(Math.random() * 20) + 5;
    trend.push({ date: dateKey, count });
  }
  
  return trend;
}
