'use client';

import React, { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import {
  Box,
  Typography,
  Card,
  CardContent,
  useTheme,
} from '@mui/material';
import {
  AttachMoney as MoneyIcon,
  Assignment as JobIcon,
  Person as PersonIcon,
  HourglassEmpty as PendingIcon,
} from '@mui/icons-material';
import {
  LineChart,
  Line,
  PieChart,
  Pie,
  Cell,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
} from 'recharts';
import DashboardLayout from '@/components/layout/DashboardLayout';
import KPICard from '@/components/dashboard/KPICard';
import {
  getDashboardStats,
  getBookingsTrend,
  getServiceDistribution,
  type DashboardStats,
  type BookingTrend,
  type ServiceDistribution,
} from '@/services/dashboardService';
import { format } from 'date-fns';

const COLORS = ['#2563eb', '#8b5cf6', '#10b981', '#f59e0b', '#ef4444'];

export default function DashboardPage() {
  const theme = useTheme();
  const router = useRouter();
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [bookingsTrend, setBookingsTrend] = useState<BookingTrend[]>([]);
  const [serviceDistribution, setServiceDistribution] = useState<ServiceDistribution[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadDashboardData();
  }, []);

  const loadDashboardData = async () => {
    setLoading(true);
    try {
      const [statsData, trendData, distributionData] = await Promise.all([
        getDashboardStats(),
        getBookingsTrend(),
        getServiceDistribution(),
      ]);

      setStats(statsData);
      setBookingsTrend(trendData);
      setServiceDistribution(distributionData);
    } catch (error) {
      console.error('Error loading dashboard data:', error);
    } finally {
      setLoading(false);
    }
  };

  // Navigation handlers for KPI cards
  const handleNavigateToBookings = () => {
    router.push('/bookings?status=active');
  };

  const handleNavigateToProviders = () => {
    router.push('/providers?status=active');
  };

  const handleNavigateToPendingApprovals = () => {
    router.push('/providers?status=pending');
  };

  // Format chart data
  const formattedTrendData = bookingsTrend.map((item) => ({
    date: format(new Date(item.date), 'MMM dd'),
    bookings: item.count,
  }));

  // Transform service distribution data for Recharts
  const chartData = serviceDistribution.map((item) => ({
    ...item,
    name: item.name,
    value: item.value,
  }));

  return (
    <DashboardLayout>
      <Box>
        {/* Page Header */}
        <Box sx={{ mb: 4 }}>
          <Typography variant="h4" fontWeight={700} gutterBottom>
            Dashboard Overview
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Welcome back! Here&apos;s what&apos;s happening with your business today.
          </Typography>
        </Box>

        {/* KPI Cards */}
        <Box
          sx={{
            display: 'grid',
            gridTemplateColumns: {
              xs: '1fr',
              sm: 'repeat(2, 1fr)',
              md: 'repeat(4, 1fr)',
            },
            gap: 3,
            mb: 4,
          }}
        >
          <KPICard
            title="Total Revenue (This Month)"
            value={`$${stats?.totalRevenue.toLocaleString() || '0'}`}
            icon={<MoneyIcon sx={{ fontSize: 28 }} />}
            trend={{ value: 12.5, isPositive: true }}
            loading={loading}
            color="#10b981"
            clickable={false}
          />

          <KPICard
            title="Active Jobs"
            value={stats?.activeJobs || 0}
            icon={<JobIcon sx={{ fontSize: 28 }} />}
            trend={{ value: 8.2, isPositive: true }}
            loading={loading}
            color="#2563eb"
            clickable={true}
            onClick={handleNavigateToBookings}
          />

          <KPICard
            title="Online Providers"
            value={stats?.onlineProviders || 0}
            icon={<PersonIcon sx={{ fontSize: 28 }} />}
            trend={{ value: 3.1, isPositive: false }}
            loading={loading}
            color="#8b5cf6"
            clickable={true}
            onClick={handleNavigateToProviders}
          />

          <KPICard
            title="Pending Approvals"
            value={stats?.pendingApprovals || 0}
            icon={<PendingIcon sx={{ fontSize: 28 }} />}
            loading={loading}
            color="#f59e0b"
            clickable={true}
            onClick={handleNavigateToPendingApprovals}
          />
        </Box>

        {/* Charts Row */}
        <Box
          sx={{
            display: 'grid',
            gridTemplateColumns: {
              xs: '1fr',
              lg: '2fr 1fr',
            },
            gap: 3,
          }}
        >
          {/* Bookings Trend Chart */}
          <Card>
            <CardContent sx={{ p: 3 }}>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Bookings Over Last 30 Days
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
                Daily booking trends and patterns
              </Typography>

              <ResponsiveContainer width="100%" height={300}>
                <LineChart data={formattedTrendData}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
                  <XAxis
                    dataKey="date"
                    stroke="#64748b"
                    style={{ fontSize: 12 }}
                  />
                  <YAxis
                    stroke="#64748b"
                    style={{ fontSize: 12 }}
                  />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: theme.palette.background.paper,
                      border: `1px solid ${theme.palette.divider}`,
                      borderRadius: 12,
                      boxShadow: '0px 4px 12px rgba(0, 0, 0, 0.1)',
                    }}
                  />
                  <Legend />
                  <Line
                    type="monotone"
                    dataKey="bookings"
                    stroke="#2563eb"
                    strokeWidth={3}
                    dot={{ fill: '#2563eb', r: 4 }}
                    activeDot={{ r: 6 }}
                  />
                </LineChart>
              </ResponsiveContainer>
            </CardContent>
          </Card>

          {/* Service Distribution Chart */}
          <Card sx={{ height: '100%' }}>
            <CardContent sx={{ p: 3 }}>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Service Distribution
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                Top 5 services by completed jobs
              </Typography>

              <ResponsiveContainer width="100%" height={300}>
                <PieChart>
                  <Pie
                    data={chartData}
                    cx="50%"
                    cy="50%"
                    labelLine={false}
                    label={(entry) => `${entry.name} (${entry.percentage}%)`}
                    outerRadius={80}
                    fill="#8884d8"
                    dataKey="value"
                  >
                    {chartData.map((entry, index) => (
                      <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                    ))}
                  </Pie>
                  <Tooltip
                    contentStyle={{
                      backgroundColor: theme.palette.background.paper,
                      border: `1px solid ${theme.palette.divider}`,
                      borderRadius: 12,
                      boxShadow: '0px 4px 12px rgba(0, 0, 0, 0.1)',
                    }}
                  />
                </PieChart>
              </ResponsiveContainer>

              {/* Legend */}
              <Box sx={{ mt: 2 }}>
                {serviceDistribution.map((item, index) => (
                  <Box
                    key={item.name}
                    sx={{
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'space-between',
                      py: 1,
                      borderBottom: index < serviceDistribution.length - 1 ? 1 : 0,
                      borderColor: 'divider',
                    }}
                  >
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.5 }}>
                      <Box
                        sx={{
                          width: 12,
                          height: 12,
                          borderRadius: '50%',
                          backgroundColor: COLORS[index % COLORS.length],
                        }}
                      />
                      <Typography variant="body2" fontWeight={500}>
                        {item.name}
                      </Typography>
                    </Box>
                    <Typography variant="body2" color="text.secondary">
                      {item.value} jobs
                    </Typography>
                  </Box>
                ))}
              </Box>
            </CardContent>
          </Card>
        </Box>
      </Box>
    </DashboardLayout>
  );
}
