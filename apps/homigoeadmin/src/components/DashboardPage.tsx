'use client';

import React, { useEffect, useState } from 'react';
import {
  Box,
  Grid,
  Typography,
  Chip,
  IconButton,
  useTheme,
} from '@mui/material';
import {
  TrendingUp,
  TrendingDown,
  People,
  CalendarToday,
  MoreVert,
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

// Mock data for charts (replace with real API data later if needed, or keep using real-time aggregation)
const servicePopularityData = [
  { name: 'Cleaning', value: 45, color: '#3b82f6' },
  { name: 'Plumbing', value: 25, color: '#8b5cf6' },
  { name: 'Electrical', value: 20, color: '#10b981' },
  { name: 'Painting', value: 10, color: '#f59e0b' },
];

interface StatCardProps {
  title: string;
  value: number;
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
  });
  const [bookingTrendsData, setBookingTrendsData] = useState<{ name: string; bookings: number }[]>([]);

  useEffect(() => {
    // Real-time listener for Bookings
    const bookingsUnsub = onSnapshot(collection(db, 'bookings'), (snapshot) => {
      const totalBookings = snapshot.size;
      const pendingBookings = snapshot.docs.filter(doc => doc.data().status === 'pending').length;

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
      setStats(prev => ({ ...prev, totalBookings, pendingBookings }));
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

  return (
    <Box>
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
        </Box>
      </Box>

      {/* Stats Grid */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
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
            title="Total Users"
            value={stats.totalUsers}
            trend="up"
            trendValue={12.5}
            icon={People}
            color="#10b981"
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
          >
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
              <Typography variant="h6" sx={{ fontWeight: 700 }}>Booking Trends</Typography>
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
          >
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
              <Typography variant="h6" sx={{ fontWeight: 700 }}>Service Popularity</Typography>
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
                <Typography variant="h4" sx={{ fontWeight: 800 }}>100%</Typography>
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
