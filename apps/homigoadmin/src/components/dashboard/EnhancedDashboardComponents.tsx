import React from 'react';
import {
  Card,
  CardContent,
  CardHeader,
  Box,
  Chip,
  Typography,
  Paper,
  Stack,
  Grid,
} from '@mui/material';
import { TrendingUp, TrendingDown, Users, DollarSign, Calendar } from 'react-feather';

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
  backgroundColor = '#dbeafe',
}) => {
  const getTrendColor = () => {
    switch (trend) {
      case 'up':
        return '#16a34a';
      case 'down':
        return '#dc2626';
      default:
        return '#4b5563';
    }
  };

  const getTrendIcon = () => {
    if (trend === 'up') return <TrendingUp size={16} />;
    if (trend === 'down') return <TrendingDown size={16} />;
    return null;
  };

  return (
    <Card
      sx={{
        '&:hover': {
          boxShadow: '0 10px 15px -3px rgba(0, 0, 0, 0.1)',
        },
        transition: 'box-shadow 0.3s ease',
      }}
    >
      <CardHeader
        title={title}
        subheader={description}
        avatar={icon}
        sx={{
          display: 'flex',
          flexDirection: 'row',
          alignItems: 'center',
          justifyContent: 'space-between',
          paddingBottom: 1,
        }}
      />
      <CardContent>
        <Typography variant="h4" component="div" sx={{ fontWeight: 'bold' }}>
          {value}
        </Typography>
        {description && (
          <Typography variant="caption" color="textSecondary" sx={{ marginTop: 1, display: 'block' }}>
            {description}
          </Typography>
        )}
        {trend && trendValue && (
          <Box
            sx={{
              display: 'flex',
              alignItems: 'center',
              gap: 0.5,
              marginTop: 2,
              color: getTrendColor(),
            }}
          >
            {getTrendIcon()}
            <Typography variant="caption" sx={{ fontWeight: 'semibold' }}>
              {trendValue}
            </Typography>
          </Box>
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
        return { backgroundColor: '#dffcf0', color: '#065f46' };
      case 'pending':
        return { backgroundColor: '#fef3c7', color: '#92400e' };
      case 'inactive':
        return { backgroundColor: '#f3f4f6', color: '#374151' };
      default:
        return { backgroundColor: '#f3f4f6', color: '#374151' };
    }
  };

  return (
    <Card>
      <CardHeader
        title="Service Status"
        subheader="Overview of services by status"
      />
      <CardContent>
        <Stack spacing={2}>
          {statuses.map((status) => (
            <Box
              key={status.status}
              sx={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
              }}
            >
              <Chip
                label={status.status.charAt(0).toUpperCase() + status.status.slice(1)}
                sx={getStatusColor(status.status)}
              />
              <Typography variant="h6" sx={{ fontWeight: 'semibold' }}>
                {status.count}
              </Typography>
            </Box>
          ))}
        </Stack>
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
        return { borderLeft: '4px solid #16a34a', backgroundColor: '#f0fdf4' };
      case 'warning':
        return { borderLeft: '4px solid #eab308', backgroundColor: '#fefce8' };
      case 'error':
        return { borderLeft: '4px solid #ef4444', backgroundColor: '#fef2f2' };
      default:
        return { borderLeft: '4px solid #d1d5db', backgroundColor: '#f9fafb' };
    }
  };

  return (
    <Card>
      <CardHeader
        title="Recent Activity"
        subheader="Latest updates and actions"
      />
      <CardContent>
        <Stack spacing={2}>
          {activities.map((activity, idx) => (
            <Paper
              key={idx}
              sx={{
                padding: 2,
                borderRadius: 1,
                ...getStatusColor(activity.status),
              }}
              elevation={0}
            >
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <Typography variant="body2" sx={{ fontWeight: 500 }}>
                  {activity.action}
                </Typography>
                <Typography variant="caption" color="textSecondary">
                  {activity.timestamp.toLocaleTimeString()}
                </Typography>
              </Box>
              <Typography variant="caption" color="textSecondary" sx={{ marginTop: 1, display: 'block' }}>
                {activity.user}
              </Typography>
            </Paper>
          ))}
        </Stack>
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
      <CardHeader
        title="Top Performers"
        subheader="Best rated and most active providers"
      />
      <CardContent>
        <Stack spacing={2}>
          {providers.map((provider, idx) => (
            <Paper
              key={provider.providerId}
              sx={{
                padding: 1.5,
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                '&:hover': { backgroundColor: '#f9fafb' },
                transition: 'background-color 0.2s ease',
              }}
              elevation={0}
            >
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, flex: 1 }}>
                <Chip
                  label={`#${idx + 1}`}
                  variant="outlined"
                  sx={{ fontWeight: 'bold', width: 32, height: 32 }}
                />
                <Box>
                  <Typography variant="body2" sx={{ fontWeight: 500 }}>
                    {provider.name}
                  </Typography>
                  <Typography variant="caption" color="textSecondary">
                    {provider.completedJobs} jobs
                  </Typography>
                </Box>
              </Box>
              <Box sx={{ textAlign: 'right' }}>
                <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 0.5 }}>
                  <Typography variant="body2" sx={{ fontWeight: 600 }}>
                    ⭐ {provider.rating.toFixed(1)}
                  </Typography>
                  {provider.trend && (
                    <Typography
                      variant="body2"
                      sx={{
                        color: provider.trend === 'up' ? '#16a34a' : '#dc2626',
                      }}
                    >
                      {provider.trend === 'up' ? '↑' : '↓'}
                    </Typography>
                  )}
                </Box>
                <Typography variant="caption" color="textSecondary">
                  ₹{provider.earnings.toLocaleString()}
                </Typography>
              </Box>
            </Paper>
          ))}
        </Stack>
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
    { label: 'Total', value: stats.total, color: '#dbeafe', textColor: '#1e40af' },
    { label: 'Pending', value: stats.pending, color: '#fef3c7', textColor: '#92400e' },
    { label: 'Confirmed', value: stats.confirmed, color: '#e9d5ff', textColor: '#5b21b6' },
    { label: 'Completed', value: stats.completed, color: '#dffcf0', textColor: '#065f46' },
    { label: 'Cancelled', value: stats.cancelled, color: '#fee2e2', textColor: '#991b1b' },
  ];

  return (
    <Card>
      <CardHeader
        title="Booking Statistics"
        subheader="Overview of all bookings"
      />
      <CardContent>
        <Grid container spacing={2}>
          {statusItems.map((item) => (
            <Grid key={item.label} sx={{ width: { xs: '50%', sm: '33.33%' }, mb: 2 }}>
              <Paper
                sx={{
                  padding: 2,
                  textAlign: 'center',
                  backgroundColor: item.color,
                  color: item.textColor,
                  borderRadius: 1,
                }}
                elevation={0}
              >
                <Typography variant="caption" sx={{ opacity: 0.75, display: 'block', marginBottom: 1 }}>
                  {item.label}
                </Typography>
                <Typography variant="h6" sx={{ fontWeight: 'bold' }}>
                  {item.value}
                </Typography>
              </Paper>
            </Grid>
          ))}
        </Grid>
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
      <CardHeader
        title={
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <DollarSign size={20} />
            Revenue Summary
          </Box>
        }
      />
      <CardContent>
        <Stack spacing={2}>
          <Box
            sx={{
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              paddingBottom: 1,
              borderBottom: '1px solid #e5e7eb',
            }}
          >
            <Typography variant="body2" color="textSecondary">
              Total Revenue
            </Typography>
            <Typography variant="body2" sx={{ fontWeight: 'bold' }}>
              ₹{totalRevenue.toLocaleString()}
            </Typography>
          </Box>
          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <Typography variant="body2" color="textSecondary">
              Platform Fee
            </Typography>
            <Typography variant="body2" sx={{ fontWeight: 'bold', color: '#16a34a' }}>
              +₹{platformFee.toLocaleString()}
            </Typography>
          </Box>
          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <Typography variant="body2" color="textSecondary">
              Provider Payouts
            </Typography>
            <Typography variant="body2" sx={{ fontWeight: 'bold', color: '#dc2626' }}>
              -₹{providerPayouts.toLocaleString()}
            </Typography>
          </Box>
          <Paper
            sx={{
              padding: 2,
              marginTop: 1,
              backgroundColor: '#dbeafe',
              color: '#1e40af',
              borderTop: '1px solid #93c5fd',
              borderBottom: '1px solid #93c5fd',
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
            }}
            elevation={0}
          >
            <Typography variant="body2" sx={{ fontWeight: 600 }}>
              Net Revenue
            </Typography>
            <Typography variant="h6" sx={{ fontWeight: 'bold' }}>
              ₹{netRevenue.toLocaleString()}
            </Typography>
          </Paper>
        </Stack>
      </CardContent>
    </Card>
  );
};
