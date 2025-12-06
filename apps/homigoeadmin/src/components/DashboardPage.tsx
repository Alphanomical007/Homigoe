'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import Grid from '@mui/material/Grid';
import {
  Avatar,
  Box,
  Button,
  Chip,
  Divider,
  IconButton,
  LinearProgress,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  Stack,
  Typography,
  useTheme,
  MenuItem,
  FormControl,
  Theme,
  Select,
  Tooltip,
  Skeleton,
} from '@mui/material';
import {
  Add,
  AttachMoney,
  Bolt,
  CalendarToday,
  CheckCircle,
  CloudDone,
  CloudOff,
  Download,
  EventAvailable,
  MoreVert,
  People,
  SupportAgent,
  Verified,
  WarningAmber,
} from '@mui/icons-material';
import {
  Area,
  AreaChart,
  CartesianGrid,
  Cell,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip as RechartsTooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { collection, limit as fbLimit, onSnapshot, orderBy, query } from 'firebase/firestore';

import DashboardLayout from '@/components/DashboardLayout';
import ProtectedRoute from '@/components/ProtectedRoute';
import KPICard from '@/components/dashboard/KPICard';
import { ParticleCard } from '@/components/react-bits/MagicBento';
import ShinyText from '@/components/react-bits/ShinyText';
import { InfoTooltip } from '@/components/ui/InfoTooltip';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { db } from '@/lib/firebase';

const DashboardPageContent: React.FC = () => {
  const theme = useTheme();
  const [stats, setStats] = useState({
    totalBookings: 0,
    activeProviders: 0,
    totalUsers: 0,
    pendingBookings: 0,
    totalRevenue: 0,
    bookingsToday: 0,
  });
  const [bookingTrendsData, setBookingTrendsData] = useState<{ name: string; bookings: number }[]>([]);
  const [servicePopularityData, setServicePopularityData] = useState<{ name: string; value: number; color: string }[]>([]);
  const [recentActivity, setRecentActivity] = useState<
    Array<{ id: string; label: string; time: string; type: 'success' | 'warning' | 'info' | 'neutral' }>
  >([]);
  const [syncSource, setSyncSource] = useState<'live' | 'offline'>('live');
  const [loading, setLoading] = useState(true);
  const [mounted, setMounted] = useState(false);
  const [bookingDocs, setBookingDocs] = useState<Array<{ createdAt?: { toDate?: () => Date } }>>([]);
  const totalServiceCount = useMemo(
    () => servicePopularityData.reduce((sum, entry) => sum + entry.value, 0),
    [servicePopularityData],
  );
  const bookingsToday = useMemo(
    () => (bookingTrendsData.length ? bookingTrendsData[bookingTrendsData.length - 1].bookings : 0),
    [bookingTrendsData],
  );


  // Advanced Analytics State
  const [dateRange, setDateRange] = useState<'1d' | '7d' | '30d' | '90d'>('7d');

  const dateRangeDays = useMemo(() => {
    switch (dateRange) {
      case '30d':
        return 30;
      case '90d':
        return 90;
      case '1d':
        return 1;
      default:
        return 7;
    }
  }, [dateRange]);

  const buildTrends = useCallback(
    (docs: Array<{ createdAt?: { toDate?: () => Date } }>, days: number) => {
      const lastNDates = Array.from({ length: days }, (_, i) => {
        const d = new Date();
        d.setDate(d.getDate() - i);
        return d.toISOString().split('T')[0];
      }).reverse();

      return lastNDates.map((date) => {
        const dayBookings = docs.filter((doc) => {
          const bookingDate = doc.createdAt?.toDate?.()?.toISOString().split('T')[0];
          return bookingDate === date;
        }).length;
        const dayName = new Date(date).toLocaleDateString('en-US', { weekday: 'short' });
        return { name: dayName, bookings: dayBookings };
      });
    },
    [],
  );

  const csvDataUri = useMemo(() => {
    const headers = ['Date', 'Bookings'];
    const rows = bookingTrendsData.map((d) => [d.name, d.bookings]);
    const csv = [headers, ...rows].map((e) => e.join(',')).join('\n');
    return `data:text/csv;charset=utf-8,${encodeURIComponent(csv)}`;
  }, [bookingTrendsData]);

  const handleExport = () => {
    if (!csvDataUri) return;
    const encodedUri = csvDataUri;
    const link = document.createElement("a");
    link.setAttribute("href", encodedUri);
    link.setAttribute("download", `homigoe_analytics_${dateRange}_${new Date().toISOString().split('T')[0]}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  useEffect(() => {
    const timer = window.setTimeout(() => setMounted(true), 20);
    return () => window.clearTimeout(timer);
  }, []);

  useEffect(() => {
    if (typeof window === 'undefined') return;
    const stored = window.localStorage.getItem('dashboardDateRange');
    if (stored === '1d' || stored === '7d' || stored === '30d' || stored === '90d') {
      setDateRange(stored);
    }
  }, []);

  useEffect(() => {
    if (typeof window === 'undefined') return;
    window.localStorage.setItem('dashboardDateRange', dateRange);
  }, [dateRange]);

  useEffect(() => {
    const loadFallbackData = () => {
      setStats({
        totalBookings: 1280,
        activeProviders: 320,
        totalUsers: 5400,
        pendingBookings: 24,
        totalRevenue: 1825000,
        bookingsToday: 63,
      });
      const fallbackDocs = Array.from({ length: dateRangeDays }, (_, i) => ({
        createdAt: {
          toDate: () => {
            const d = new Date();
            d.setDate(d.getDate() - (dateRangeDays - 1 - i));
            return d;
          },
        },
      } as { createdAt: { toDate: () => Date } }));

      const basePattern = [42, 68, 71, 65, 78, 90, 63];
      const fallbackBookings = fallbackDocs.map((doc, idx) => ({
        createdAt: doc.createdAt,
        bookings: basePattern[idx % basePattern.length],
      }));

      const syntheticDocs = fallbackBookings.flatMap((b) =>
        Array.from({ length: b.bookings }, () => ({ createdAt: b.createdAt } as { createdAt: { toDate: () => Date } })),
      );

      setBookingDocs(syntheticDocs);
      setBookingTrendsData(buildTrends(syntheticDocs, dateRangeDays));
      setServicePopularityData([
        { name: 'Cleaning', value: 120, color: '#3b82f6' },
        { name: 'Plumbing', value: 85, color: '#8b5cf6' },
        { name: 'Electrician', value: 74, color: '#10b981' },
        { name: 'Painting', value: 51, color: '#f59e0b' },
        { name: 'AC Service', value: 44, color: '#ef4444' },
      ]);
      setRecentActivity([
        { id: 'a1', label: '5 bookings completed in the last hour', time: 'Just now', type: 'success' },
        { id: 'a2', label: '2 providers awaiting KYC review', time: '12 min ago', type: 'warning' },
        { id: 'a3', label: 'New support ticket from customer #4581', time: '35 min ago', type: 'info' },
        { id: 'a4', label: 'Scheduled maintenance reminder for tomorrow', time: '1 hr ago', type: 'neutral' },
      ]);
      setSyncSource('offline');
      setLoading(false);
    };

    if (!db) {
      loadFallbackData();
      return undefined;
    }

    setLoading(true);
    setSyncSource('live');

    const bookingsUnsub = onSnapshot(collection(db, 'bookings'), (snapshot) => {
      const totalBookings = snapshot.size;
      const pendingBookings = snapshot.docs.filter((doc) => doc.data().status === 'pending').length;

      let revenue = 0;
      const serviceCounts: Record<string, number> = {};

      snapshot.docs.forEach((doc) => {
        const data = doc.data();
        if (data.status === 'completed' && data.pricing?.total) {
          revenue += Number(data.pricing.total) || 0;
        }
        const serviceName = data.serviceName || 'Other';
        serviceCounts[serviceName] = (serviceCounts[serviceName] || 0) + 1;
      });

      const colors = ['#3b82f6', '#8b5cf6', '#10b981', '#f59e0b', '#ef4444', '#6366f1'];
      const popularityData = Object.entries(serviceCounts)
        .map(([name, value], index) => ({ name, value, color: colors[index % colors.length] }))
        .sort((a, b) => b.value - a.value)
        .slice(0, 5);

      const docs = snapshot.docs.map((doc) => ({ createdAt: doc.data().createdAt }));
      setBookingDocs(docs);
      const trends = buildTrends(docs, dateRangeDays);
      const todaysBookings = trends.length ? trends[trends.length - 1].bookings : 0;

      setServicePopularityData(popularityData);
      setBookingTrendsData(trends);
      setStats((prev) => ({ ...prev, totalBookings, pendingBookings, totalRevenue: revenue, bookingsToday: todaysBookings }));
      setSyncSource('live');
      setLoading(false);
    });

    const activityRef = query(collection(db, 'adminActivity'), orderBy('createdAt', 'desc'), fbLimit(10));
    const activityUnsub = onSnapshot(activityRef, (snapshot) => {
      const items = snapshot.docs.map((doc) => {
        const data = doc.data();
        const createdAt = data.createdAt?.toDate?.() ?? new Date();
        return {
          id: doc.id,
          label: data.label ?? 'Activity',
          time: data.timeLabel ?? createdAt.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
          type: data.type ?? 'info',
        } as { id: string; label: string; time: string; type: 'success' | 'warning' | 'info' | 'neutral' };
      });
      setRecentActivity(items);
    });

    const providersUnsub = onSnapshot(collection(db, 'providers'), (snapshot) => {
      const activeProviders = snapshot.docs.filter((doc) => doc.data().status === 'approved').length;
      setStats((prev) => ({ ...prev, activeProviders }));
    });

    const usersUnsub = onSnapshot(collection(db, 'users'), (snapshot) => {
      setStats((prev) => ({ ...prev, totalUsers: snapshot.size }));
    });

    return () => {
      bookingsUnsub();
      providersUnsub();
      usersUnsub();
      activityUnsub();
    };
  }, [buildTrends, dateRangeDays]);

  useEffect(() => {
    if (!bookingDocs.length) return;
    const recomputed = buildTrends(bookingDocs, dateRangeDays);
    setBookingTrendsData(recomputed);
    setStats((prev) => ({ ...prev, bookingsToday: recomputed.length ? recomputed[recomputed.length - 1].bookings : 0 }));
  }, [bookingDocs, dateRangeDays, buildTrends]);

  const derivedMetrics = useMemo(() => {
    const fulfillmentRate = stats.totalBookings === 0
      ? 0
      : Number((((stats.totalBookings - stats.pendingBookings) / stats.totalBookings) * 100).toFixed(1));
    const avgTicket = stats.totalBookings === 0
      ? 0
      : Math.round(stats.totalRevenue / Math.max(stats.totalBookings, 1));
    const providerCoverage = stats.totalUsers === 0
      ? 0
      : Number(((stats.activeProviders / Math.max(stats.totalUsers, 1)) * 100).toFixed(1));

    return { fulfillmentRate, avgTicket, providerCoverage };
  }, [stats]);

  const syncDescription =
    syncSource === 'live'
      ? 'Realtime Firestore streams are powering the charts and stats.'
      : 'You are viewing cached data. Reconnect to restore live charts.';

  const rangeLabel = useMemo(() => {
    switch (dateRange) {
      case '1d':
        return 'Today';
      case '7d':
        return 'Last 7 days';
      case '30d':
        return 'Last 30 days';
      case '90d':
        return 'Last 3 months';
      default:
        return '';
    }
  }, [dateRange]);

  const fadeIn = (delay = 0): React.CSSProperties => ({
    opacity: mounted ? 1 : 0,
    transform: mounted ? 'translateY(0)' : 'translateY(14px)',
    transition: `opacity 320ms ease ${delay}ms, transform 320ms ease ${delay}ms`,
  });

  return (
    <Box sx={{ color: 'text.primary' }}>
      {loading && <LinearProgress sx={{ mb: 2, borderRadius: 999 }} />}

      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 4 }} style={fadeIn(0)}>
        <Box>
          <Typography variant="h4" sx={{ fontWeight: 800, mb: 1 }}>
            Welcome back, <ShinyText text="Admin" disabled={false} speed={3} className="custom-shiny-text" />
          </Typography>
          <Typography variant="body1" color="text.secondary">
            Here&apos;s what&apos;s happening with your platform today.
          </Typography>
        </Box>
        <Box sx={{ display: { xs: 'none', sm: 'block' }, textAlign: 'right' }}>
          <Stack direction="row" spacing={1.5} alignItems="center" justifyContent="flex-end" sx={{ mb: 1 }}>
            {[
              { label: 'Today', value: '1d' },
              { label: 'Week', value: '7d' },
              { label: 'Month', value: '30d' },
              { label: 'Quarter', value: '90d' },
            ].map((chip) => (
              <Tooltip key={chip.value} title={`Show ${chip.label.toLowerCase()} of bookings`} arrow>
                <Button
                  size="small"
                  variant={dateRange === chip.value ? 'contained' : 'outlined'}
                  onClick={() => setDateRange(chip.value as typeof dateRange)}
                  sx={{ textTransform: 'none' }}
                >
                  {chip.label}
                </Button>
              </Tooltip>
            ))}
            <FormControl size="small" sx={{ minWidth: 120 }}>
              <Select
                value={dateRange}
                onChange={(e) => setDateRange(e.target.value as typeof dateRange)}
                displayEmpty
                inputProps={{ 'aria-label': 'Date Range' }}
                sx={{ bgcolor: 'background.paper' }}
              >
                <MenuItem value="1d">Today</MenuItem>
                <MenuItem value="7d">Last 7 days</MenuItem>
                <MenuItem value="30d">Last 30 days</MenuItem>
                <MenuItem value="90d">Last 3 months</MenuItem>
              </Select>
            </FormControl>
            <Button
              variant="outlined"
              startIcon={<Download />}
              onClick={handleExport}
              sx={{ bgcolor: 'background.paper' }}
            >
              Export CSV
            </Button>
          </Stack>
          <Box sx={{ display: 'flex', justifyContent: 'flex-end', mt: 1 }}>
            <Typography variant="body2" sx={{ fontWeight: 600, color: 'text.secondary', mr: 1 }}>
              {new Date().toLocaleDateString('en-US', {
                weekday: 'long',
                year: 'numeric',
                month: 'long',
                day: 'numeric',
              })}
            </Typography>
            <SyncChip source={syncSource} />
          </Box>
        </Box>
      </Box>

      <Box sx={{ mb: 3 }} style={fadeIn(60)}>
        <ShadcnCallout
          title="Realtime telemetry"
          description={syncDescription}
          icon={<Bolt fontSize="small" />}
          badge={`${syncSource === 'live' ? 'Live' : 'Offline'} sync`}
          tone={syncSource === 'live' ? 'success' : 'warn'}
        />
      </Box>

      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid size={{ xs: 12, sm: 6, lg: 3 }}>
          <KPICard
            title="Total Revenue"
            value={`INR ${stats.totalRevenue.toLocaleString()}`}
            icon={<AttachMoney />}
            trend={{ value: 12.5, isPositive: true }}
            color="#10b981"
            clickable
          />
        </Grid>
        <Grid size={{ xs: 12, sm: 6, lg: 3 }}>
          <KPICard
            title="Total Bookings"
            value={stats.totalBookings}
            icon={<CalendarToday />}
            trend={{ value: 8.2, isPositive: true }}
            color="#3b82f6"
            clickable
          />
        </Grid>
        <Grid size={{ xs: 12, sm: 6, lg: 3 }}>
          <KPICard
            title="Active Providers"
            value={stats.activeProviders}
            icon={<People />}
            trend={{ value: 4.1, isPositive: true }}
            color="#8b5cf6"
            clickable
          />
        </Grid>
        <Grid size={{ xs: 12, sm: 6, lg: 3 }}>
          <KPICard
            title="Pending Bookings"
            value={stats.pendingBookings}
            icon={<WarningAmber />}
            trend={{ value: stats.pendingBookings > 30 ? -3.4 : 3.4, isPositive: stats.pendingBookings <= 30 }}
            color="#f59e0b"
            clickable
          />
        </Grid>
      </Grid>

      <Grid container spacing={3} sx={{ mb: 3 }}>
        <Grid size={{ xs: 12, lg: 8 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ height: 400, padding: 24, borderRadius: 16, ...fadeIn(120) }}
          >
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
              <Stack direction="row" spacing={1} alignItems="center">
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Booking Trends</Typography>
                <InfoTooltip label="7-day rolling view from Firestore; falls back to cached data if offline." />
              </Stack>
              <IconButton size="small"><MoreVert /></IconButton>
            </Box>
            {loading ? (
              <Stack spacing={1} sx={{ mt: 1 }}>
                <Skeleton variant="rectangular" height={240} sx={{ borderRadius: 2 }} />
                <Skeleton variant="text" width={120} />
              </Stack>
            ) : (
              <>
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
                      isAnimationActive
                      animationDuration={720}
                      animationBegin={120}
                    />
                  </AreaChart>
                </ResponsiveContainer>
                <Typography variant="caption" color="text.secondary">{rangeLabel}</Typography>
              </>
            )}
          </ParticleCard>
        </Grid>

        <Grid size={{ xs: 12, lg: 4 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ height: 400, padding: 24, borderRadius: 16, ...fadeIn(140) }}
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
                    isAnimationActive
                    animationDuration={680}
                    animationBegin={160}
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
                  {totalServiceCount.toLocaleString()}
                </Typography>
                <Typography variant="caption" color="text.secondary">Bookings</Typography>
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

      <Grid container spacing={3} sx={{ mt: 0 }}>
        <Grid size={{ xs: 12, md: 6, xl: 4 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ height: '100%', padding: 24, borderRadius: 16, ...fadeIn(180) }}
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
              <Box sx={{ p: 2, borderRadius: 3, bgcolor: 'background.default', border: (t) => `1px solid ${t.palette.divider}` }}>
                <Typography variant="caption" color="text.secondary">Avg. ticket size</Typography>
                <Typography variant="h5" sx={{ fontWeight: 700 }}>
                  INR {derivedMetrics.avgTicket.toLocaleString()}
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
            style={{ height: '100%', padding: 24, borderRadius: 16, ...fadeIn(200) }}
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
            style={{ height: '100%', padding: 24, borderRadius: 16, ...fadeIn(220) }}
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

      <Grid container spacing={3} sx={{ mt: 0 }}>
        <Grid size={{ xs: 12, md: 6 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ padding: 20, borderRadius: 16, ...fadeIn(240) }}
          >
            <Stack direction="row" justifyContent="space-between" alignItems="center" sx={{ mb: 2 }}>
              <Stack direction="row" spacing={1} alignItems="center">
                <Typography variant="h6" sx={{ fontWeight: 700 }}>System Health</Typography>
                <Chip size="small" color="success" label="Live" icon={<CloudDone fontSize="small" />} />
              </Stack>
              <Typography variant="body2" color="text.secondary">Last 5m</Typography>
            </Stack>
            <Stack spacing={2}>
              <MetricProgress label="Uptime" value={99.96} helper="Platform availability" color="success" />
              <MetricProgress label="Error rate" value={0.7} helper="% of requests" color="warning" />
              <MetricProgress label="Latency p95" value={24} helper="~240ms target" color="info" />
            </Stack>
          </ParticleCard>
        </Grid>
        <Grid size={{ xs: 12, md: 6 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ padding: 20, borderRadius: 16, ...fadeIn(260) }}
          >
            <Stack direction="row" justifyContent="space-between" alignItems="center" sx={{ mb: 2 }}>
              <Stack direction="row" spacing={1} alignItems="center">
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Engagement</Typography>
                <Chip size="small" color="info" label="Realtime" icon={<Bolt fontSize="small" />} />
              </Stack>
              <Typography variant="body2" color="text.secondary">Live cohorts</Typography>
            </Stack>
            <Grid container spacing={2}>
              <Grid size={6}>
                <StatMini label="Sessions" value="1,284" delta="3.2%" positive mounted={mounted} delay={280} />
              </Grid>
              <Grid size={6}>
                <StatMini label="Avg. duration" value="6m 12s" delta="1.1%" positive mounted={mounted} delay={300} />
              </Grid>
              <Grid size={6}>
                <StatMini label="Retention" value="68%" delta="0.8%" positive mounted={mounted} delay={320} />
              </Grid>
              <Grid size={6}>
                <StatMini label="CSAT" value="4.6" delta="0.3" positive mounted={mounted} delay={340} />
              </Grid>
            </Grid>
          </ParticleCard>
        </Grid>
      </Grid>

      <Grid container spacing={3} sx={{ mt: 1 }}>
        <Grid size={{ xs: 12, md: 6 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ padding: 22, borderRadius: 16, ...fadeIn(300) }}
          >
            <Stack direction="row" justifyContent="space-between" alignItems="center" sx={{ mb: 2 }}>
              <Stack direction="row" spacing={1} alignItems="center">
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Live Velocity</Typography>
                <Chip size="small" color="success" label="Realtime" icon={<Bolt fontSize="small" />} />
              </Stack>
              <Typography variant="caption" color="text.secondary">Rolling stream</Typography>
            </Stack>
            <Stack spacing={2}>
              <AnimatedStat label="Bookings today" value={bookingsToday} suffix="" color="success.main" />
              <AnimatedStat label="Pending queue" value={stats.pendingBookings} suffix="" color="warning.main" />
              <Box>
                <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 0.5 }}>
                  <Typography variant="body2" color="text.secondary">Completion pace</Typography>
                  <Typography variant="body2" sx={{ fontWeight: 700 }}>{derivedMetrics.fulfillmentRate}%</Typography>
                </Box>
                <LinearProgress
                  variant="determinate"
                  value={Math.min(100, Math.max(0, derivedMetrics.fulfillmentRate))}
                  color="success"
                  sx={{ borderRadius: 999 }}
                />
              </Box>
            </Stack>
          </ParticleCard>
        </Grid>

        <Grid size={{ xs: 12, md: 6 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ padding: 22, borderRadius: 16, ...fadeIn(320) }}
          >
            <Stack direction="row" justifyContent="space-between" alignItems="center" sx={{ mb: 2 }}>
              <Stack direction="row" spacing={1} alignItems="center">
                <Typography variant="h6" sx={{ fontWeight: 700 }}>Revenue Pulse</Typography>
                <Chip size="small" color="info" label="Animated" icon={<AttachMoney fontSize="small" />} />
              </Stack>
              <Typography variant="caption" color="text.secondary">Spark from live flow</Typography>
            </Stack>
            <Stack spacing={1} sx={{ mb: 2 }}>
              <AnimatedStat label="Gross revenue" value={stats.totalRevenue} prefix="INR " color="info.main" />
              <AnimatedStat label="Avg. ticket" value={derivedMetrics.avgTicket} prefix="INR " color="text.primary" />
            </Stack>
            <Box sx={{ height: 140 }}>
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={bookingTrendsData} margin={{ left: 0, right: 0, top: 5, bottom: 0 }}>
                  <defs>
                    <linearGradient id="revenuePulse" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="0%" stopColor="#10b981" stopOpacity={0.36} />
                      <stop offset="100%" stopColor="#10b981" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid strokeDasharray="3 3" stroke={theme.palette.divider} vertical={false} />
                  <XAxis dataKey="name" hide />
                  <YAxis hide domain={[0, 'dataMax + 4']} />
                  <RechartsTooltip
                    contentStyle={{
                      backgroundColor: theme.palette.background.paper,
                      border: `1px solid ${theme.palette.divider}`,
                      borderRadius: 8,
                    }}
                  />
                  <Area type="monotone" dataKey="bookings" stroke="#10b981" strokeWidth={3} fill="url(#revenuePulse)" />
                </AreaChart>
              </ResponsiveContainer>
            </Box>
          </ParticleCard>
        </Grid>
      </Grid>
    </Box>
  );
};

const DashboardPage: React.FC = () => (
  <ProtectedRoute>
    <DashboardLayout>
      <DashboardPageContent />
    </DashboardLayout>
  </ProtectedRoute>
);

export default DashboardPage;

const AnimatedStat = ({
  label,
  value,
  prefix = '',
  suffix = '',
  color = 'text.primary',
}: {
  label: string;
  value: number;
  prefix?: string;
  suffix?: string;
  color?: string;
}) => {
  const [tick, setTick] = useState(0);

  useEffect(() => {
    setTick((prev) => prev + 1);
  }, [value]);

  return (
    <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
      <Typography variant="body2" color="text.secondary">{label}</Typography>
      <Typography
        key={tick}
        variant="h6"
        sx={{
          fontWeight: 800,
          color,
          transition: 'transform 260ms ease, opacity 260ms ease',
        }}
        style={{ transform: 'translateY(0)', opacity: 1 }}
      >
        {prefix}{value.toLocaleString()}{suffix}
      </Typography>
    </Box>
  );
};

const StatMini = ({
  label,
  value,
  delta,
  positive,
  mounted,
  delay = 0,
}: {
  label: string;
  value: string;
  delta: string;
  positive: boolean;
  mounted: boolean;
  delay?: number;
}) => (
  <Box
    sx={{
      p: 2,
      borderRadius: 2,
      bgcolor: 'background.default',
      border: (t) => `1px solid ${t.palette.divider}`,
    }}
    style={{
      opacity: mounted ? 1 : 0,
      transform: mounted ? 'translateY(0)' : 'translateY(10px)',
      transition: `opacity 260ms ease ${delay}ms, transform 260ms ease ${delay}ms`,
    }}
  >
    <Typography variant="caption" color="text.secondary">{label}</Typography>
    <Typography variant="h6" sx={{ fontWeight: 800 }}>{value}</Typography>
    <Typography
      variant="caption"
      sx={{ color: positive ? 'success.main' : 'error.main', fontWeight: 700 }}
    >
      {positive ? '+ ' : '- '}
      {delta}
    </Typography>
  </Box>
);

const MetricProgress = ({
  label,
  value,
  helper,
  color,
}: {
  label: string;
  value: number;
  helper: string;
  color: 'success' | 'info' | 'warning' | 'error';
}) => (
  <Box>
    <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 0.5 }}>
      <Typography variant="body2" color="text.secondary">
        {label}
      </Typography>
      <Typography variant="body2" sx={{ fontWeight: 600 }}>
        {value}%
      </Typography>
    </Box>
    <LinearProgress
      variant="determinate"
      value={Math.min(100, Math.max(0, value))}
      color={color}
      sx={{ borderRadius: 999 }}
    />
    <Typography variant="caption" color="text.secondary">
      {helper}
    </Typography>
  </Box>
);

const getActivityColor = (type: string, theme: Theme): string => {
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
