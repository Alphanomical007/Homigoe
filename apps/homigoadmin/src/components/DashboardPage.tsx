// Rewritten DashboardPage.tsx - Uses efficient cached API for statistics
'use client';

import React, { useCallback, useEffect, useState } from 'react';
import {
  Box,
  CircularProgress,
  Stack,
  Typography,
  Button,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import {
  ResponsiveContainer,
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip as RechartsTooltip,
  PieChart,
  Pie,
  Cell,
} from 'recharts';
import { useAuth } from '@/contexts/AuthContext';
import {
  TrendingUp,
  Briefcase,
  Users,
  Clock,
} from 'react-feather';

const CHART_COLORS = ['#0A84FF', '#5AC8FA', '#34C759', '#AF52DE', '#FF9F0A'];

interface DashboardStats {
  totalRevenue: number;
  activeJobs: number;
  onlineProviders: number;
  pendingApprovals: number;
  bookingTrends: Array<{ date: string; bookings: number }>;
  servicePopularity: Array<{ name: string; value: number }>;
  lastUpdated: string;
}

const GlassPanel = ({ children, sx }: { children: React.ReactNode; sx?: object }) => (
  <Box
    sx={{
      background: 'var(--homigo-surface)',
      border: '1px solid var(--homigo-border)',
      borderRadius: 2,
      boxShadow: 'var(--homigo-shadow-soft)',
      backdropFilter: 'blur(24px)',
      WebkitBackdropFilter: 'blur(24px)',
      overflow: 'hidden',
      ...sx,
    }}
  >
    {children}
  </Box>
);

type IconComponent = React.ComponentType<{ size?: number; color?: string }>;

const MetricCard = ({
  title,
  value,
  icon: Icon,
  color,
  loading,
}: {
  title: string;
  value: number | string;
  icon: IconComponent;
  color: string;
  loading: boolean;
}) => (
  <GlassPanel sx={{ p: 3, flex: 1, minWidth: { xs: '100%', sm: 'calc(50% - 12px)', lg: 'calc(25% - 18px)' } }}>
    <Stack spacing={2}>
      <Stack direction="row" justifyContent="space-between" alignItems="flex-start">
        <Box
          sx={{
            width: 48,
            height: 48,
            borderRadius: '50%',
            bgcolor: alpha(color, 0.12),
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <Icon size={24} color={color} />
        </Box>
      </Stack>
      <Box>
        <Typography variant="body2" color="var(--homigo-text-secondary)" gutterBottom>
          {title}
        </Typography>
        {loading ? (
          <CircularProgress size={20} />
        ) : (
          <Typography variant="h4" fontWeight={700}>
            {typeof value === 'number' ? value.toLocaleString() : value}
          </Typography>
        )}
      </Box>
    </Stack>
  </GlassPanel>
);

const DashboardPage: React.FC = () => {
  const { token, refreshToken } = useAuth();
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [lastFetchTime, setLastFetchTime] = useState<Date | null>(null);

  const fetchDashboardStats = useCallback(async (forceRefresh = false) => {
    try {
      setLoading(true);
      setError(null);

      const performFetch = async (refreshAuthToken: boolean): Promise<void> => {
        const resolvedToken = refreshAuthToken ? await refreshToken() : token || (await refreshToken());
        if (!resolvedToken) {
          throw new Error('Authentication required');
        }

        const url = forceRefresh ? '/api/dashboard-stats?refresh=true' : '/api/dashboard-stats';

        const response = await fetch(url, {
          headers: {
            Authorization: `Bearer ${resolvedToken}`,
            'Content-Type': 'application/json',
          },
        });

        if (response.status === 401 && !refreshAuthToken) {
          console.warn('🔁 Token rejected, attempting refresh...');
          await performFetch(true);
          return;
        }

        if (!response.ok) {
          const errorData = await response.json().catch(() => ({}));
          throw new Error(errorData.message || `Failed to fetch dashboard stats: ${response.status}`);
        }

        const result = await response.json();
        setStats(result.data);
        setLastFetchTime(new Date());
        console.log('✅ Dashboard stats loaded:', result.cached ? '(from cache)' : '(fresh)');
      };

      await performFetch(false);
    } catch (err) {
      console.error('Error fetching dashboard stats:', err);
      setError(err instanceof Error ? err.message : 'Failed to load dashboard statistics');
    } finally {
      setLoading(false);
    }
  }, [token, refreshToken]);

  useEffect(() => {
    fetchDashboardStats();

    // Auto-refresh every 5 minutes
    const interval = setInterval(() => {
      console.log('🔄 Auto-refreshing dashboard stats...');
      fetchDashboardStats();
    }, 5 * 60 * 1000);

    return () => clearInterval(interval);
  }, [fetchDashboardStats]);

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      minimumFractionDigits: 0,
      maximumFractionDigits: 0,
    }).format(amount);
  };

  if (error) {
    return (
      <GlassPanel sx={{ p: 3, borderColor: 'rgba(255,59,48,0.4)', background: 'rgba(255,59,48,0.14)' }}>
        <Typography variant="body1" color="error">
          {error}
        </Typography>
        <Button onClick={() => fetchDashboardStats(true)} sx={{ mt: 2 }}>
          Retry
        </Button>
      </GlassPanel>
    );
  }

  return (
    <Stack spacing={3} sx={{ flexGrow: 1, minHeight: 0, pb: 3 }}>
      {/* Header */}
      <GlassPanel sx={{ p: { xs: 2, md: 3 } }}>
        <Stack
          direction={{ xs: 'column', md: 'row' }}
          alignItems={{ xs: 'flex-start', md: 'center' }}
          justifyContent="space-between"
          spacing={2}
        >
          <Box>
            <Typography variant="h4" fontWeight={700} letterSpacing="-0.03em">
              Dashboard Overview
            </Typography>
            <Typography variant="body1" color="var(--homigo-text-secondary)">
              Real-time marketplace statistics
              {lastFetchTime && ` • Last updated: ${lastFetchTime.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}`}
            </Typography>
          </Box>
          <Button
            variant="outlined"
            onClick={() => fetchDashboardStats(true)}
            disabled={loading}
            sx={{
              borderRadius: 999,
              textTransform: 'none',
              fontWeight: 600,
              px: 2.5,
            }}
          >
            {loading ? <CircularProgress size={20} /> : 'Refresh Data'}
          </Button>
        </Stack>
      </GlassPanel>

      {/* KPI Metrics */}
      <Stack direction="row" flexWrap="wrap" gap={3}>
        <MetricCard
          title="Total Revenue"
          value={stats ? formatCurrency(stats.totalRevenue) : formatCurrency(0)}
          icon={TrendingUp}
          color="#34C759"
          loading={loading}
        />
        <MetricCard
          title="Active Jobs"
          value={stats ? stats.activeJobs : 0}
          icon={Briefcase}
          color="#0A84FF"
          loading={loading}
        />
        <MetricCard
          title="Online Providers"
          value={stats ? stats.onlineProviders : 0}
          icon={Users}
          color="#AF52DE"
          loading={loading}
        />
        <MetricCard
          title="Pending Approvals"
          value={stats ? stats.pendingApprovals : 0}
          icon={Clock}
          color="#FF9F0A"
          loading={loading}
        />
      </Stack>

      {/* Charts */}
      <Stack direction={{ xs: 'column', xl: 'row' }} spacing={3}>
        {/* Booking Trends Chart */}
        <GlassPanel sx={{ p: { xs: 2, md: 3 }, flex: 1 }}>
          <Typography variant="h6" fontWeight={600} gutterBottom>
            Booking Trends
          </Typography>
          <Typography variant="body2" color="var(--homigo-text-secondary)" mb={3}>
            Last 30 days
          </Typography>
          {loading ? (
            <Stack alignItems="center" justifyContent="center" sx={{ minHeight: 300 }}>
              <CircularProgress />
            </Stack>
          ) : stats && stats.bookingTrends.length > 0 ? (
            <ResponsiveContainer width="100%" height={300}>
              <LineChart data={stats.bookingTrends}>
                <CartesianGrid strokeDasharray="3 3" stroke="rgba(60,60,67,0.08)" vertical={false} />
                <XAxis
                  dataKey="date"
                  tickLine={false}
                  axisLine={false}
                  tick={{ fill: 'var(--homigo-text-secondary)', fontSize: 12 }}
                  interval={6}
                />
                <YAxis
                  tickLine={false}
                  axisLine={false}
                  tick={{ fill: 'var(--homigo-text-secondary)', fontSize: 12 }}
                  allowDecimals={false}
                  width={30}
                />
                <RechartsTooltip
                  contentStyle={{
                    borderRadius: 8,
                    border: '1px solid var(--homigo-border)',
                    boxShadow: 'var(--homigo-shadow-soft)',
                    background: 'rgba(255,255,255,0.92)',
                  }}
                  labelStyle={{ color: 'var(--homigo-text-primary)', fontWeight: 600 }}
                />
                <Line
                  type="monotone"
                  dataKey="bookings"
                  stroke="#0A84FF"
                  strokeWidth={3}
                  dot={false}
                  activeDot={{ r: 5, fill: '#0A84FF' }}
                />
              </LineChart>
            </ResponsiveContainer>
          ) : (
            <Stack alignItems="center" justifyContent="center" sx={{ minHeight: 300 }}>
              <Typography variant="body2" color="var(--homigo-text-secondary)">
                No booking data available
              </Typography>
            </Stack>
          )}
        </GlassPanel>

        {/* Service Popularity Chart */}
        <GlassPanel sx={{ p: { xs: 2, md: 3 }, flex: 1 }}>
          <Typography variant="h6" fontWeight={600} gutterBottom>
            Service Popularity
          </Typography>
          <Typography variant="body2" color="var(--homigo-text-secondary)" mb={3}>
            Top 5 services by bookings
          </Typography>
          {loading ? (
            <Stack alignItems="center" justifyContent="center" sx={{ minHeight: 300 }}>
              <CircularProgress />
            </Stack>
          ) : stats && stats.servicePopularity.length > 0 ? (
            <Box>
              <ResponsiveContainer width="100%" height={240}>
                <PieChart>
                  <Pie
                    data={stats.servicePopularity}
                    dataKey="value"
                    nameKey="name"
                    innerRadius={60}
                    outerRadius={90}
                    paddingAngle={4}
                  >
                    {stats.servicePopularity.map((entry, index) => (
                      <Cell key={entry.name} fill={CHART_COLORS[index % CHART_COLORS.length]} />
                    ))}
                  </Pie>
                  <RechartsTooltip
                    contentStyle={{
                      borderRadius: 8,
                      border: '1px solid var(--homigo-border)',
                      boxShadow: 'var(--homigo-shadow-soft)',
                      background: 'rgba(255,255,255,0.92)',
                    }}
                  />
                </PieChart>
              </ResponsiveContainer>
              <Stack spacing={1.5} mt={2}>
                {stats.servicePopularity.map((entry, index) => (
                  <Stack key={entry.name} direction="row" spacing={1.5} alignItems="center">
                    <Box
                      sx={{
                        width: 12,
                        height: 12,
                        borderRadius: '50%',
                        backgroundColor: CHART_COLORS[index % CHART_COLORS.length],
                        flexShrink: 0,
                      }}
                    />
                    <Typography variant="body2" color="var(--homigo-text-secondary)" flex={1}>
                      {entry.name}
                    </Typography>
                    <Typography variant="body2" fontWeight={600}>
                      {entry.value} bookings
                    </Typography>
                  </Stack>
                ))}
              </Stack>
            </Box>
          ) : (
            <Stack alignItems="center" justifyContent="center" sx={{ minHeight: 300 }}>
              <Typography variant="body2" color="var(--homigo-text-secondary)">
                No service data available
              </Typography>
            </Stack>
          )}
        </GlassPanel>
      </Stack>

      {/* Info Panel */}
      <GlassPanel sx={{ p: 3, borderColor: 'rgba(10,132,255,0.3)', background: 'rgba(10,132,255,0.08)' }}>
        <Typography variant="body2" color="rgba(60,60,67,0.85)">
          💡 <strong>Performance Note:</strong> Dashboard statistics are cached for 5 minutes to optimize performance. 
          The system automatically refreshes data, or you can manually refresh using the button above.
        </Typography>
      </GlassPanel>
    </Stack>
  );
};

export default DashboardPage;
