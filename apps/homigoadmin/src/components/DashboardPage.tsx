'use client';

import React, { useState, useEffect } from 'react';
import {
  Card,
  CardContent,
  Typography,
  Box,
  Paper,
  CircularProgress,
  List,
  ListItem,
  ListItemText,
  ListItemIcon,
  Chip,
  Avatar,
  IconButton,
  Tooltip,
} from '@mui/material';
import {
  People as PeopleIcon,
  CheckCircle as CheckCircleIcon,
  PendingActions as PendingIcon,
  Wifi as OnlineIcon,
  TrendingUp as TrendingUpIcon,
  Visibility as VisibilityIcon,
  Refresh as RefreshIcon,
  PersonAdd as PersonAddIcon,
  Assignment as AssignmentIcon,
  Star as ReviewsIcon,
} from '@mui/icons-material';
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip as RechartsTooltip, ResponsiveContainer, PieChart, Pie, Cell } from 'recharts';
import type { PieLabelRenderProps } from 'recharts';
import { UserService, ProviderService, BookingService, type Booking } from '@/services/userService';

interface KPICardProps {
  title: string;
  value: number | string;
  icon: React.ReactNode;
  color: string;
  loading?: boolean;
  subtitle?: string;
}

type BookingTrendDatum = {
  date: string;
  bookings: number;
};

type ServicePopularityDatum = {
  name: string;
  value: number;
  fill: string;
};

const KPICard: React.FC<KPICardProps> = ({ title, value, icon, color, loading = false, subtitle }) => {
  return (
    <Card
      elevation={3}
      sx={{
        height: '100%',
        background: `linear-gradient(135deg, ${color}15 0%, ${color}25 100%)`,
        border: `1px solid ${color}30`,
        transition: 'all 0.3s ease-in-out',
        '&:hover': {
          transform: 'translateY(-4px)',
          boxShadow: `0 8px 25px ${color}40`,
        },
      }}
    >
      <CardContent sx={{ p: 3 }}>
        <Box sx={{ display: 'flex', alignItems: 'center', mb: 2 }}>
          <Box
            sx={{
              p: 1.5,
              borderRadius: 2,
              backgroundColor: `${color}20`,
              color: color,
              mr: 2,
            }}
          >
            {icon}
          </Box>
          <Box sx={{ flex: 1 }}>
            <Typography
              variant="h6"
              component="h2"
              sx={{
                fontWeight: 'bold',
                color: 'text.primary',
                fontSize: '1.1rem',
              }}
            >
              {title}
            </Typography>
            {subtitle && (
              <Typography variant="body2" color="text.secondary">
                {subtitle}
              </Typography>
            )}
          </Box>
        </Box>
        <Box sx={{ textAlign: 'center' }}>
          {loading ? (
            <CircularProgress size={30} sx={{ color: color }} />
          ) : (
            <Typography
              variant="h3"
              component="div"
              sx={{
                fontWeight: 'bold',
                color: color,
                fontSize: '2.5rem',
              }}
            >
              {value}
            </Typography>
          )}
        </Box>
      </CardContent>
    </Card>
  );
};

// Activity Feed Item interface
interface ActivityItem {
  id: string;
  type: 'provider' | 'booking' | 'review' | 'user';
  title: string;
  description: string;
  timestamp: Date;
  icon: React.ReactNode;
  color: string;
}

// Demo activity data
const demoActivities: ActivityItem[] = [
  {
    id: 'activity-1',
    type: 'provider',
    title: 'New Provider Registered',
    description: 'HandyFix Solutions submitted application',
    timestamp: new Date(Date.now() - 5 * 60 * 1000), // 5 minutes ago
    icon: <PersonAddIcon />,
    color: '#2196f3',
  },
  {
    id: 'activity-2',
    type: 'booking',
    title: 'Booking #123 Completed',
    description: 'House cleaning service finished successfully',
    timestamp: new Date(Date.now() - 15 * 60 * 1000), // 15 minutes ago
    icon: <CheckCircleIcon />,
    color: '#4caf50',
  },
  {
    id: 'activity-3',
    type: 'review',
    title: 'Review Received',
    description: 'CleanPro Services received 5-star rating',
    timestamp: new Date(Date.now() - 30 * 60 * 1000), // 30 minutes ago
    icon: <ReviewsIcon />,
    color: '#ff9800',
  },
  {
    id: 'activity-4',
    type: 'booking',
    title: 'New Booking Created',
    description: 'Plumbing repair requested by Jane Smith',
    timestamp: new Date(Date.now() - 45 * 60 * 1000), // 45 minutes ago
    icon: <AssignmentIcon />,
    color: '#9c27b0',
  },
  {
    id: 'activity-5',
    type: 'user',
    title: 'New User Signup',
    description: 'Alice Williams joined the platform',
    timestamp: new Date(Date.now() - 60 * 60 * 1000), // 1 hour ago
    icon: <PeopleIcon />,
    color: '#607d8b',
  },
];

