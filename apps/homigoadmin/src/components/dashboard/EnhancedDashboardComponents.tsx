import React from 'react';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { TrendingUp, Users, DollarSign, Calendar } from 'lucide-react';

interface DashboardMetricProps {
  title: string;
  value: string | number;
  description?: string;
  icon?: React.ReactNode;
  trend?: 'up' | 'down' | 'neutral';
  trendValue?: string;
  backgroundColor?: string;
}

/**
 * Enhanced dashboard metric card with modern UI
 * Displays KPI with trend indicators and custom styling
 */
export const EnhancedMetricCard: React.FC<DashboardMetricProps> = ({
  title,
  value,
  description,
  icon,
  trend,
  trendValue,
  backgroundColor = 'bg-blue-50',
}) => {
  const getTrendColor = () => {
    switch (trend) {
      case 'up':
        return 'text-green-600';
      case 'down':
        return 'text-red-600';
      default:
        return 'text-gray-600';
    }
  };

  const getTrendIcon = () => {
    if (trend === 'up') return <TrendingUp className="w-4 h-4" />;
    if (trend === 'down') return <TrendingUp className="w-4 h-4 rotate-180" />;
    return null;
  };

  return (
    <Card className="hover:shadow-lg transition-shadow">
      <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
        <CardTitle className="text-sm font-medium">{title}</CardTitle>
        {icon && <div className={`${backgroundColor} p-2 rounded-lg`}>{icon}</div>}
      </CardHeader>
      <CardContent>
        <div className="text-2xl font-bold">{value}</div>
        {description && (
          <p className="text-xs text-gray-500 mt-1">{description}</p>
        )}
        {trend && trendValue && (
          <div className={`flex items-center gap-1 mt-2 ${getTrendColor()}`}>
            {getTrendIcon()}
            <span className="text-xs font-semibold">{trendValue}</span>
          </div>
        )}
      </CardContent>
    </Card>
  );
};

interface ServiceStatusProps {
  status: 'active' | 'pending' | 'inactive';
  count: number;
}

/**
 * Service status overview card
 */
export const ServiceStatusOverview: React.FC<{ statuses: ServiceStatusProps[] }> = ({ statuses }) => {
  const getStatusColor = (status: string) => {
    switch (status) {
      case 'active':
        return 'bg-green-100 text-green-800';
      case 'pending':
        return 'bg-yellow-100 text-yellow-800';
      case 'inactive':
        return 'bg-gray-100 text-gray-800';
      default:
        return 'bg-gray-100 text-gray-800';
    }
  };

  return (
    <Card>
      <CardHeader>
        <CardTitle>Service Status</CardTitle>
        <CardDescription>Overview of services by status</CardDescription>
      </CardHeader>
      <CardContent>
        <div className="space-y-3">
          {statuses.map((status) => (
            <div key={status.status} className="flex items-center justify-between">
              <Badge className={getStatusColor(status.status)}>
                {status.status.charAt(0).toUpperCase() + status.status.slice(1)}
              </Badge>
              <span className="text-lg font-semibold">{status.count}</span>
            </div>
          ))}
        </div>
      </CardContent>
    </Card>
  );
};

interface RecentActivityProps {
  timestamp: Date;
  action: string;
  user: string;
  status: 'success' | 'warning' | 'error';
}

/**
 * Recent activity feed with timeline
 */
export const ActivityTimeline: React.FC<{ activities: RecentActivityProps[] }> = ({ activities }) => {
  const getStatusColor = (status: string) => {
    switch (status) {
      case 'success':
        return 'border-green-300 bg-green-50';
      case 'warning':
        return 'border-yellow-300 bg-yellow-50';
      case 'error':
        return 'border-red-300 bg-red-50';
      default:
        return 'border-gray-300 bg-gray-50';
    }
  };

  return (
    <Card>
      <CardHeader>
        <CardTitle>Recent Activity</CardTitle>
        <CardDescription>Latest updates and actions</CardDescription>
      </CardHeader>
      <CardContent>
        <div className="space-y-4">
          {activities.map((activity, idx) => (
            <div key={idx} className={`p-3 border-l-4 rounded ${getStatusColor(activity.status)}`}>
              <div className="flex items-center justify-between">
                <span className="font-medium text-sm">{activity.action}</span>
                <span className="text-xs text-gray-500">
                  {activity.timestamp.toLocaleTimeString()}
                </span>
              </div>
              <span className="text-xs text-gray-600 mt-1 block">{activity.user}</span>
            </div>
          ))}
        </div>
      </CardContent>
    </Card>
  );
};

