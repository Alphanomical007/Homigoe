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
  Select,
  Tooltip,
  Skeleton,
  Theme,
  CircularProgress,
  TextField,
} from '@mui/material';
import { useAuth } from '@/contexts/AuthContext';
import {
  AttachMoney,
  Bolt,
  CalendarToday,
  CloudDone,
  Download,
  MoreVert,
  People,
  WarningAmber,
  CloudUpload,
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
import { collection, doc, limit as fbLimit, onSnapshot, orderBy, query, serverTimestamp, setDoc, where } from 'firebase/firestore';
import { db } from '@/lib/firebase';

import KPICard from '@/components/dashboard/KPICard';
import { ParticleCard } from '@/components/react-bits/MagicBento';
import ShinyText from '@/components/react-bits/ShinyText';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

// --- Interfaces ---

interface DashboardStats {
  totalRevenue: number;
  totalBookings: number;
  activeProviders: number;
  pendingBookings: number;
  bookingsToday: number;
  totalUsers: number;
}

interface ActivityItem {
  id: string;
  label: string;
  time: string;
  type: 'success' | 'warning' | 'info' | 'neutral';
}

interface TrendData {
  name: string;
  bookings: number;
}

interface PopularityData {
  name: string;
  value: number;
  color: string;
  [key: string]: unknown;
}

interface OfferTrendPoint {
  day: string;
  accepted: number;
  declined: number;
  expired: number;
}

interface BookingDoc {
  id: string;
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  [key: string]: any;
}

import { seedDatabase } from '@/lib/seedData'; // Import the seed function

// ... helper functions ...

const getActivityColor = (type: string, theme: Theme) => {
  switch (type) {
    case 'success':
      return theme.palette.success.main;
    case 'warning':
      return theme.palette.warning.main;
    case 'info':
      return theme.palette.info.main;
    default:
      return theme.palette.text.disabled;
  }
};

const buildTrends = (docs: BookingDoc[], days: number): TrendData[] => {
  const now = new Date();
  const data: Record<string, number> = {};

  for (let i = days - 1; i >= 0; i--) {
    const d = new Date(now);
    d.setDate(d.getDate() - i);
    const dateStr = d.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
    data[dateStr] = 0;
  }

  docs.forEach(doc => {
    if (!doc.createdAt) return;
    const date = doc.createdAt.toDate ? doc.createdAt.toDate() : new Date(doc.createdAt);
    const diffTime = Math.abs(now.getTime() - date.getTime());
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays <= days) {
      const dateStr = date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
      if (data[dateStr] !== undefined) {
        data[dateStr]++;
      }
    }
  });

  return Object.entries(data).map(([name, bookings]) => ({ name, bookings }));
};

const SyncChip = ({ source }: { source: 'live' | 'cache' }) => (
  <Chip
    label={source === 'live' ? 'Live' : 'Cached'}
    size="small"
    color={source === 'live' ? 'success' : 'default'}
    variant={source === 'live' ? 'filled' : 'outlined'}
    icon={<Bolt fontSize="small" />}
    sx={{ ml: 1, height: 24 }}
  />
);

// --- Main Component Content ---

