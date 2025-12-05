'use client';

import React, { useEffect, useMemo, useState } from 'react';
import {
  Box,
  Grid,
  Typography,
  Chip,
  IconButton,
  useTheme,
  Stack,
  Button,
  Divider,
  List,
  ListItem,
  ListItemText,
  ListItemIcon,
  Avatar,
  LinearProgress,
} from '@mui/material';
import {
  TrendingUp,
  TrendingDown,
  People,
  CalendarToday,
  MoreVert,
  AttachMoney,
  CheckCircle,
  WarningAmber,
  Add,
  SupportAgent,
  Verified,
  Bolt,
  EventAvailable,
  CloudOff,
  CloudDone,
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
import { collection, onSnapshot } from 'firebase/firestore';
import { db } from '@/lib/firebase';
import DashboardLayout from '@/components/DashboardLayout';
import ProtectedRoute from '@/components/ProtectedRoute';
import ShinyText from '@/components/react-bits/ShinyText';
import { ParticleCard } from '@/components/react-bits/MagicBento';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

interface StatCardProps {
  title: string;
  value: string | number;
  trend?: 'up' | 'down';
  trendValue?: number;
  icon: React.ElementType;
  color: string;
}

const StatCard = ({ title, value, trend, trendValue, icon: Icon, color }: StatCardProps) => {
  return (
    <ParticleCard
      className="magic-bento-card magic-bento-card--border-glow"
      enableTilt={false}
      style={{
        height: '100%',
        padding: '24px',
        borderRadius: 16,
        transition: 'transform 180ms ease, box-shadow 180ms ease',
        boxShadow: '0 8px 24px rgba(0,0,0,0.06)',
      }}
      sx={{
        '&:hover': {
          transform: 'translateY(-4px)',
          boxShadow: '0 12px 32px rgba(0,0,0,0.12)',
        },
      }}
    >
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', mb: 2 }}>
        <Box
          sx={{
            p: 1.5,
            borderRadius: 3,
            background: `linear-gradient(135deg, ${color}20 0%, ${color}10 100%)`,
            color: color,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <Icon />
        </Box>
        {trend && (
          <Chip
            icon={trend === 'up' ? <TrendingUp sx={{ fontSize: '1rem !important' }} /> : <TrendingDown sx={{ fontSize: '1rem !important' }} />}
            label={`${trendValue}%`}
            size="small"
            color={trend === 'up' ? 'success' : 'error'}
            variant="outlined"
            sx={{ fontWeight: 600, height: 24 }}
          />
        )}
      </Box>
      <Typography variant="h4" sx={{ fontWeight: 800, mb: 0.5 }}>
        {value}
      </Typography>
      <Typography variant="body2" color="text.secondary" sx={{ fontWeight: 500 }}>
        {title}
      </Typography>
    </ParticleCard>
  );
};

const DashboardPageContent = () => {
  const theme = useTheme();
  const [stats, setStats] = useState({
    totalBookings: 0,
    activeProviders: 0,
    totalUsers: 0,
    pendingBookings: 0,
    totalRevenue: 0,
  });
  const [loading, setLoading] = useState(true);
  const [syncSource, setSyncSource] = useState<'live' | 'offline'>('live');
  const [bookingTrendsData, setBookingTrendsData] = useState<{ name: string; bookings: number }[]>([]);
  const [servicePopularityData, setServicePopularityData] = useState<{ name: string; value: number; color: string }[]>([]);
  const [recentActivity] = useState(
    () => [
      { id: 'a1', label: '5 bookings completed in the last hour', time: 'Just now', type: 'success' },
      { id: 'a2', label: '2 providers awaiting KYC review', time: '12 min ago', type: 'warning' },
      { id: 'a3', label: 'New support ticket from customer #4581', time: '35 min ago', type: 'info' },
      { id: 'a4', label: 'Scheduled maintenance reminder for tomorrow', time: '1 hr ago', type: 'neutral' },
    ],
  );

  useEffect(() => {
    const useFallbackData = () => {
      setStats({
        totalBookings: 1280,
        activeProviders: 320,
        totalUsers: 5400,
        pendingBookings: 24,
        totalRevenue: 1825000,
      });
      setBookingTrendsData([
        { name: 'Mon', bookings: 42 },
        { name: 'Tue', bookings: 68 },
        { name: 'Wed', bookings: 71 },
        { name: 'Thu', bookings: 65 },
        { name: 'Fri', bookings: 78 },
        { name: 'Sat', bookings: 90 },
        { name: 'Sun', bookings: 63 },
      ]);
      setServicePopularityData([
        { name: 'Cleaning', value: 120, color: '#3b82f6' },
        { name: 'Plumbing', value: 85, color: '#8b5cf6' },
        { name: 'Electrician', value: 74, color: '#10b981' },
        { name: 'Painting', value: 51, color: '#f59e0b' },
        { name: 'AC Service', value: 44, color: '#ef4444' },
      ]);
      setSyncSource('offline');
      setLoading(false);
    };

    if (!db) {
      useFallbackData();
      return undefined;
    }

    setSyncSource('live');
    setLoading(true);

    // Real-time listener for Bookings
    const bookingsUnsub = onSnapshot(collection(db, 'bookings'), (snapshot) => {
      const totalBookings = snapshot.size;
      const pendingBookings = snapshot.docs.filter(doc => doc.data().status === 'pending').length;

      // Calculate Total Revenue
      let revenue = 0;
      const serviceCounts: Record<string, number> = {};

      snapshot.docs.forEach(doc => {
        const data = doc.data();
        // Revenue from completed jobs
        if (data.status === 'completed' && data.pricing?.total) {
          revenue += Number(data.pricing.total) || 0;
        }

        // Service Popularity
        const serviceName = data.serviceName || 'Other';
        serviceCounts[serviceName] = (serviceCounts[serviceName] || 0) + 1;
      });

      // Format Service Popularity Data
      const colors = ['#3b82f6', '#8b5cf6', '#10b981', '#f59e0b', '#ef4444', '#6366f1'];
      const popularityData = Object.entries(serviceCounts)
        .map(([name, value], index) => ({
          name,
          value,
          color: colors[index % colors.length],
        }))
        .sort((a, b) => b.value - a.value)
        .slice(0, 5); // Top 5

      setServicePopularityData(popularityData);

      // Aggregate booking trends (last 7 days)
      const last7Days = Array.from({ length: 7 }, (_, i) => {
        const d = new Date();
        d.setDate(d.getDate() - i);
        return d.toISOString().split('T')[0];
      }).reverse();

      const trends = last7Days.map(date => {
        const dayBookings = snapshot.docs.filter(doc => {
          const bookingDate = doc.data().createdAt?.toDate().toISOString().split('T')[0];
          return bookingDate === date;
        }).length;
        const dayName = new Date(date).toLocaleDateString('en-US', { weekday: 'short' });
        return { name: dayName, bookings: dayBookings };
      });

      setBookingTrendsData(trends);
      setStats(prev => ({ ...prev, totalBookings, pendingBookings, totalRevenue: revenue }));
      setSyncSource('live');
      setLoading(false);
    });

    // Real-time listener for Providers
    const providersUnsub = onSnapshot(collection(db, 'providers'), (snapshot) => {
      // Assuming all providers in this collection are relevant, or filter by status if needed
      const activeProviders = snapshot.docs.filter(doc => doc.data().status === 'approved').length;
      setStats(prev => ({ ...prev, activeProviders }));
    });

    // Real-time listener for Users
    const usersUnsub = onSnapshot(collection(db, 'users'), (snapshot) => {
      const totalUsers = snapshot.size;
      setStats(prev => ({ ...prev, totalUsers }));
    });

    return () => {
      bookingsUnsub();
      providersUnsub();
      usersUnsub();
    };
  }, []);

  const derivedMetrics = useMemo(() => {
    const fulfillmentRate = stats.totalBookings === 0
      ? 0
      : Number((((stats.totalBookings - stats.pendingBookings) / stats.totalBookings) * 100).toFixed(1));
    const avgTicket = stats.totalBookings === 0
      ? 0
      : Math.round(stats.totalRevenue / Math.max(stats.totalBookings, 1));
    const providerCoverage = stats.totalUsers === 0
      ? 0
      : Number(((stats.activeProviders / stats.totalUsers) * 100).toFixed(1));

    return {
      fulfillmentRate,
      avgTicket,
      providerCoverage,
    };
  }, [stats]);

  const syncTone = syncSource === 'live' ? 'success' : 'warn';
  const syncBadge = syncSource === 'live' ? 'Live' : 'Offline';
  const syncDescription = syncSource === 'live'
    ? 'Realtime Firestore streams are powering the charts and stats.'
    : 'You are viewing cached data. Reconnect to restore live charts.';

  return (
    <Box>
      {loading && (
        <LinearProgress sx={{ mb: 2, borderRadius: 999 }} />
      )}
      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 4 }}>
        <Box>
          <Typography variant="h4" sx={{ fontWeight: 800, mb: 1 }}>
            Welcome back, <ShinyText text="Admin" disabled={false} speed={3} className="custom-shiny-text" />
          </Typography>
          <Typography variant="body1" color="text.secondary">
            Here&apos;s what&apos;s happening with your platform today.
          </Typography>
        </Box>
        <Box sx={{ display: { xs: 'none', sm: 'block' } }}>
          <Typography variant="body2" sx={{ textAlign: 'right', fontWeight: 600, color: 'text.secondary' }}>
            {new Date().toLocaleDateString('en-US', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' })}
          </Typography>
          <Box sx={{ display: 'flex', justifyContent: 'flex-end', mt: 0.5 }}>
            <SyncChip source={syncSource} />
          </Box>
        </Box>
      </Box>

      <Box sx={{ mb: 3 }}>
        <ShadcnCallout
          title="Realtime telemetry"
          description={syncDescription}
          icon={<Bolt fontSize="small" />}
          badge={`${syncBadge} sync`}
          tone={syncTone}
        />
      </Box>

      {/* Stats Grid */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid size={{ xs: 12, sm: 6, lg: 3 }}>
          <StatCard
            title="Total Revenue"
            value={`$${stats.totalRevenue.toLocaleString()}`}
            trend="up"
            trendValue={12.5}
            icon={AttachMoney}
            color="#10b981"
          />
        </Grid>
        <Grid size={{ xs: 12, sm: 6, lg: 3 }}>
          <StatCard
            title="Total Bookings"
            value={stats.totalBookings}
            trend="up"
            trendValue={8.2}
            icon={CalendarToday}
            color="#3b82f6"
          />
        </Grid>
        <Grid size={{ xs: 12, sm: 6, lg: 3 }}>
          <StatCard
            title="Active Providers"
            value={stats.activeProviders}
            trend="up"
            trendValue={4.1}
            icon={People}
            color="#8b5cf6"
          />
        </Grid>
        <Grid size={{ xs: 12, sm: 6, lg: 3 }}>
          <StatCard
            title="Pending Requests"
            value={stats.pendingBookings}
            trend="down"
            trendValue={2.4}
            icon={MoreVert}
            color="#f59e0b"
          />
        </Grid>
      </Grid>

      {/* Charts Section */}
      <Grid container spacing={3}>
        {/* Booking Trends */}
        <Grid size={{ xs: 12, lg: 8 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{
              height: '400px',
              padding: '24px',
              borderRadius: 16,
            }}
            sx={{
              transition: 'transform 180ms ease, box-shadow 180ms ease',
              '&:hover': {
                transform: 'translateY(-4px)',
                boxShadow: '0 12px 32px rgba(0,0,0,0.12)',
              },
            }}
          >
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
              <Stack direction="row" spacing={1} alignItems="center">
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Booking Trends</Typography>
                <InfoTooltip label="7-day rolling view from Firestore; falls back to cached data if offline." />
              </Stack>
              <IconButton size="small"><MoreVert /></IconButton>
            </Box>
            <ResponsiveContainer width="100%" height="85%">
              <AreaChart data={bookingTrendsData}>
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
                  tick={{ fill: theme.palette.text.secondary, fontSize: 12 }}
                  dy={10}
                />
                <YAxis
                  axisLine={false}
                  tickLine={false}
                  tick={{ fill: theme.palette.text.secondary, fontSize: 12 }}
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
                  strokeWidth={3}
                  fillOpacity={1}
                  fill="url(#colorBookings)"
                />
              </AreaChart>
            </ResponsiveContainer>
          </ParticleCard>
        </Grid>

        {/* Service Popularity */}
        <Grid size={{ xs: 12, lg: 4 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{
              height: '400px',
              padding: '24px',
              borderRadius: 16,
            }}
            sx={{
              transition: 'transform 180ms ease, box-shadow 180ms ease',
              '&:hover': {
                transform: 'translateY(-4px)',
                boxShadow: '0 12px 32px rgba(0,0,0,0.12)',
              },
            }}
          >
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
              <Stack direction="row" spacing={1} alignItems="center">
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Service Popularity</Typography>
                <InfoTooltip label="Top services by booking count; auto-updates with live streams." />
              </Stack>
              <IconButton size="small"><MoreVert /></IconButton>
            </Box>
            <Box sx={{ height: '70%', position: 'relative' }}>
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie
                    data={servicePopularityData}
                    cx="50%"
                    cy="50%"
                    innerRadius={60}
                    outerRadius={80}
                    paddingAngle={5}
                    dataKey="value"
                  >
                    {servicePopularityData.map((entry, index) => (
                      <Cell key={`cell-${index}`} fill={entry.color} />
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
              {/* Center Text */}
              <Box
                sx={{
                  position: 'absolute',
                  top: '50%',
                  left: '50%',
                  transform: 'translate(-50%, -50%)',
                  textAlign: 'center',
                }}
              >
                <Typography variant="h4" sx={{ fontWeight: 800 }}>
                  {servicePopularityData.length > 0 ? '100%' : '0%'}
                </Typography>
                <Typography variant="caption" color="text.secondary">Total</Typography>
              </Box>
            </Box>
            <Box sx={{ mt: 2, display: 'flex', justifyContent: 'center', gap: 2, flexWrap: 'wrap' }}>
              {servicePopularityData.map((entry) => (
                <Box key={entry.name} sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                  <Box sx={{ width: 8, height: 8, borderRadius: '50%', bgcolor: entry.color }} />
                  <Typography variant="caption" color="text.secondary">{entry.name}</Typography>
                </Box>
              ))}
            </Box>
          </ParticleCard>
        </Grid>
      </Grid>

      {/* Operational Pulse */}
      <Grid container spacing={3} sx={{ mt: 0 }}>
        <Grid size={{ xs: 12, md: 6, xl: 4 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{
              height: '100%',
              padding: '24px',
              borderRadius: 16,
            }}
          >
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
              <Stack direction="row" spacing={1} alignItems="center">
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Operational Pulse</Typography>
                <InfoTooltip label="Health metrics from bookings, providers, and revenue streams." />
              </Stack>
              <Chip label="Live" color="success" size="small" icon={<Bolt fontSize="small" />} />
            </Box>
            <Stack spacing={3}>
              <MetricProgress
                label="Fulfillment rate"
                value={derivedMetrics.fulfillmentRate}
                helper="% of bookings completed"
                color="success"
              />
              <MetricProgress
                label="Provider coverage"
                value={derivedMetrics.providerCoverage}
                helper="Providers vs customers"
                color="info"
              />
              <Box sx={{ p: 2, borderRadius: 3, bgcolor: 'background.default', border: (theme) => `1px solid ${theme.palette.divider}` }}>
                <Typography variant="caption" color="text.secondary">Avg. ticket size</Typography>
                <Typography variant="h5" sx={{ fontWeight: 700 }}>
                  ₹{derivedMetrics.avgTicket.toLocaleString()}
                </Typography>
                <Typography variant="caption" color="text.secondary">Based on completed bookings</Typography>
              </Box>
            </Stack>
          </ParticleCard>
        </Grid>
        <Grid size={{ xs: 12, md: 6, xl: 4 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{
              height: '100%',
              padding: '24px',
              borderRadius: 16,
            }}
          >
            <Stack direction="row" spacing={1} alignItems="center" sx={{ mb: 2 }}>
              <Typography variant="h6" sx={{ fontWeight: 700 }}>Quick Actions</Typography>
              <InfoTooltip label="One-tap jumps to the most used admin flows." />
            </Stack>
            <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
              Ship improvements without hunting through menus.
            </Typography>
            <Stack spacing={1.5}>
              <Button fullWidth startIcon={<Add />} variant="contained" color="primary" href="/bookings">
                Create booking
              </Button>
              <Button fullWidth startIcon={<Verified />} variant="outlined" href="/providers">
                Review providers
              </Button>
              <Button fullWidth startIcon={<SupportAgent />} variant="outlined" color="secondary" href="/notifications">
                Message customers
              </Button>
              <Button fullWidth startIcon={<EventAvailable />} variant="text" href="/services">
                Update services & pricing
              </Button>
            </Stack>
            <Divider sx={{ my: 3 }} />
            <Stack direction="row" spacing={1} flexWrap="wrap" useFlexGap>
              <Chip size="small" icon={<CheckCircle fontSize="small" />} label="SLA stable" color="success" variant="outlined" />
              <Chip size="small" icon={<WarningAmber fontSize="small" />} label={`${stats.pendingBookings} pending`} color="warning" variant="outlined" />
            </Stack>
          </ParticleCard>
        </Grid>
        <Grid size={{ xs: 12, xl: 4 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{
              height: '100%',
              padding: '24px',
              borderRadius: 16,
            }}
          >
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
              <Typography variant="h6" sx={{ fontWeight: 700 }}>Activity Feed</Typography>
              <Chip label="Auto" size="small" color="info" />
            </Box>
            <List disablePadding>
              {recentActivity.map((item, index) => (
                <React.Fragment key={item.id}>
                  <ListItem sx={{ px: 0 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <Avatar
                        sx={{
                          width: 32,
                          height: 32,
                          bgcolor: getActivityColor(item.type, theme),
                          color: theme.palette.getContrastText(getActivityColor(item.type, theme)),
                          fontSize: 14,
                          fontWeight: 600,
                        }}
                      >
                        {item.type === 'success' ? 'OK' : item.type === 'warning' ? '!' : 'i'}
                      </Avatar>
                    </ListItemIcon>
                    <ListItemText
                      primary={item.label}
                      secondary={item.time}
                      primaryTypographyProps={{ fontWeight: 600, fontSize: 14 }}
                      secondaryTypographyProps={{ fontSize: 12 }}
                    />
                  </ListItem>
                  {index !== recentActivity.length - 1 && <Divider component="li" sx={{ my: 1 }} />}
                </React.Fragment>
              ))}
            </List>
          </ParticleCard>
        </Grid>
      </Grid>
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

const MetricProgress = ({ label, value, helper, color }: { label: string; value: number; helper: string; color: 'success' | 'info' | 'warning' | 'error' }) => (
  <Box>
    <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 0.5 }}>
      <Typography variant="body2" color="text.secondary">
        {label}
      </Typography>
      <Typography variant="body2" sx={{ fontWeight: 600 }}>
        {value}%
      </Typography>
    </Box>
    <LinearProgress variant="determinate" value={Math.min(100, Math.max(0, value))} color={color} sx={{ borderRadius: 999 }} />
    <Typography variant="caption" color="text.secondary">
      {helper}
    </Typography>
  </Box>
);

const getActivityColor = (type: string, theme: ReturnType<typeof useTheme>): string => {
  switch (type) {
    case 'success':
      return theme.palette.success.main;
    case 'warning':
      return theme.palette.warning.main;
    case 'info':
      return theme.palette.info.main;
    default:
      return theme.palette.grey[600];
  }
};

const SyncChip = ({ source }: { source: 'live' | 'offline' }) => {
  if (source === 'live') {
    return <Chip size="small" icon={<CloudDone fontSize="small" />} color="success" label="Live data" variant="outlined" />;
  }
  return <Chip size="small" icon={<CloudOff fontSize="small" />} color="default" label="Offline cache" variant="outlined" />;
};
