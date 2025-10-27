'use client';

import React, { useEffect, useMemo, useState } from 'react';
import {
  Avatar,
  Box,
  Button,
  ButtonBase,
  Chip,
  CircularProgress,
  Divider,
  Stack,
  Typography,
} from '@mui/material';
import { alpha, useTheme } from '@mui/material/styles';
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
import {
  Activity as ActivityIcon,
  CheckCircle,
  Clipboard,
  Star,
  UserPlus,
} from 'react-feather';
import {
  BookingService,
  ProviderService,
  UserService,
  type Booking,
} from '@/services/userService';

const CHART_COLORS = ['#0A84FF', '#5AC8FA', '#34C759', '#AF52DE', '#FF9F0A'];

interface BookingTrendDatum {
  date: string;
  bookings: number;
}

interface ServicePopularityDatum {
  name: string;
  value: number;
  [key: string]: string | number;
}

interface ActivityItem {
  id: string;
  title: string;
  description: string;
  timestamp: Date;
  icon: React.ReactNode;
  tint: string;
}

const demoActivities: ActivityItem[] = [
  {
    id: 'activity-1',
    title: 'New provider onboarded',
    description: 'HandyFix Solutions joined the marketplace',
    timestamp: new Date(Date.now() - 6 * 60 * 1000),
    icon: <UserPlus size={16} />,
    tint: '#0A84FF',
  },
  {
    id: 'activity-2',
    title: 'Booking completed',
    description: 'Booking #1234 finished without issues',
    timestamp: new Date(Date.now() - 18 * 60 * 1000),
    icon: <CheckCircle size={16} />,
    tint: '#34C759',
  },
  {
    id: 'activity-3',
    title: '5-star review received',
    description: 'CleanPro Services rated 5/5 by Priya S.',
    timestamp: new Date(Date.now() - 27 * 60 * 1000),
    icon: <Star size={16} />,
    tint: '#FF9F0A',
  },
  {
    id: 'activity-4',
    title: 'Urgent inspection scheduled',
    description: 'Electrical safety check requested by Arjun R.',
    timestamp: new Date(Date.now() - 45 * 60 * 1000),
    icon: <Clipboard size={16} />,
    tint: '#5AC8FA',
  },
  {
    id: 'activity-5',
    title: 'Live ops update',
    description: 'Dispatch acknowledged system health ping',
    timestamp: new Date(Date.now() - 75 * 60 * 1000),
    icon: <ActivityIcon size={16} />,
    tint: '#AF52DE',
  },
];