interface ProviderRankingProps {
  providerId: string;
  name: string;
  rating: number;
  completedJobs: number;
  earnings: number;
  trend?: 'up' | 'down';
}

/**
 * Top providers ranking card
 */
export const TopProvidersCard: React.FC<{ providers: ProviderRankingProps[] }> = ({ providers }) => {
  return (
    <Card>
      <CardHeader>
        <CardTitle>Top Performers</CardTitle>
        <CardDescription>Best rated and most active providers</CardDescription>
      </CardHeader>
      <CardContent>
        <div className="space-y-3">
          {providers.map((provider, idx) => (
            <div key={provider.providerId} className="flex items-center justify-between p-2 hover:bg-gray-50 rounded transition">
              <div className="flex items-center gap-3 flex-1">
                <Badge variant="outline" className="font-bold w-8 h-8 flex items-center justify-center">
                  #{idx + 1}
                </Badge>
                <div className="flex-1">
                  <p className="font-medium text-sm">{provider.name}</p>
                  <p className="text-xs text-gray-500">{provider.completedJobs} jobs</p>
                </div>
              </div>
              <div className="text-right">
                <div className="flex items-center gap-1 justify-end">
                  <span className="font-semibold text-sm">⭐ {provider.rating.toFixed(1)}</span>
                  {provider.trend && (
                    <span className={provider.trend === 'up' ? 'text-green-600' : 'text-red-600'}>
                      {provider.trend === 'up' ? '↑' : '↓'}
                    </span>
                  )}
                </div>
                <p className="text-xs text-gray-500">₹{provider.earnings.toLocaleString()}</p>
              </div>
            </div>
          ))}
        </div>
      </CardContent>
    </Card>
  );
};

interface BookingStatsProps {
  total: number;
  pending: number;
  confirmed: number;
  completed: number;
  cancelled: number;
}

/**
 * Booking statistics overview
 */
export const BookingStatsCard: React.FC<{ stats: BookingStatsProps }> = ({ stats }) => {
  const statusItems = [
    { label: 'Total', value: stats.total, color: 'bg-blue-100 text-blue-800' },
    { label: 'Pending', value: stats.pending, color: 'bg-yellow-100 text-yellow-800' },
    { label: 'Confirmed', value: stats.confirmed, color: 'bg-purple-100 text-purple-800' },
    { label: 'Completed', value: stats.completed, color: 'bg-green-100 text-green-800' },
    { label: 'Cancelled', value: stats.cancelled, color: 'bg-red-100 text-red-800' },
  ];

  return (
    <Card>
      <CardHeader>
        <CardTitle>Booking Statistics</CardTitle>
        <CardDescription>Overview of all bookings</CardDescription>
      </CardHeader>
      <CardContent>
        <div className="grid grid-cols-2 gap-3">
          {statusItems.map((item) => (
            <div key={item.label} className={`p-3 rounded text-center ${item.color}`}>
              <p className="text-xs opacity-75 mb-1">{item.label}</p>
              <p className="text-xl font-bold">{item.value}</p>
            </div>
          ))}
        </div>
      </CardContent>
    </Card>
  );
};

/**
 * Revenue summary card with breakdown
 */
export const RevenueSummaryCard: React.FC<{
  totalRevenue: number;
  platformFee: number;
  providerPayouts: number;
  netRevenue: number;
}> = ({ totalRevenue, platformFee, providerPayouts, netRevenue }) => {
  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          <DollarSign className="w-5 h-5" />
          Revenue Summary
        </CardTitle>
      </CardHeader>
      <CardContent>
        <div className="space-y-3">
          <div className="flex justify-between items-center pb-2 border-b">
            <span className="text-sm text-gray-600">Total Revenue</span>
            <span className="font-bold">₹{totalRevenue.toLocaleString()}</span>
          </div>
          <div className="flex justify-between items-center pb-2">
            <span className="text-sm text-gray-600">Platform Fee</span>
            <span className="font-bold text-green-600">+₹{platformFee.toLocaleString()}</span>
          </div>
          <div className="flex justify-between items-center pb-2">
            <span className="text-sm text-gray-600">Provider Payouts</span>
            <span className="font-bold text-red-600">-₹{providerPayouts.toLocaleString()}</span>
          </div>
          <div className="flex justify-between items-center pt-2 border-t border-b bg-blue-50 p-2 rounded">
            <span className="text-sm font-semibold">Net Revenue</span>
            <span className="font-bold text-lg text-blue-600">₹{netRevenue.toLocaleString()}</span>
          </div>
        </div>
      </CardContent>
    </Card>
  );
};
