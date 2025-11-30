'use client';

import React, { useCallback, useMemo } from 'react';
import {
  Box,
  Typography,
  Chip,
  IconButton,
  useTheme,
  Card,
  CardContent,
  Button,
  Stack,
  Skeleton,
  Alert,
  List,
  ListItem,
  ListItemAvatar,
  ListItemText,
  Avatar,
  Divider,
  Tooltip,
} from '@mui/material';
import {
  TrendingUp,
  TrendingDown,
  People,
  CalendarToday,
  MoreVert,
  Refresh,
  MonetizationOn,
  AccessTime,
} from '@mui/icons-material';
import {
  ResponsiveContainer,
  AreaChart,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip as RechartsTooltip,
  Area,
  PieChart,
  Pie,
  Cell,
} from 'recharts';
import DashboardLayout from '@/components/DashboardLayout';
import ProtectedRoute from '@/components/ProtectedRoute';
import { useRealtimeDashboardStats } from '@/hooks/useRealtimeDashboardStats';

type StatCardProps = {
  title: string;
  value: number | string;
  trend?: 'up' | 'down';
  trendValue?: number;
  icon: React.ElementType;
  color: string;
  loading?: boolean;
  helperText?: string;
  formatValue?: (value: number | string) => string;
};

const StatCard: React.FC<StatCardProps> = ({
  title,
  value,
  trend,
  trendValue,
  icon: Icon,
  color,
  loading,
  helperText,
  formatValue,
}) => {
  const displayValue = formatValue ? formatValue(value) : value;

  return (
    <Card
      elevation={0}
      sx={{
        height: '100%',
        borderRadius: 3,
        border: '1px solid',
        borderColor: 'divider',
      }}
    >
      <CardContent sx={{ p: '16px !important' }}>
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', mb: 1.5 }}>
          <Box
            sx={{
              p: 1,
              borderRadius: 2,
              bgcolor: `${color}15`,
              color: color,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <Icon sx={{ fontSize: '1.25rem' }} />
          </Box>
          {trend && (
            <Chip
              icon={trend === 'up' ? <TrendingUp sx={{ fontSize: '0.875rem !important' }} /> : <TrendingDown sx={{ fontSize: '0.875rem !important' }} />}
              label={`${trendValue}%`}
              size="small"
              color={trend === 'up' ? 'success' : 'error'}
              variant="outlined"
              sx={{ fontWeight: 600, height: 20, fontSize: '0.75rem' }}
            />
          )}
        </Box>
        {loading ? (
          <Skeleton variant="text" width="60%" height={32} sx={{ mb: 0.5 }} />
        ) : (
          <Typography variant="h5" sx={{ fontWeight: 700, mb: 0.25 }}>
            {displayValue}
          </Typography>
        )}
        <Typography variant="body2" color="text.secondary" sx={{ fontWeight: 500, fontSize: '0.8rem' }}>
          {title}
        </Typography>
        {helperText && (
          <Typography variant="caption" color="text.secondary">
            {helperText}
          </Typography>
        )}
      </CardContent>
    </Card>
  );
};

const DashboardPageContent: React.FC = () => {
  const theme = useTheme();
  const {
    stats,
    loading,
    error,
    refresh,
    isRefreshing,
    lastUpdatedLabel,
    dataSource,
  } = useRealtimeDashboardStats();

  const { sourceLabel, sourceTooltip, sourceColor } = useMemo(() => {
    if (dataSource === 'orders') {
      return {
        sourceLabel: 'Orders feed',
        sourceTooltip: 'Stats are coming from the new orders collection.',
        sourceColor: 'success' as const,
      };
    }
    if (dataSource === 'bookings') {
      return {
        sourceLabel: 'Legacy bookings',
        sourceTooltip: 'Orders data unavailable. Falling back to the legacy bookings collection.',
        sourceColor: 'warning' as const,
      };
    }
    return {
      sourceLabel: 'Detecting source…',
      sourceTooltip: 'Waiting for Firestore to publish booking stats.',
      sourceColor: 'default' as const,
    };
  }, [dataSource]);

  const formatCurrency = (value: number | string) =>
    new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(Number(value) || 0);

  const statusBreakdown = [
    {
      label: 'Pending',
      value: stats.pendingBookings,
      color: theme.palette.warning.main,
    },
    {
      label: 'Confirmed',
      value: stats.confirmedBookings,
      color: theme.palette.info.main,
    },
    {
      label: 'In Progress',
      value: stats.inProgressBookings,
      color: theme.palette.primary.main,
    },
    {
      label: 'Completed',
      value: stats.completedBookings,
      color: theme.palette.success.main,
    },
    {
      label: 'Cancelled',
      value: stats.cancelledBookings,
      color: theme.palette.error.main,
    },
  ];

  const handleAlertAction = useCallback((href?: string) => {
    if (!href || typeof window === 'undefined') return;
    window.open(href, '_blank', 'noopener,noreferrer');
  }, []);

  return (
    <Box>
      <Stack direction={{ xs: 'column', md: 'row' }} justifyContent="space-between" alignItems={{ xs: 'flex-start', md: 'center' }} spacing={2} sx={{ mb: 4 }}>
        <Box>
          <Typography variant="h4" sx={{ fontWeight: 800, mb: 1 }}>
            Platform Overview
          </Typography>
          <Typography variant="body1" color="text.secondary">
            Monitor live activity, revenue, and provider performance at a glance.
          </Typography>
        </Box>
        <Stack direction="row" spacing={1} alignItems="center">
          <Tooltip title={sourceTooltip}>
            <Chip
              size="small"
              color={sourceColor}
              variant={sourceColor === 'default' ? 'outlined' : 'filled'}
              label={sourceLabel}
              sx={{ fontWeight: 600 }}
            />
          </Tooltip>
          {lastUpdatedLabel && (
            <Tooltip title="Last updated">
              <Stack direction="row" spacing={0.5} alignItems="center" color="text.secondary" fontSize="0.85rem">
                <AccessTime fontSize="small" />
                <Typography variant="body2">{lastUpdatedLabel}</Typography>
              </Stack>
            </Tooltip>
          )}
          <Button
            variant="outlined"
            startIcon={<Refresh />}
            onClick={refresh}
            disabled={isRefreshing}
          >
            {isRefreshing ? 'Refreshing…' : 'Refresh'}
          </Button>
        </Stack>
      </Stack>

      {error && (
        <Alert severity="error" sx={{ mb: 3 }}>
          {error}
        </Alert>
      )}

      {Boolean(stats.opsAlerts.length) && (
        <Stack spacing={1.5} sx={{ mb: 3 }}>
          {stats.opsAlerts.map((opsAlert) => (
            <Alert
              key={opsAlert.id}
              severity={opsAlert.severity}
              action={opsAlert.actionLabel ? (
                <Button
                  color="inherit"
                  size="small"
                  onClick={() => handleAlertAction(opsAlert.actionHref)}
                >
                  {opsAlert.actionLabel}
                </Button>
              ) : undefined}
            >
              <Typography variant="subtitle2" fontWeight={600}>
                {opsAlert.title}
              </Typography>
              <Typography variant="body2">{opsAlert.description}</Typography>
            </Alert>
          ))}
        </Stack>
      )}

      {/* Stats Grid */}
      <Box
        sx={{
          display: 'grid',
          gap: 3,
          mb: 4,
          gridTemplateColumns: {
            xs: '1fr',
            sm: 'repeat(2, 1fr)',
            lg: 'repeat(4, 1fr)',
          },
        }}
      >
        <Box>
          <StatCard
            title="Total Bookings"
            value={stats.totalBookings}
            trend="up"
            trendValue={8.2}
            icon={CalendarToday}
            color="#3b82f6"
            loading={loading}
            helperText="vs last 7 days"
          />
        </Box>
        <Box>
          <StatCard
            title="Revenue"
            value={stats.revenue}
            trend="up"
            trendValue={5.4}
            icon={MonetizationOn}
            color="#10b981"
            loading={loading}
            formatValue={formatCurrency}
            helperText="All-time"
          />
        </Box>
        <Box>
          <StatCard
            title="Active Providers"
            value={stats.activeProviders}
            trend="up"
            trendValue={4.1}
            icon={People}
            color="#8b5cf6"
            loading={loading}
            helperText="Approved & live"
          />
        </Box>
        <Box>
          <StatCard
            title="Total Users"
            value={stats.totalUsers}
            trend="up"
            trendValue={12.5}
            icon={MoreVert}
            color="#f59e0b"
            loading={loading}
            helperText="Customers & providers"
          />
        </Box>
      </Box>

      <Card
        elevation={0}
        sx={{
          mt: 3,
          mb: 4,
          borderRadius: 3,
          border: '1px solid',
          borderColor: 'divider',
          p: 3,
        }}
      >
        <Stack direction={{ xs: 'column', md: 'row' }} spacing={3} justifyContent="space-between">
          {statusBreakdown.map((status) => (
            <Stack key={status.label} spacing={0.5} alignItems={{ xs: 'flex-start', md: 'center' }}>
              <Typography variant="body2" color="text.secondary">
                {status.label}
              </Typography>
              {loading ? (
                <Skeleton variant="text" width={60} height={32} />
              ) : (
                <Typography variant="h5" sx={{ fontWeight: 700, color: status.color }}>
                  {status.value}
                </Typography>
              )}
            </Stack>
          ))}
        </Stack>
      </Card>

      {/* Charts Section */}
      <Box
        sx={{
          display: 'grid',
          gap: 2,
          gridTemplateColumns: {
            xs: '1fr',
            xl: '2fr 1fr',
          },
        }}
      >
        {/* Booking Trends */}
        <Box>
          <Card
            elevation={0}
            sx={{
              height: '360px',
              borderRadius: 3,
              border: '1px solid',
              borderColor: 'divider',
            }}
          >
            <CardContent sx={{ height: '100%', p: 2 }}>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
                <Typography variant="h6" sx={{ fontWeight: 700, fontSize: '1rem' }}>Booking Trends</Typography>
                <IconButton size="small"><MoreVert /></IconButton>
              </Box>
              {loading ? (
                <Skeleton variant="rounded" height={260} />
              ) : stats.bookingTrends.length ? (
                <ResponsiveContainer width="100%" height="85%">
                  <AreaChart data={stats.bookingTrends}>
                    <defs>
                      <linearGradient id="colorBookings" x1="0" y1="0" x2="0" y2="1">
                        <stop offset="5%" stopColor="#3b82f6" stopOpacity={0.3} />
                        <stop offset="95%" stopColor="#3b82f6" stopOpacity={0} />
                      </linearGradient>
                    </defs>
                    <CartesianGrid strokeDasharray="3 3" stroke={theme.palette.divider} vertical={false} />
                    <XAxis
                      dataKey="name"
                      axisLine={false}
                      tickLine={false}
                      tick={{ fill: theme.palette.text.secondary, fontSize: 11 }}
                      dy={10}
                    />
                    <YAxis
                      axisLine={false}
                      tickLine={false}
                      tick={{ fill: theme.palette.text.secondary, fontSize: 11 }}
                    />
                    <RechartsTooltip
                      contentStyle={{
                        backgroundColor: theme.palette.background.paper,
                        border: `1px solid ${theme.palette.divider}`,
                        borderRadius: 8,
                        boxShadow: theme.shadows[4],
                      }}
                    />
                    <Area
                      type="monotone"
                      dataKey="bookings"
                      stroke="#3b82f6"
                      strokeWidth={2}
                      fillOpacity={1}
                      fill="url(#colorBookings)"
                    />
                  </AreaChart>
                </ResponsiveContainer>
              ) : (
                <Box sx={{ height: 260, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <Typography variant="body2" color="text.secondary">
                    No booking data available yet.
                  </Typography>
                </Box>
              )}
            </CardContent>
          </Card>
        </Box>

        <Stack spacing={2}>
          {/* Service Popularity */}
          <Card
            elevation={0}
            sx={{
              borderRadius: 3,
              border: '1px solid',
              borderColor: 'divider',
            }}
          >
            <CardContent sx={{ height: '100%', p: 3 }}>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Service Popularity</Typography>
                <IconButton size="small"><MoreVert /></IconButton>
              </Box>
              {loading ? (
                <Skeleton variant="rounded" height={200} />
              ) : stats.servicePopularity.length ? (
                <>
                  <Box sx={{ height: 200, position: 'relative' }}>
                    <ResponsiveContainer width="100%" height="100%">
                      <PieChart>
                        <Pie
                          data={stats.servicePopularity}
                          cx="50%"
                          cy="50%"
                          innerRadius={60}
                          outerRadius={80}
                          paddingAngle={4}
                          dataKey="value"
                        >
                          {stats.servicePopularity.map((entry) => (
                            <Cell key={`cell-${entry.name}`} fill={entry.color} />
                          ))}
                        </Pie>
                        <RechartsTooltip
                          contentStyle={{
                            backgroundColor: theme.palette.background.paper,
                            border: `1px solid ${theme.palette.divider}`,
                            borderRadius: 8,
                          }}
                        />
                      </PieChart>
                    </ResponsiveContainer>
                  </Box>
                  <Box sx={{ mt: 2, display: 'flex', justifyContent: 'center', gap: 2, flexWrap: 'wrap' }}>
                    {stats.servicePopularity.map((entry) => (
                      <Box key={entry.name} sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                        <Box sx={{ width: 8, height: 8, borderRadius: '50%', bgcolor: entry.color }} />
                        <Typography variant="caption" color="text.secondary">{entry.name}</Typography>
                      </Box>
                    ))}
                  </Box>
                </>
              ) : (
                <Typography variant="body2" color="text.secondary">
                  Not enough booking data to determine popularity.
                </Typography>
              )}
            </CardContent>
          </Card>

          {/* Recent Activity */}
          <Card
            elevation={0}
            sx={{
              borderRadius: 3,
              border: '1px solid',
              borderColor: 'divider',
            }}
          >
            <CardContent sx={{ p: 3 }}>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Recent Activity</Typography>
                <IconButton size="small"><MoreVert /></IconButton>
              </Box>
              {loading ? (
                <Stack spacing={1.5}>
                  {Array.from({ length: 4 }).map((_, index) => (
                    <Skeleton key={index} variant="rounded" height={48} />
                  ))}
                </Stack>
              ) : stats.recentActivity.length ? (
                <List disablePadding>
                  {stats.recentActivity.map((item, index) => (
                    <React.Fragment key={item.id}>
                      <ListItem disableGutters>
                        <ListItemAvatar>
                          <Avatar sx={{ bgcolor: 'primary.main', color: 'primary.contrastText' }}>
                            {item.title?.charAt(0) || 'S'}
                          </Avatar>
                        </ListItemAvatar>
                        <ListItemText
                          primary={item.title}
                          secondary={item.subtitle}
                        />
                        <Chip label={item.status} size="small" color="default" sx={{ textTransform: 'capitalize' }} />
                      </ListItem>
                      {index < stats.recentActivity.length - 1 && <Divider component="li" sx={{ my: 1 }} />}
                    </React.Fragment>
                  ))}
                </List>
              ) : (
                <Typography variant="body2" color="text.secondary">
                  No recent booking activity.
                </Typography>
              )}
            </CardContent>
          </Card>
        </Stack>
      </Box>
    </Box>
  );
};

const DashboardPage = () => {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <DashboardPageContent />
      </DashboardLayout>
    </ProtectedRoute>
  );
};

export default DashboardPage;