const GlassPanel = ({ children, sx }: { children: React.ReactNode; sx?: object }) => (
  <Box
    sx={{
      background: 'var(--homigo-surface)',
      border: '1px solid var(--homigo-border)',
      borderRadius: 24,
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

const generateBookingTrendData = (bookings: Booking[]): BookingTrendDatum[] => {
  const today = new Date();
  const trendData: BookingTrendDatum[] = [];

  for (let i = 29; i >= 0; i -= 1) {
    const date = new Date(today);
    date.setDate(date.getDate() - i);

    const dayBookings = bookings.filter((booking) => {
      const bookingDate = new Date(booking.createdAt);
      return bookingDate.toDateString() === date.toDateString();
    });

    trendData.push({
      date: date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
      bookings: dayBookings.length,
    });
  }

  return trendData;
};

const generateServicePopularityData = (bookings: Booking[]): ServicePopularityDatum[] => {
  const completedBookings = bookings.filter((b) => b.status === 'Completed');
  const serviceCategories: Record<string, number> = {};

  completedBookings.forEach((booking) => {
    serviceCategories[booking.serviceCategory] = (serviceCategories[booking.serviceCategory] || 0) + 1;
  });

  return Object.entries(serviceCategories)
    .map<ServicePopularityDatum>(([name, value]) => ({ name, value }))
    .sort((a, b) => b.value - a.value)
    .slice(0, 5);
};

const formatTimeAgo = (timestamp: Date) => {
  const diffMinutes = Math.round((Date.now() - timestamp.getTime()) / 60000);
  if (diffMinutes <= 1) return 'Just now';
  if (diffMinutes < 60) return `${diffMinutes}m ago`;
  const hours = Math.round(diffMinutes / 60);
  if (hours < 24) return `${hours}h ago`;
  const days = Math.round(hours / 24);
  return `${days}d ago`;
};

const DashboardPage: React.FC = () => {
  const theme = useTheme();
  const [bookings, setBookings] = useState<Booking[]>([]);
  const [selectedBookingId, setSelectedBookingId] = useState<string | null>(null);
  const [bookingTrendData, setBookingTrendData] = useState<BookingTrendDatum[]>([]);
  const [servicePopularityData, setServicePopularityData] = useState<ServicePopularityDatum[]>([]);
  const [loading, setLoading] = useState(true);
  const [isDemoMode, setIsDemoMode] = useState(false);
  const [kpis, setKpis] = useState({
    onlineProviders: 0,
    activeJobs: 0,
    pendingApprovals: 0,
    totalUsers: 0,
  });

  useEffect(() => {
    const loadDashboard = async () => {
      try {
        setLoading(true);
        const [users, providers, fetchedBookings] = await Promise.all([
          UserService.getAllUsers(),
          ProviderService.getAllProviders(),
          BookingService.getAllBookings(),
        ]);

        const demoCheck = users.some((user) => user.id.startsWith('user-'));
        setIsDemoMode(demoCheck);

        const onlineProviders = providers.filter((provider) => {
          if (provider.status !== 'Active') return false;
          return demoCheck ? Math.random() > 0.3 : true;
        }).length;

        const activeJobs = fetchedBookings.filter((booking) => booking.status === 'Active').length;
        const pendingApprovals = providers.filter((provider) => provider.status === 'Pending Approval').length;

        setKpis({
          onlineProviders,
          activeJobs,
          pendingApprovals,
          totalUsers: users.length,
        });

        setBookings(fetchedBookings);
        setBookingTrendData(generateBookingTrendData(fetchedBookings));
        setServicePopularityData(generateServicePopularityData(fetchedBookings));
      } catch (error) {
        console.error('Error loading dashboard data:', error);
        setIsDemoMode(true);
        setKpis({
          onlineProviders: 12,
          activeJobs: 6,
          pendingApprovals: 3,
          totalUsers: 182,
        });
      } finally {
        setLoading(false);
      }
    };

    loadDashboard();

    const unsubscribe = BookingService.subscribeToBookings((updatedBookings) => {
      setBookings(updatedBookings);
      setBookingTrendData(generateBookingTrendData(updatedBookings));
      setServicePopularityData(generateServicePopularityData(updatedBookings));
      const activeJobs = updatedBookings.filter((booking) => booking.status === 'Active').length;
      setKpis((prev) => ({ ...prev, activeJobs }));
    });

    return () => {
      unsubscribe();
    };
  }, []);

  const recentBookings = useMemo(() => bookings.slice(0, 18), [bookings]);

  useEffect(() => {
    if (recentBookings.length > 0 && !selectedBookingId) {
      setSelectedBookingId(recentBookings[0].id);
    }
  }, [recentBookings, selectedBookingId]);

  const selectedBooking = useMemo(
    () => recentBookings.find((booking) => booking.id === selectedBookingId) ?? null,
    [recentBookings, selectedBookingId],
  );

  const metricChips = [
    {
      label: 'Online providers',
      value: kpis.onlineProviders,
    },
    {
      label: 'Active jobs',
      value: kpis.activeJobs,
    },
    {
      label: 'Pending approvals',
      value: kpis.pendingApprovals,
    },
    {
      label: 'Total users',
      value: kpis.totalUsers,
    },
  ];

  return (
    <Stack spacing={3} sx={{ flexGrow: 1, minHeight: 0 }}>
      {isDemoMode && (
        <GlassPanel sx={{ p: 2, borderColor: 'rgba(255,159,10,0.4)', background: 'rgba(255,159,10,0.14)' }}>
          <Typography variant="body2" color="rgba(60,60,67,0.85)">
            Demo mode active – connect Firebase to stream production data in real time.
          </Typography>
        </GlassPanel>
      )}

      <GlassPanel sx={{ p: { xs: 2, md: 3 } }}>
        <Stack direction={{ xs: 'column', md: 'row' }} alignItems={{ xs: 'flex-start', md: 'center' }} justifyContent="space-between" spacing={2}>
          <Box>
            <Typography variant="h4" fontWeight={700} letterSpacing="-0.03em">
              Daily Operations
            </Typography>
            <Typography variant="body1" color="var(--homigo-text-secondary)">
              Live view of marketplace activity • Updated at {new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
            </Typography>
          </Box>
          <Stack direction="row" spacing={1} flexWrap="wrap">
            {metricChips.map((metric) => (
              <Chip
                key={metric.label}
                label={`${metric.value.toLocaleString()} ${metric.label}`}
                sx={{
                  borderRadius: 999,
                  px: 1.5,
                  height: 32,
                  backgroundColor: alpha(theme.palette.primary.main, 0.1),
                  color: 'var(--homigo-text-primary)',
                  fontWeight: 600,
                }}
              />
            ))}
          </Stack>
        </Stack>
      </GlassPanel>

      <Box
        sx={{
          display: 'flex',
          flexDirection: { xs: 'column', lg: 'row' },
          gap: 3,
          flexGrow: 1,
          minHeight: 0,
        }}
      >
        <GlassPanel
          sx={{
            flexShrink: 0,
            width: { xs: '100%', lg: 320 },
            display: 'flex',
            flexDirection: 'column',
            maxHeight: { xs: 'none', lg: 'calc(100vh - 240px)' },
          }}
        >
          <Box sx={{ px: 3, py: 2.5 }}>
            <Typography variant="h6" fontWeight={600}>
              Live queue
            </Typography>
            <Typography variant="body2" color="var(--homigo-text-secondary)">
              Tap a booking to inspect its context
            </Typography>
          </Box>
          <Divider />
          <Box sx={{ flexGrow: 1, overflowY: 'auto' }}>
            {loading ? (
              <Stack spacing={2} sx={{ px: 3, py: 4 }}>
                <CircularProgress size={24} />
              </Stack>
            ) : (
              <Stack component="nav" spacing={0.5} sx={{ px: 1.5, py: 2 }}>
                {recentBookings.map((booking) => {
                  const isActive = booking.id === selectedBookingId;
                  return (
                    <ButtonBase
                      key={booking.id}
                      onClick={() => setSelectedBookingId(booking.id)}
                      sx={{
                        textAlign: 'left',
                        alignItems: 'flex-start',
                        borderRadius: 18,
                        p: 2,
                        backgroundColor: isActive ? 'rgba(10,132,255,0.16)' : 'transparent',
                        border: isActive ? '1px solid rgba(10,132,255,0.25)' : '1px solid transparent',
                        transition: 'all 0.2s ease',
                        '&:hover': { backgroundColor: 'rgba(10,132,255,0.14)' },
                      }}
                    >
                      <Stack spacing={1} sx={{ width: '100%' }}>
                        <Stack direction="row" justifyContent="space-between" alignItems="center">
                          <Typography variant="subtitle1" fontWeight={600}>
                            {booking.service}
                          </Typography>
                          <Chip
                            size="small"
                            label={booking.status}
                            sx={{
                              borderRadius: 999,
                              fontSize: 11,
                              height: 22,
                              backgroundColor: 'rgba(10,132,255,0.12)',
                            }}
                          />
                        </Stack>
                        <Typography variant="body2" color="var(--homigo-text-secondary)">
                          {booking.customerName} • {booking.serviceCategory}
                        </Typography>
                        <Typography variant="body2" color="var(--homigo-text-secondary)">
                          {new Date(booking.scheduledDate).toLocaleString([], { month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit' })}
                        </Typography>
                      </Stack>
                    </ButtonBase>
                  );
                })}
              </Stack>
            )}
          </Box>
        </GlassPanel>

        <Stack spacing={3} sx={{ flex: 1, minWidth: 0 }}>
          <GlassPanel sx={{ p: { xs: 2, md: 3 } }}>
            {selectedBooking ? (
              <Stack spacing={2}>
                <Stack direction={{ xs: 'column', sm: 'row' }} justifyContent="space-between" alignItems={{ xs: 'flex-start', sm: 'center' }} spacing={2}>
                  <Box>
                    <Typography variant="h6" fontWeight={700}>
                      {selectedBooking.service}
                    </Typography>
                    <Typography variant="body2" color="var(--homigo-text-secondary)">
                      Booking ID • {selectedBooking.id}
                    </Typography>
                  </Box>
                  <Stack direction="row" spacing={1}>
                    <Button
                      variant="contained"
                      disableElevation
                      sx={{
                        borderRadius: 999,
                        textTransform: 'none',
                        fontWeight: 600,
                        px: 2.5,
                        backgroundColor: 'var(--homigo-accent)',
                        '&:hover': { backgroundColor: '#0a6ed1' },
                        boxShadow: 'none',
                      }}
                    >
                      Open timeline
                    </Button>
                    <Button
                      variant="text"
                      sx={{
                        borderRadius: 999,
                        textTransform: 'none',
                        fontWeight: 600,
                        px: 2,
                        color: 'var(--homigo-accent)',
                      }}
                    >
                      Message provider
                    </Button>
                  </Stack>
                </Stack>

                <Divider />

                <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                  <Stack spacing={1.5} sx={{ flex: 1 }}>
                    <Typography variant="subtitle2" color="var(--homigo-text-secondary)">
                      Customer
                    </Typography>
                    <Stack direction="row" spacing={1.5} alignItems="center">
                      <Avatar sx={{ width: 40, height: 40, bgcolor: 'rgba(10,132,255,0.16)', color: 'var(--homigo-accent)' }}>
                        {selectedBooking.customerName[0]}
                      </Avatar>
                      <Box>
                        <Typography fontWeight={600}>{selectedBooking.customerName}</Typography>
                        <Typography variant="body2" color="var(--homigo-text-secondary)">
                          {selectedBooking.address}
                        </Typography>
                      </Box>
                    </Stack>
                  </Stack>

                  <Stack spacing={1.5} sx={{ flex: 1 }}>
                    <Typography variant="subtitle2" color="var(--homigo-text-secondary)">
                      Schedule
                    </Typography>
                    <Stack spacing={0.5}>
                      <Typography fontWeight={600}>
                        {new Date(selectedBooking.scheduledDate).toLocaleDateString([], { weekday: 'long', month: 'short', day: 'numeric' })}
                      </Typography>
                      <Typography variant="body2" color="var(--homigo-text-secondary)">
                        {new Date(selectedBooking.scheduledDate).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                      </Typography>
                      <Typography variant="body2" color="var(--homigo-text-secondary)">
                        Notes: {selectedBooking.description || '—'}
                      </Typography>
                    </Stack>
                  </Stack>
                </Stack>
              </Stack>
            ) : (
              <Stack alignItems="center" justifyContent="center" sx={{ minHeight: 180 }}>
                <Typography variant="body1" color="var(--homigo-text-secondary)">
                  Select a booking to inspect details.
                </Typography>
              </Stack>
            )}
          </GlassPanel>

          <GlassPanel sx={{ p: { xs: 2, md: 3 } }}>
            <Stack spacing={3}>
              <Stack direction={{ xs: 'column', xl: 'row' }} spacing={3} sx={{ minHeight: 280 }}>
                <Box sx={{ flex: 1, minWidth: 0 }}>
                  <Typography variant="subtitle2" color="var(--homigo-text-secondary)" mb={2}>
                    Bookings • Last 30 days
                  </Typography>
                  <ResponsiveContainer width="100%" height={220}>
                    <LineChart data={bookingTrendData}>
                      <CartesianGrid strokeDasharray="3 3" stroke="rgba(60,60,67,0.08)" vertical={false} />
                      <XAxis dataKey="date" tickLine={false} axisLine={false} tick={{ fill: 'var(--homigo-text-secondary)', fontSize: 12 }} interval={6} />
                      <YAxis tickLine={false} axisLine={false} tick={{ fill: 'var(--homigo-text-secondary)', fontSize: 12 }} allowDecimals={false} width={30} />
                      <RechartsTooltip
                        contentStyle={{
                          borderRadius: 16,
                          border: '1px solid var(--homigo-border)',
                          boxShadow: 'var(--homigo-shadow-soft)',
                          background: 'rgba(255,255,255,0.92)',
                        }}
                        labelStyle={{ color: 'var(--homigo-text-primary)', fontWeight: 600 }}
                      />
                      <Line type="monotone" dataKey="bookings" stroke="#0A84FF" strokeWidth={2.6} dot={false} activeDot={{ r: 4, fill: '#0A84FF' }} />
                    </LineChart>
                  </ResponsiveContainer>
                </Box>

                <Box sx={{ flex: 1, minWidth: 0 }}>
                  <Typography variant="subtitle2" color="var(--homigo-text-secondary)" mb={2}>
                    Service mix
                  </Typography>
                  <ResponsiveContainer width="100%" height={220}>
                    <PieChart>
                      <Pie
                        data={servicePopularityData}
                        dataKey="value"
                        nameKey="name"
                        innerRadius={50}
                        outerRadius={80}
                        paddingAngle={4}
                      >
                        {servicePopularityData.map((entry, index) => (
                          <Cell key={entry.name} fill={CHART_COLORS[index % CHART_COLORS.length]} />
                        ))}
                      </Pie>
                      <RechartsTooltip
                        contentStyle={{
                          borderRadius: 16,
                          border: '1px solid var(--homigo-border)',
                          boxShadow: 'var(--homigo-shadow-soft)',
                          background: 'rgba(255,255,255,0.92)',
                        }}
                      />
                    </PieChart>
                  </ResponsiveContainer>
                  <Stack spacing={1.2} mt={1.5}>
                    {servicePopularityData.map((entry, index) => (
                      <Stack key={entry.name} direction="row" spacing={1.5} alignItems="center">
                        <Box sx={{ width: 10, height: 10, borderRadius: '50%', backgroundColor: CHART_COLORS[index % CHART_COLORS.length] }} />
                        <Typography variant="body2" color="var(--homigo-text-secondary)">
                          {entry.name}
                        </Typography>
                        <Typography variant="body2" fontWeight={600}>
                          {entry.value}
                        </Typography>
                      </Stack>
                    ))}
                  </Stack>
                </Box>
              </Stack>
            </Stack>
          </GlassPanel>

          <GlassPanel sx={{ p: { xs: 2, md: 3 } }}>
            <Stack spacing={2}>
              <Stack direction="row" justifyContent="space-between" alignItems="center">
                <Typography variant="h6" fontWeight={600}>
                  Activity stream
                </Typography>
                <Chip
                  label="Live"
                  size="small"
                  sx={{
                    borderRadius: 999,
                    height: 24,
                    backgroundColor: 'rgba(52,199,89,0.18)',
                    color: '#34C759',
                    fontWeight: 600,
                  }}
                />
              </Stack>
              <Divider />
              <Stack spacing={1.5}>
                {demoActivities.map((activity) => (
                  <Stack key={activity.id} direction="row" spacing={2} alignItems="flex-start">
                    <Avatar
                      sx={{
                        width: 36,
                        height: 36,
                        bgcolor: alpha(activity.tint, 0.16),
                        color: activity.tint,
                      }}
                    >
                      {activity.icon}
                    </Avatar>
                    <Box flex={1}>
                      <Typography fontWeight={600}>{activity.title}</Typography>
                      <Typography variant="body2" color="var(--homigo-text-secondary)">
                        {activity.description}
                      </Typography>
                    </Box>
                    <Typography variant="caption" color="var(--homigo-text-secondary)">
                      {formatTimeAgo(activity.timestamp)}
                    </Typography>
                  </Stack>
                ))}
              </Stack>
            </Stack>
          </GlassPanel>
        </Stack>
      </Box>
    </Stack>
  );
};

export default DashboardPage;