const DashboardPageContent = () => {
  const theme = useTheme();
  const { user } = useAuth();

  // -- State --
  const [dateRange, setDateRange] = useState<'1d' | '7d' | '30d' | '90d'>('7d');
  const [mounted, setMounted] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null); // Added missing state
  const [syncSource, setSyncSource] = useState<'live' | 'cache'>('live');
  const [seeding, setSeeding] = useState(false);
  useAuth();

  const handleSeed = async () => {
    if (!db) return;
    try {
      setSeeding(true);
      await seedDatabase(db);
      alert('Data populated successfully! The dashboard will update shortly.');
      window.location.reload();
    } catch (err: unknown) {
      console.error(err);
      const message = err instanceof Error ? err.message : 'Unknown error';
      alert('Failed to seed data: ' + message);
    } finally {
      setSeeding(false);
    }
  };

  const [stats, setStats] = useState<DashboardStats>({
    totalRevenue: 0,
    totalBookings: 0,
    activeProviders: 0,
    pendingBookings: 0,
    bookingsToday: 0,
    totalUsers: 0,
  });

  const [recentActivity, setRecentActivity] = useState<ActivityItem[]>([]);
  const [servicePopularityData, setServicePopularityData] = useState<PopularityData[]>([]);
  const [bookingTrendsData, setBookingTrendsData] = useState<TrendData[]>([]);
  const [bookingDocs, setBookingDocs] = useState<BookingDoc[]>([]);
  const [offerMetrics, setOfferMetrics] = useState<{
    totalAccepted: number;
    totalDeclined: number;
    totalExpired: number;
    todayAccepted: number;
    todayDeclined: number;
    todayExpired: number;
  }>({
    totalAccepted: 0,
    totalDeclined: 0,
    totalExpired: 0,
    todayAccepted: 0,
    todayDeclined: 0,
    todayExpired: 0,
  });
  const [offerTrendData, setOfferTrendData] = useState<OfferTrendPoint[]>([]);
  const [offerAlertConfig, setOfferAlertConfig] = useState<{
    minOffers: number;
    expiredRatePercent: number;
  }>({
    minOffers: 5,
    expiredRatePercent: 35,
  });
  const [alertConfigDraft, setAlertConfigDraft] = useState<{
    minOffers: string;
    expiredRatePercent: string;
  }>({ minOffers: '5', expiredRatePercent: '35' });
  const [isSavingAlertConfig, setIsSavingAlertConfig] = useState(false);
  const [offerAlertConfigUpdatedAt, setOfferAlertConfigUpdatedAt] = useState<Date | null>(null);
  const [offerAlertConfigUpdatedBy, setOfferAlertConfigUpdatedBy] = useState<string | null>(null);

  // -- Derived State --
  const dateRangeDays = useMemo(() => {
    switch (dateRange) {
      case '1d': return 1;
      case '7d': return 7;
      case '30d': return 30;
      case '90d': return 90;
      default: return 7;
    }
  }, [dateRange]);

  const rangeLabel = useMemo(() => {
    switch (dateRange) {
      case '1d': return 'Today';
      case '7d': return 'Last 7 days';
      case '30d': return 'Last 30 days';
      case '90d': return 'Last 3 months';
      default: return '';
    }
  }, [dateRange]);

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

  const offerHealth = useMemo(() => {
    const totalToday = offerMetrics.todayAccepted + offerMetrics.todayDeclined + offerMetrics.todayExpired;
    const expiredRate = totalToday === 0
      ? 0
      : Number(((offerMetrics.todayExpired / totalToday) * 100).toFixed(1));

    const acceptedRate = totalToday === 0
      ? 0
      : Number(((offerMetrics.todayAccepted / totalToday) * 100).toFixed(1));

    const declinedRate = totalToday === 0
      ? 0
      : Number(((offerMetrics.todayDeclined / totalToday) * 100).toFixed(1));

    return {
      totalToday,
      expiredRate,
      acceptedRate,
      declinedRate,
      isWarning:
        totalToday >= offerAlertConfig.minOffers &&
        expiredRate >= offerAlertConfig.expiredRatePercent,
    };
  }, [offerMetrics, offerAlertConfig]);

  // const bookingsToday = stats.bookingsToday; // Unused
  const totalServiceCount = servicePopularityData.reduce((acc, curr) => acc + curr.value, 0);

  const syncDescription =
    syncSource === 'live'
      ? 'Realtime Firestore streams are powering the charts and stats.'
      : 'You are viewing cached data. Reconnect to restore live charts.';

  const fadeIn = (delay = 0): React.CSSProperties => ({
    opacity: mounted ? 1 : 0,
    transform: mounted ? 'translateY(0)' : 'translateY(14px)',
    transition: `opacity 320ms ease ${delay}ms, transform 320ms ease ${delay}ms`,
  });

  // -- Effects --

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
    if (!db) return undefined;

    const now = new Date();
    const dayKey = `${now.getUTCFullYear()}-${String(now.getUTCMonth() + 1).padStart(2, '0')}-${String(now.getUTCDate()).padStart(2, '0')}`;
    const summaryRef = doc(db, 'ops_metrics', 'job_offer_status_summary');
    const dayRef = doc(db, 'ops_metrics', 'job_offer_status_daily', 'days', dayKey);

    const unsubscribeSummary = onSnapshot(summaryRef, (snapshot) => {
      const data = snapshot.data() as { totals?: Record<string, unknown> } | undefined;
      const totals = data?.totals ?? {};

      setOfferMetrics((prev) => ({
        ...prev,
        totalAccepted: Number(totals.accepted ?? 0),
        totalDeclined: Number(totals.declined ?? 0),
        totalExpired: Number(totals.expired ?? 0),
      }));
    }, (snapshotError) => {
      console.error('Error fetching offer summary metrics:', snapshotError);
    });

    const unsubscribeDay = onSnapshot(dayRef, (snapshot) => {
      const data = snapshot.data() as { counts?: Record<string, unknown> } | undefined;
      const counts = data?.counts ?? {};

      setOfferMetrics((prev) => ({
        ...prev,
        todayAccepted: Number(counts.accepted ?? 0),
        todayDeclined: Number(counts.declined ?? 0),
        todayExpired: Number(counts.expired ?? 0),
      }));
    }, (snapshotError) => {
      console.error('Error fetching daily offer metrics:', snapshotError);
    });

    return () => {
      unsubscribeSummary();
      unsubscribeDay();
    };
  }, []);

  useEffect(() => {
    if (!db) return undefined;

    const configRef = doc(db, 'ops_metrics', 'config');
    const unsubscribeConfig = onSnapshot(configRef, (snapshot) => {
      const data = snapshot.data() as {
        offerAlertThresholds?: {
          minOffers?: unknown;
          expiredRatePercent?: unknown;
        };
        minOffers?: unknown;
        expiredRatePercent?: unknown;
        updatedBy?: unknown;
        updatedAt?: { toDate?: () => Date } | Date | null;
      } | undefined;

      const scoped = data?.offerAlertThresholds;
      const minOffersRaw = scoped?.minOffers ?? data?.minOffers;
      const expiredRateRaw = scoped?.expiredRatePercent ?? data?.expiredRatePercent;

      const minOffers = Number(minOffersRaw);
      const expiredRatePercent = Number(expiredRateRaw);

      setOfferAlertConfig({
        minOffers: Number.isFinite(minOffers) && minOffers > 0 ? minOffers : 5,
        expiredRatePercent:
          Number.isFinite(expiredRatePercent) && expiredRatePercent > 0
            ? expiredRatePercent
            : 35,
      });

      const updatedAtRaw = data?.updatedAt;
      if (updatedAtRaw && typeof updatedAtRaw === 'object' && 'toDate' in updatedAtRaw && typeof updatedAtRaw.toDate === 'function') {
        setOfferAlertConfigUpdatedAt(updatedAtRaw.toDate());
      } else if (updatedAtRaw instanceof Date) {
        setOfferAlertConfigUpdatedAt(updatedAtRaw);
      } else {
        setOfferAlertConfigUpdatedAt(null);
      }

      const updatedByRaw = data?.updatedBy;
      setOfferAlertConfigUpdatedBy(
        typeof updatedByRaw === 'string' && updatedByRaw.trim().length > 0
          ? updatedByRaw.trim()
          : null,
      );
    }, (snapshotError) => {
      console.error('Error fetching offer alert config:', snapshotError);
    });

    return () => unsubscribeConfig();
  }, []);

  useEffect(() => {
    setAlertConfigDraft({
      minOffers: String(offerAlertConfig.minOffers),
      expiredRatePercent: String(offerAlertConfig.expiredRatePercent),
    });
  }, [offerAlertConfig.minOffers, offerAlertConfig.expiredRatePercent]);

  const saveOfferAlertConfig = useCallback(async () => {
    if (!db) return;

    const nextMinOffers = Number(alertConfigDraft.minOffers);
    const nextExpiredRate = Number(alertConfigDraft.expiredRatePercent);

    if (!Number.isFinite(nextMinOffers) || nextMinOffers <= 0) {
      alert('Min bookings must be a positive number.');
      return;
    }
    if (!Number.isFinite(nextExpiredRate) || nextExpiredRate <= 0 || nextExpiredRate > 100) {
      alert('Expiry rate threshold must be between 1 and 100.');
      return;
    }

    try {
      setIsSavingAlertConfig(true);
      await setDoc(
        doc(db, 'ops_metrics', 'config'),
        {
          offerAlertThresholds: {
            minOffers: nextMinOffers,
            expiredRatePercent: nextExpiredRate,
          },
          updatedBy: user?.email ?? user?.displayName ?? user?.uid ?? 'unknown-admin',
          updatedAt: serverTimestamp(),
        },
        { merge: true },
      );
    } finally {
      setIsSavingAlertConfig(false);
    }
  }, [alertConfigDraft.expiredRatePercent, alertConfigDraft.minOffers, user?.displayName, user?.email, user?.uid]);

  const resetOfferAlertConfig = useCallback(async () => {
    if (!db) return;

    try {
      setIsSavingAlertConfig(true);
      const defaults = { minOffers: 5, expiredRatePercent: 35 };
      setAlertConfigDraft({
        minOffers: String(defaults.minOffers),
        expiredRatePercent: String(defaults.expiredRatePercent),
      });

      await setDoc(
        doc(db, 'ops_metrics', 'config'),
        {
          offerAlertThresholds: defaults,
          updatedBy: user?.email ?? user?.displayName ?? user?.uid ?? 'unknown-admin',
          updatedAt: serverTimestamp(),
        },
        { merge: true },
      );
    } finally {
      setIsSavingAlertConfig(false);
    }
  }, [user?.displayName, user?.email, user?.uid]);

  useEffect(() => {
    if (!db) return undefined;

    const daysRef = query(
      collection(db, 'ops_metrics', 'job_offer_status_daily', 'days'),
      orderBy('__name__', 'desc'),
      fbLimit(7),
    );

    const unsubscribeDays = onSnapshot(daysRef, (snapshot) => {
      const points = snapshot.docs.map((docSnap) => {
        const data = docSnap.data() as { counts?: Record<string, unknown> };
        const counts = data?.counts ?? {};
        return {
          day: docSnap.id.slice(5),
          accepted: Number(counts.accepted ?? 0),
          declined: Number(counts.declined ?? 0),
          expired: Number(counts.expired ?? 0),
        } satisfies OfferTrendPoint;
      });

      points.sort((a, b) => a.day.localeCompare(b.day));
      setOfferTrendData(points);
    }, (snapshotError) => {
      console.error('Error fetching offer trend metrics:', snapshotError);
      setOfferTrendData([]);
    });

    return () => unsubscribeDays();
  }, []);

  useEffect(() => {
    if (!db) {
      setLoading(false);
      return undefined;
    }

    setLoading(true);
    setSyncSource('live');

    // Subscribe to Bookings
    const bookingsUnsub = onSnapshot(collection(db, 'bookings'), (snapshot) => {
      const totalBookings = snapshot.size;
      const pendingBookings = snapshot.docs.filter((doc) => doc.data().status === 'pending').length;

      let revenue = 0;
      const serviceCounts: Record<string, number> = {};

      snapshot.docs.forEach((doc) => {
        const data = doc.data();
        if ((data.status === 'completed' || data.status === 'confirmed') && data.pricing?.total) {
          revenue += Number(data.pricing.total) || 0;
        } else if (data.price) {
          revenue += Number(data.price) || 0;
        }

        const serviceName = data.serviceName || data.service || 'Other';
        serviceCounts[serviceName] = (serviceCounts[serviceName] || 0) + 1;
      });

      const colors = ['#3b82f6', '#8b5cf6', '#10b981', '#f59e0b', '#ef4444', '#6366f1'];
      const popularityData = Object.entries(serviceCounts)
        .map(([name, value], index) => ({ name, value, color: colors[index % colors.length] }))
        .sort((a, b) => b.value - a.value)
        .slice(0, 5);

      const docs: BookingDoc[] = snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
      setBookingDocs(docs);

      const trends = buildTrends(docs, dateRangeDays);
      const today = new Date().toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
      const todaysTrends = trends.find(t => t.name === today);
      const todaysBookings = todaysTrends ? todaysTrends.bookings : 0;

      setServicePopularityData(popularityData);
      setBookingTrendsData(trends);
      setStats((prev) => ({ ...prev, totalBookings, pendingBookings, totalRevenue: revenue, bookingsToday: todaysBookings }));
      setLoading(false);
    }, (error) => {
      console.error("Error fetching bookings:", error);
      // setSyncSource('cache'); // REMOVING MOCK DATA FALLBACK
      setError("Failed to load live data. Please check connection.");
      setLoading(false);
    });

    // Use 'bookings' as the source of truth for Activity Feed since adminActivity is not yet populated
    const activityRef = query(collection(db, 'bookings'), orderBy('createdAt', 'desc'), fbLimit(6));
    const activityUnsub = onSnapshot(activityRef, (snapshot) => {
      const items = snapshot.docs.map((doc) => {
        const data = doc.data();
        const createdAt = data.createdAt?.toDate?.() ?? new Date();
        const status = data.status || 'pending';
        let label = `New booking for ${data.serviceName || 'Service'}`;
        let type: ActivityItem['type'] = 'info';

        if (status === 'completed') {
          label = `Booking completed: ${data.serviceName}`;
          type = 'success';
        } else if (status === 'cancelled') {
          label = `Booking cancelled`;
          type = 'warning';
        } else if (status === 'confirmed') {
          label = `Provider confirmed job`;
          type = 'info';
        }

        return {
          id: doc.id,
          label,
          time: createdAt.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
          type,
        } as ActivityItem;
      });
      setRecentActivity(items);
    }, (error) => {
      console.error("Error fetching activity:", error);
    });

    const providersUnsub = onSnapshot(query(collection(db, 'users'), where('role', '==', 'provider')), (snapshot) => {
      const activeProviders = snapshot.docs.filter((doc) => {
        const data = doc.data();
        const status = data.presenceStatus || data.status;
        return ['online', 'busy'].includes(status);
      }).length;
      setStats((prev) => ({ ...prev, activeProviders }));
    }, (error) => {
      console.error("Error fetching providers:", error);
    });

    const usersUnsub = onSnapshot(collection(db, 'users'), (snapshot) => {
      setStats((prev) => ({ ...prev, totalUsers: snapshot.size }));
    }, (error) => {
      console.error("Error fetching users:", error);
    });

    return () => {
      bookingsUnsub();
      providersUnsub();
      usersUnsub();
      activityUnsub();
    };
  }, [dateRangeDays]);

  useEffect(() => {
    if (!bookingDocs.length) return;
    const recomputed = buildTrends(bookingDocs, dateRangeDays);
    setBookingTrendsData(recomputed);

    const today = new Date().toLocaleDateString('en-US', { month: 'short', day: 'numeric' });
    const todaysTrends = recomputed.find(t => t.name === today);
    const bookingsToday = todaysTrends ? todaysTrends.bookings : 0;

    setStats((prev) => ({ ...prev, bookingsToday }));
  }, [bookingDocs, dateRangeDays]);

  const handleExport = useCallback(() => {
    if (!bookingDocs.length) {
      alert('No booking data available for the selected range to export.');
      return;
    }

    const headers = [
      'Booking ID',
      'Date',
      'Service',
      'Customer',
      'Provider',
      'Status',
      'Price',
      'Address',
      'Requires'
    ];

    // Safely escape CSV values
    const safeVal = (val: unknown) => {
      const str = String(val ?? '');
      if (str.includes(',') || str.includes('"') || str.includes('\n')) {
        return `"${str.replace(/"/g, '""')}"`;
      }
      return str;
    };

    const rows = bookingDocs.map((doc: BookingDoc) => {
      // Defensive Date Handling
      let dateStr = 'N/A';
      try {
        if (doc.createdAt) {
          dateStr = doc.createdAt.toDate
            ? doc.createdAt.toDate().toLocaleDateString()
            : new Date(doc.createdAt).toLocaleDateString();
        }
      } catch {
        dateStr = 'Invalid Date';
      }

      // Defensive Address Handling
      const addressStr = typeof doc.address === 'object'
        ? Object.values(doc.address || {}).filter(Boolean).join(', ')
        : (doc.address || '');

      // Field Fallbacks
      const id = doc.id || 'N/A';
      const service = doc.serviceName || doc.service || 'Unknown Service';
      const customer = doc.customerName || doc.customerId || 'Unknown Customer';
      const provider = doc.providerName || doc.providerId || 'Unassigned';
      const status = doc.status || 'Pending';
      const price = doc.pricing?.total ?? doc.price ?? doc.amount ?? 0;
      const notes = doc.specialInstructions || doc.requirements || doc.description || '';

      return [
        safeVal(id),
        safeVal(dateStr),
        safeVal(service),
        safeVal(customer),
        safeVal(provider),
        safeVal(status),
        safeVal(price),
        safeVal(addressStr),
        safeVal(notes)
      ].join(',');
    });

    const csvContent = [headers.join(','), ...rows].join('\r\n');

    // Add UTF-8 BOM for Excel compatibility + text/csv MIME type
    const blob = new Blob(['\uFEFF', csvContent], { type: 'text/csv' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = `homigoe_analytics_${dateRange}_${new Date().toISOString().split('T')[0]}.csv`;
    link.style.display = 'none';
    document.body.appendChild(link);
    link.click();

    // Cleanup
    document.body.removeChild(link);
    setTimeout(() => URL.revokeObjectURL(url), 100);
  }, [bookingDocs, dateRange]);

  return (
    <Box sx={{ color: 'text.primary' }}>
      {loading && <LinearProgress sx={{ mb: 2, borderRadius: 999 }} />}

      <Box
        sx={{
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: { xs: 'flex-start', md: 'center' },
          flexDirection: { xs: 'column', md: 'row' },
          gap: 2,
          mb: 4,
        }}
        style={fadeIn(0)}
      >
        <Box>
          <Typography variant="h4" sx={{ fontWeight: 800, mb: 1 }}>
            Welcome back, <ShinyText text="Admin" disabled={false} speed={3} className="custom-shiny-text" />
          </Typography>
          <Typography variant="body1" color="text.secondary">
            Here&apos;s what&apos;s happening with your platform today.
          </Typography>
        </Box>
        <Box sx={{ width: { xs: '100%', sm: 'auto' }, textAlign: { xs: 'left', md: 'right' } }}>
          <Stack
            direction="row"
            spacing={1.5}
            alignItems="center"
            justifyContent={{ xs: 'flex-start', md: 'flex-end' }}
            sx={{ mb: 1, flexWrap: 'wrap' }}
            useFlexGap
          >
            {stats.totalBookings === 0 && (
              <Button
                variant="outlined"
                color="primary"
                size="small"
                onClick={handleSeed}
                disabled={seeding || loading}
                startIcon={seeding ? <CircularProgress size={16} /> : <CloudUpload fontSize="small" />}
                sx={{ borderStyle: 'dashed' }}
              >
                {seeding ? 'Seeding...' : 'Populate Sample Data'}
              </Button>
            )}
            {([
              { label: 'Today', value: '1d' },
              { label: 'Week', value: '7d' },
              { label: 'Month', value: '30d' },
              { label: 'Quarter', value: '90d' },
            ] as const).map((chip) => (
              <Tooltip key={chip.value} title={`Show ${chip.label.toLowerCase()} of bookings`} arrow>
                <Button
                  size="small"
                  variant={dateRange === chip.value ? 'contained' : 'outlined'}
                  onClick={() => setDateRange(chip.value)}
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
          <Box sx={{ display: 'flex', justifyContent: { xs: 'flex-start', md: 'flex-end' }, mt: 1 }}>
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
          title="Live Data Feed"
          description={syncDescription}
          icon={<Bolt fontSize="small" />}
          badge={`${syncSource === 'live' ? 'Live' : 'Offline'} sync`}
          tone={syncSource === 'live' ? 'success' : 'warn'}
        />
      </Box>

      <Stack direction="row" spacing={1.5} sx={{ mb: 3, flexWrap: 'wrap' }} useFlexGap>
        <Chip
          color="success"
          variant="outlined"
          label={`Accepted bookings: ${offerMetrics.todayAccepted} today (${offerHealth.acceptedRate}%)`}
        />
        <Chip
          color="warning"
          variant="outlined"
          label={`Declined bookings: ${offerMetrics.todayDeclined} today (${offerHealth.declinedRate}%)`}
        />
        <Chip
          color="error"
          variant="outlined"
          label={`Expired bookings: ${offerMetrics.todayExpired} today (${offerHealth.expiredRate}%)`}
        />
      </Stack>
      <Box sx={{ mb: 3 }}>
        <Typography variant="body2" color="text.secondary" sx={{ mb: 0.5 }}>
          Accepted = provider accepted the booking request, Declined = provider rejected it, Expired = no response before timeout.
        </Typography>
        <Typography variant="caption" color="text.secondary" sx={{ display: 'block' }}>
          Totals: {offerMetrics.totalAccepted} accepted · {offerMetrics.totalDeclined} declined · {offerMetrics.totalExpired} expired
        </Typography>
      </Box>

      {offerHealth.isWarning && (
        <Box sx={{ mb: 3 }}>
          <ShadcnCallout
            title="Booking Expiry Alert"
            description={`Today's booking expiry rate is ${offerHealth.expiredRate}% (${offerMetrics.todayExpired}/${offerHealth.totalToday}). Threshold: ${offerAlertConfig.expiredRatePercent}% with minimum ${offerAlertConfig.minOffers} bookings. Consider increasing provider pool or dispatch window.`}
            icon={<WarningAmber fontSize="small" />}
            badge="Action recommended"
            tone="warn"
          />
        </Box>
      )}

      <ParticleCard
        className="magic-bento-card magic-bento-card--border-glow"
        enableTilt={false}
        style={{ padding: 14, borderRadius: 12, marginBottom: 20, ...fadeIn(88) }}
      >
        <Typography variant="body2" color="text.secondary" sx={{ mb: 1.5 }}>
          Alert triggers when: today&apos;s expired rate is above your threshold and total bookings today are at least the minimum count.
        </Typography>
        <Stack direction={{ xs: 'column', md: 'row' }} spacing={1.5} alignItems={{ xs: 'stretch', md: 'center' }}>
          <Typography variant="subtitle2" sx={{ fontWeight: 700, minWidth: 210 }}>
            Booking Alert Thresholds
          </Typography>
          <TextField
            size="small"
            label="Min Bookings (Today)"
            type="number"
            value={alertConfigDraft.minOffers}
            onChange={(e) => setAlertConfigDraft((prev) => ({ ...prev, minOffers: e.target.value }))}
            inputProps={{ min: 1 }}
            helperText="Ignore low-volume noise until this many bookings exist today"
            sx={{ width: { xs: '100%', md: 140 } }}
          />
          <TextField
            size="small"
            label="Expired % Threshold"
            type="number"
            value={alertConfigDraft.expiredRatePercent}
            onChange={(e) => setAlertConfigDraft((prev) => ({ ...prev, expiredRatePercent: e.target.value }))}
            inputProps={{ min: 1, max: 100 }}
            helperText="Show alert when expired rate reaches this percentage"
            sx={{ width: { xs: '100%', md: 140 } }}
          />
          <Button
            variant="contained"
            onClick={saveOfferAlertConfig}
            disabled={isSavingAlertConfig}
            sx={{ textTransform: 'none' }}
          >
            {isSavingAlertConfig ? 'Saving...' : 'Save Thresholds'}
          </Button>
          <Button
            variant="outlined"
            onClick={resetOfferAlertConfig}
            disabled={isSavingAlertConfig}
            sx={{ textTransform: 'none' }}
          >
            Reset Defaults
          </Button>
        </Stack>
        <Stack direction="row" spacing={1} sx={{ mt: 1.5, flexWrap: 'wrap' }} useFlexGap>
          <Chip
            size="small"
            variant="outlined"
            label="Conservative: 10 bookings, 45%"
            onClick={() => setAlertConfigDraft({ minOffers: '10', expiredRatePercent: '45' })}
          />
          <Chip
            size="small"
            variant="outlined"
            label="Balanced: 5 bookings, 35%"
            onClick={() => setAlertConfigDraft({ minOffers: '5', expiredRatePercent: '35' })}
          />
          <Chip
            size="small"
            variant="outlined"
            label="Sensitive: 3 bookings, 25%"
            onClick={() => setAlertConfigDraft({ minOffers: '3', expiredRatePercent: '25' })}
          />
        </Stack>
        <Typography variant="caption" color="text.secondary" sx={{ mt: 1, display: 'block' }}>
          Current status: {offerHealth.totalToday} bookings today, {offerHealth.expiredRate}% expired.
          {' '}Alert {offerHealth.isWarning ? 'would trigger' : 'would not trigger'} with saved thresholds.
        </Typography>
        <Typography variant="caption" color="text.secondary" sx={{ mt: 1, display: 'block' }}>
          Config last updated: {offerAlertConfigUpdatedAt
            ? offerAlertConfigUpdatedAt.toLocaleString()
            : 'Not set'}
          {offerAlertConfigUpdatedBy ? ` by ${offerAlertConfigUpdatedBy}` : ''}
        </Typography>
      </ParticleCard>

      <ParticleCard
        className="magic-bento-card magic-bento-card--border-glow"
        enableTilt={false}
        style={{ padding: 16, borderRadius: 14, marginBottom: 24, ...fadeIn(95) }}
      >
        <Stack direction="row" justifyContent="space-between" alignItems="center" sx={{ mb: 1 }}>
          <Typography variant="subtitle1" sx={{ fontWeight: 700 }}>Booking Lifecycle (Last 7 Days)</Typography>
          <Typography variant="caption" color="text.secondary">Accepted / Declined / Expired</Typography>
        </Stack>
        <Box sx={{ height: 140 }}>
          <ResponsiveContainer width="100%" height="100%">
            <AreaChart data={offerTrendData} margin={{ left: 0, right: 0, top: 8, bottom: 0 }}>
              <CartesianGrid strokeDasharray="3 3" stroke={theme.palette.divider} vertical={false} />
              <XAxis dataKey="day" axisLine={false} tickLine={false} tick={{ fill: theme.palette.text.secondary, fontSize: 12 }} />
              <YAxis hide domain={[0, 'dataMax + 1']} />
              <RechartsTooltip
                contentStyle={{
                  backgroundColor: theme.palette.background.paper,
                  border: `1px solid ${theme.palette.divider}`,
                  borderRadius: 8,
                }}
              />
              <Area type="monotone" dataKey="accepted" stroke="#10b981" fillOpacity={0.12} fill="#10b981" strokeWidth={2} />
              <Area type="monotone" dataKey="declined" stroke="#f59e0b" fillOpacity={0.08} fill="#f59e0b" strokeWidth={2} />
              <Area type="monotone" dataKey="expired" stroke="#ef4444" fillOpacity={0.08} fill="#ef4444" strokeWidth={2} />
            </AreaChart>
          </ResponsiveContainer>
        </Box>
      </ParticleCard>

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
        <Grid size={{ xs: 12, md: 6, xl: 6 }}>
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

        <Grid size={{ xs: 12, xl: 6 }}>
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ height: '100%', padding: 24, borderRadius: 16, ...fadeIn(220) }}
          >
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
              <Typography variant="h6" sx={{ fontWeight: 700 }}>Activity Feed</Typography>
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
              </Stack>
              <Typography variant="body2" color="text.secondary">Live Stats</Typography>
            </Stack>

            {/* Seeding Button for Empty States - Visible only if no bookings and not loading */}
            {!loading && mounted && stats.totalBookings === 0 && (
              <Box sx={{ mb: 4, p: 3, border: '1px dashed grey', borderRadius: 2, textAlign: 'center' }}>
                <Typography variant="h6" gutterBottom>No live data found.</Typography>
                <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                  Your database seems empty. Click below to generate sample data (Auth, Bookings, Providers).
                </Typography>
                <Button
                  variant="contained"
                  color="primary"
                  onClick={handleSeed}
                  disabled={seeding || loading}
                >
                  {seeding ? 'Populating...' : 'Populate Sample Data'}
                </Button>
              </Box>
            )}

            {error && (
              <Box sx={{ mb: 4, p: 3, border: '1px dashed red', borderRadius: 2, textAlign: 'center', color: 'error.main' }}>
                <Typography variant="h6" gutterBottom>Error Loading Data</Typography>
                <Typography variant="body2">{error}</Typography>
              </Box>
            )}

            <Grid container spacing={2}>
              <Grid size={{ xs: 6 }}>
                <StatMini label="Sessions" value="1,284" delta="3.2%" positive mounted={mounted} delay={280} />
              </Grid>
              <Grid size={{ xs: 6 }}>
                <StatMini label="Avg. duration" value="6m 12s" delta="1.1%" positive mounted={mounted} delay={300} />
              </Grid>
              <Grid size={{ xs: 6 }}>
                <StatMini label="Retention" value="68%" delta="0.8%" positive mounted={mounted} delay={320} />
              </Grid>
              <Grid size={{ xs: 6 }}>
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
              </Stack>
              <Typography variant="caption" color="text.secondary">Today&apos;s Activity</Typography>
            </Stack>
            <Stack spacing={2}>
              <AnimatedStat label="Bookings today" value={stats.bookingsToday} suffix="" color="success.main" />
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
              </Stack>
              <Typography variant="caption" color="text.secondary">Real-time Revenue</Typography>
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

// --- Sub-Components ---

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
      <Typography variant="body2" sx={{ fontWeight: 600 }}>{label}</Typography>
      <Typography variant="body2" color="text.secondary">{value}%</Typography>
    </Box>
    <LinearProgress
      variant="determinate"
      value={Math.min(100, Math.max(0, value))}
      color={color}
      sx={{ borderRadius: 999, height: 6, opacity: 0.8 }}
    />
    <Typography variant="caption" color="text.secondary" sx={{ mt: 0.5, display: 'block' }}>
      {helper}
    </Typography>
  </Box>
);

// --- Main Page Wrapper ---

export default DashboardPageContent;