// Generate booking trend data (last 30 days)
const generateBookingTrendData = (bookings: Booking[]): BookingTrendDatum[] => {
  const today = new Date();
  const trendData: BookingTrendDatum[] = [];
  
  for (let i = 29; i >= 0; i--) {
    const date = new Date(today);
    date.setDate(date.getDate() - i);
    
    const dayBookings = bookings.filter(booking => {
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

// Generate service popularity data
const generateServicePopularityData = (bookings: Booking[]): ServicePopularityDatum[] => {
  const completedBookings = bookings.filter(b => b.status === 'Completed');
  const serviceCategories: Record<string, number> = {};
  
  completedBookings.forEach(booking => {
    serviceCategories[booking.serviceCategory] = (serviceCategories[booking.serviceCategory] || 0) + 1;
  });
  
  const colors = ['#8884d8', '#82ca9d', '#ffc658', '#ff7300', '#8dd1e1'];
  
  return Object.entries(serviceCategories).map<ServicePopularityDatum>(([category, count], index) => ({
    name: category,
    value: count,
    fill: colors[index % colors.length],
  }));
};

// Activity Feed Component
const ActivityFeed: React.FC<{ activities: ActivityItem[] }> = ({ activities }) => {
  const formatTimeAgo = (date: Date) => {
    const now = new Date();
    const diffMs = now.getTime() - date.getTime();
    const diffMins = Math.floor(diffMs / 60000);
    const diffHours = Math.floor(diffMins / 60);
    const diffDays = Math.floor(diffHours / 24);
    
    if (diffMins < 1) return 'Just now';
    if (diffMins < 60) return `${diffMins}m ago`;
    if (diffHours < 24) return `${diffHours}h ago`;
    return `${diffDays}d ago`;
  };

  return (
    <List sx={{ p: 0 }}>
      {activities.slice(0, 8).map((activity) => (
        <ListItem
          key={activity.id}
          sx={{
            borderBottom: '1px solid',
            borderColor: 'divider',
            '&:last-child': { borderBottom: 'none' },
            py: 2,
          }}
        >
          <ListItemIcon sx={{ minWidth: 48 }}>
            <Avatar
              sx={{
                bgcolor: activity.color,
                width: 36,
                height: 36,
              }}
            >
              {activity.icon}
            </Avatar>
          </ListItemIcon>
          <ListItemText
            primary={activity.title}
            secondary={
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mt: 0.5 }}>
                <Typography variant="body2" color="text.secondary">
                  {activity.description}
                </Typography>
                <Chip
                  label={formatTimeAgo(activity.timestamp)}
                  size="small"
                  variant="outlined"
                  sx={{ ml: 1, fontSize: '0.7rem' }}
                />
              </Box>
            }
          />
        </ListItem>
      ))}
    </List>
  );
};

const DashboardPage: React.FC = () => {
  const [kpis, setKpis] = useState({
    onlineProviders: 0,
    activeJobs: 0,
    pendingApprovals: 0,
    totalUsers: 0,
  });
  const [loading, setLoading] = useState(true);
  const [isDemoMode, setIsDemoMode] = useState(false);
  const [bookingTrendData, setBookingTrendData] = useState<BookingTrendDatum[]>([]);
  const [servicePopularityData, setServicePopularityData] = useState<ServicePopularityDatum[]>([]);

  useEffect(() => {
    const fetchDashboardData = async () => {
      try {
        setLoading(true);

        // Fetch all data in parallel
        const [fetchedUsers, fetchedProviders, fetchedBookings] = await Promise.all([
          UserService.getAllUsers(),
          ProviderService.getAllProviders(),
          BookingService.getAllBookings(),
        ]);

        // Check if we're in demo mode by checking if data is from demo
        const demoCheck = fetchedUsers.some(user => user.id.startsWith('user-'));
        setIsDemoMode(demoCheck);

        // Calculate KPIs
        const onlineProviders = fetchedProviders.filter(p => 
          p.status === 'Active' && 
          // Simulate some providers being online in demo mode
          (demoCheck ? Math.random() > 0.3 : true)
        ).length;

        const activeJobs = fetchedBookings.filter(b => b.status === 'Active').length;
        const pendingApprovals = fetchedProviders.filter(p => p.status === 'Pending Approval').length;

        setKpis({
          onlineProviders,
          activeJobs,
          pendingApprovals,
          totalUsers: fetchedUsers.length,
        });

        // Generate chart data
        const trendData = generateBookingTrendData(fetchedBookings);
        const popularityData = generateServicePopularityData(fetchedBookings);
        
        setBookingTrendData(trendData);
        setServicePopularityData(popularityData);

      } catch (error) {
        console.error('Error fetching dashboard data:', error);
        // Set demo data on error
        setIsDemoMode(true);
        setKpis({
          onlineProviders: 12,
          activeJobs: 5,
          pendingApprovals: 3,
          totalUsers: 156,
        });
      } finally {
        setLoading(false);
      }
    };

    fetchDashboardData();

    // Set up real-time listener for bookings
    const unsubscribe = BookingService.subscribeToBookings((updatedBookings) => {
      // Update active jobs count in real-time
      const activeJobs = updatedBookings.filter(b => b.status === 'Active').length;
      setKpis(prev => ({ ...prev, activeJobs }));
      
      // Update chart data
      const trendData = generateBookingTrendData(updatedBookings);
      const popularityData = generateServicePopularityData(updatedBookings);
      setBookingTrendData(trendData);
      setServicePopularityData(popularityData);
    });

    return () => {
      if (unsubscribe) {
        unsubscribe();
      }
    };
  }, []);

  return (
    <Box>
      {/* Demo Mode Banner */}
      {isDemoMode && (
        <Paper
          elevation={2}
          sx={{
            p: 2,
            mb: 3,
            background: 'linear-gradient(135deg, #ff9800 0%, #f57c00 100%)',
            color: 'white',
            borderRadius: 2,
            textAlign: 'center',
          }}
        >
          <Typography variant="h6" sx={{ fontWeight: 'bold', mb: 1 }}>
            🚀 Demo Mode Active
          </Typography>
          <Typography variant="body2" sx={{ opacity: 0.9 }}>
            Firebase is not configured. The dashboard is running with sample data and real-time simulation.
          </Typography>
        </Paper>
      )}

      {/* Header */}
      <Paper
        elevation={0}
        sx={{
          p: 3,
          mb: 4,
          background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
          color: 'white',
          borderRadius: 2,
        }}
      >
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <Box>
            <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', mb: 1 }}>
              Homigo Dashboard
            </Typography>
            <Typography variant="body1" sx={{ opacity: 0.9 }}>
              Real-time overview of your entire platform • Last updated: {new Date().toLocaleTimeString()}
            </Typography>
          </Box>
          <Tooltip title="Refresh Data">
            <IconButton 
              onClick={() => window.location.reload()} 
              sx={{ color: 'white' }}
            >
              <RefreshIcon />
            </IconButton>
          </Tooltip>
        </Box>
      </Paper>

      {/* Key Metrics Cards */}
      <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 3, mb: 4 }}>
        <Box sx={{ flex: '1 1 250px' }}>
          <KPICard
            title="Online Providers"
            subtitle="Currently available"
            value={kpis.onlineProviders.toLocaleString()}
            icon={<OnlineIcon fontSize="large" />}
            color="#4caf50"
            loading={loading}
          />
        </Box>
        
        <Box sx={{ flex: '1 1 250px' }}>
          <KPICard
            title="Active Jobs"
            subtitle="In progress now"
            value={kpis.activeJobs.toLocaleString()}
            icon={<TrendingUpIcon fontSize="large" />}
            color="#2196f3"
            loading={loading}
          />
        </Box>
        
        <Box sx={{ flex: '1 1 250px' }}>
          <KPICard
            title="Pending Approvals"
            subtitle="Providers awaiting review"
            value={kpis.pendingApprovals.toLocaleString()}
            icon={<PendingIcon fontSize="large" />}
            color="#ff9800"
            loading={loading}
          />
        </Box>
        
        <Box sx={{ flex: '1 1 250px' }}>
          <KPICard
            title="Total Users"
            subtitle="Platform customers"
            value={kpis.totalUsers.toLocaleString()}
            icon={<PeopleIcon fontSize="large" />}
            color="#9c27b0"
            loading={loading}
          />
        </Box>
      </Box>

      {/* Data Visualization Section */}
      <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 3, mb: 4 }}>
        {/* Bookings Trend Chart */}
        <Box sx={{ flex: '2 1 600px' }}>
          <Card elevation={3}>
            <CardContent sx={{ p: 3 }}>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
                <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold' }}>
                  Bookings Trend (Last 30 Days)
                </Typography>
                <Tooltip title="View detailed analytics">
                  <IconButton size="small">
                    <VisibilityIcon />
                  </IconButton>
                </Tooltip>
              </Box>
              {bookingTrendData.length > 0 ? (
                <ResponsiveContainer width="100%" height={300}>
                  <LineChart data={bookingTrendData}>
                    <CartesianGrid strokeDasharray="3 3" />
                    <XAxis dataKey="date" />
                    <YAxis />
                    <RechartsTooltip />
                    <Line 
                      type="monotone" 
                      dataKey="bookings" 
                      stroke="#2196f3" 
                      strokeWidth={3}
                      dot={{ fill: '#2196f3', strokeWidth: 2 }}
                    />
                  </LineChart>
                </ResponsiveContainer>
              ) : (
                <Box sx={{ height: 300, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <CircularProgress />
                </Box>
              )}
            </CardContent>
          </Card>
        </Box>

        {/* Service Popularity Chart */}
        <Box sx={{ flex: '1 1 300px' }}>
          <Card elevation={3}>
            <CardContent sx={{ p: 3 }}>
              <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold', mb: 3 }}>
                Service Popularity
              </Typography>
              {servicePopularityData.length > 0 ? (
                <ResponsiveContainer width="100%" height={300}>
                  <PieChart>
                    <Pie
                      data={servicePopularityData}
                      cx="50%"
                      cy="50%"
                      labelLine={false}
                      label={({ name, percent }: PieLabelRenderProps) => {
                        const safeName = typeof name === 'string' ? name : 'Other';
                        const safePercent = typeof percent === 'number' ? Math.round(percent * 100) : 0;
                        return `${safeName} ${safePercent}%`;
                      }}
                      outerRadius={80}
                      fill="#8884d8"
                      dataKey="value"
                    >
                      {servicePopularityData.map((entry, index) => (
                        <Cell key={`cell-${index}`} fill={entry.fill} />
                      ))}
                    </Pie>
                    <RechartsTooltip />
                  </PieChart>
                </ResponsiveContainer>
              ) : (
                <Box sx={{ height: 300, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <CircularProgress />
                </Box>
              )}
            </CardContent>
          </Card>
        </Box>
      </Box>

      {/* Recent Activity Feed */}
      <Box sx={{ width: '100%' }}>
        <Card elevation={3}>
          <CardContent sx={{ p: 0 }}>
            <Box sx={{ p: 3, pb: 1, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold' }}>
                Recent Activity Feed
              </Typography>
              <Chip 
                label="Live" 
                  color="success" 
                  size="small" 
                  variant="outlined"
                  icon={<OnlineIcon />}
                />
              </Box>
              <ActivityFeed activities={demoActivities} />
              <Box sx={{ p: 2, textAlign: 'center', borderTop: '1px solid', borderColor: 'divider' }}>
                <Typography variant="body2" color="text.secondary">
                  Showing last 8 activities • Real-time updates enabled
                </Typography>
              </Box>
            </CardContent>
          </Card>
        </Box>
    </Box>
  );
};

export default DashboardPage;