'use client';

import React, { useState } from 'react';
import { Box, Typography, Grid, Paper, CircularProgress } from '@mui/material';
import { motion } from 'framer-motion';
import DashboardLayout from '@/components/layout/DashboardLayout';
import {
  EnhancedMetricCard,
  RevenueTrendChart,
  DistributionChart,
  ServiceStatusOverview,
  BookingStatsCard,
} from '@/components/dashboard';
import { pageVariants, containerVariants, itemVariants } from '@/lib/animations';
import { getDashboardStats, getBookingsTrend, getServiceDistribution } from '@/services/dashboardService';
import { useApi } from '@/hooks/useApi';
import { format } from 'date-fns';

const MotionBox = motion(Box);

export default function EnhancedDashboardPage() {
  const [timeRange] = useState('7d');
  const statsState = useApi(() => getDashboardStats(), [timeRange]);
  const trendState = useApi(() => getBookingsTrend(), [timeRange]);
  const distributionState = useApi(() => getServiceDistribution(), [timeRange]);

  const loading = statsState.loading || trendState.loading || distributionState.loading;
  const error = statsState.error || trendState.error || distributionState.error;

  const trendData = trendState.data?.map((item) => ({
    date: format(new Date(item.date), 'MMM dd'),
    count: item.count,
  })) || [];

  const distributionData = distributionState.data || [];

  return (
    <DashboardLayout>
      <MotionBox variants={pageVariants} initial="initial" animate="animate">
        <Box sx={{ mb: 4 }}>
          <Typography variant="h4" sx={{ fontWeight: 700, mb: 1 }}>
            Dashboard
          </Typography>
          <Typography variant="body2" sx={{ color: 'text.secondary' }}>
            Real-time business metrics and analytics
          </Typography>
        </Box>

        {loading && (
          <Box sx={{ display: 'flex', justifyContent: 'center', p: 4 }}>
            <CircularProgress />
          </Box>
        )}

        {error && (
          <Paper sx={{ p: 3, mb: 3, backgroundColor: '#fee2e2', color: '#991b1b' }}>
            <Typography>Error loading dashboard data. Please try again.</Typography>
          </Paper>
        )}

        {!loading && !error && (
          <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', md: 'repeat(2, 1fr)', lg: 'repeat(4, 1fr)' }, gap: 2, mb: 3 }}>
            <motion.div variants={itemVariants} initial="initial" animate="animate">
              <EnhancedMetricCard
                title="Total Revenue"
                value={`₹${statsState.data?.totalRevenue?.toLocaleString() || '0'}`}
                trend="up"
                trendValue="12.5%"
              />
            </motion.div>

            <motion.div variants={itemVariants} initial="initial" animate="animate">
              <EnhancedMetricCard
                title="Active Bookings"
                value={`${statsState.data?.activeJobs || '0'}`}
                trend="up"
                trendValue="8.2%"
              />
            </motion.div>

            <motion.div variants={itemVariants} initial="initial" animate="animate">
              <EnhancedMetricCard
                title="Online Providers"
                value={`${statsState.data?.onlineProviders || '0'}`}
                trend="neutral"
                trendValue="0%"
              />
            </motion.div>

            <motion.div variants={itemVariants} initial="initial" animate="animate">
              <EnhancedMetricCard
                title="Pending Approvals"
                value={`${statsState.data?.pendingApprovals || '0'}`}
                trend="down"
                trendValue="-3.2%"
              />
            </motion.div>
          </Box>
        )}

        {!loading && !error && (
          <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', md: 'repeat(2, 1fr)' }, gap: 3 }}>
            <motion.div variants={itemVariants} initial="initial" animate="animate">
              <Paper sx={{ p: 3 }}>
                <RevenueTrendChart
                  title="Revenue Trend"
                  data={trendData}
                  trend="up"
                  trendValue={15}
                />
              </Paper>
            </motion.div>

            <motion.div variants={itemVariants} initial="initial" animate="animate">
              <Paper sx={{ p: 3 }}>
                <DistributionChart
                  title="Service Distribution"
                  data={distributionData}
                />
              </Paper>
            </motion.div>
          </Box>
        )}
      </MotionBox>
    </DashboardLayout>
  );
}
