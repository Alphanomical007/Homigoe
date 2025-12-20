'use client';

import React from 'react';
import {
  Drawer,
  List,
  ListItem,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Toolbar,
  Box,
  Divider,
  Typography,
  Chip,
  Badge,
} from '@mui/material';
import {
  Dashboard as DashboardIcon,
  BookOnline as BookingsIcon,
  People as UsersIcon,
  Business as ProvidersIcon,
  Map as MapIcon,
  Build as ServicesIcon,
  NearMe as LiveTrackIcon,
  VerifiedUser as VerifiedIcon,
  Gavel as GavelIcon,
  NotificationsActive as NotificationsIcon,
  Public as PublicIcon,
} from '@mui/icons-material';
import { useRouter, usePathname } from 'next/navigation';

const drawerWidth = 280;

const navigationItems = [
  {
    text: 'Dashboard',
    icon: DashboardIcon,
    path: '/',
    color: '#667eea',
    description: 'Overview & Analytics'
  },
  {
    text: 'Live Orders',
    icon: LiveTrackIcon,
    path: '/live-track',
    color: '#2563eb',
    description: 'Active routes & ETAs'
  },
  {
    text: 'Providers',
    icon: ProvidersIcon,
    path: '/providers',
    color: '#ff9800',
    description: 'Service providers',
    badge: 3 // Pending approvals
  },
  {
    text: 'Customers',
    icon: UsersIcon,
    path: '/users',
    color: '#9c27b0',
    description: 'Customer management'
  },
  {
    text: 'Bookings',
    icon: BookingsIcon,
    path: '/bookings',
    color: '#2196f3',
    description: 'Manage appointments',
    badge: 5 // Active bookings count
  },
  {
    text: 'Notifications',
    icon: NotificationsIcon,
    path: '/admin/notifications',
    color: '#3b82f6',
    description: 'Broadcast composer & audit'
  },
  {
    text: 'Provider Verification',
    icon: VerifiedIcon,
    path: '/providers/verification',
    color: '#22c55e',
    description: 'Review onboarding submissions'
  },
  {
    text: 'Services',
    icon: ServicesIcon,
    path: '/services',
    color: '#f44336',
    description: 'Service catalog'
  },
  {
    text: 'Service Locations',
    icon: PublicIcon,
    path: '/service-locations',
    color: '#00bcd4', // Cyan
    description: 'Geofencing & Coverage'
  },
  {
    text: 'Disputes & Refunds',
    icon: GavelIcon,
    path: '/disputes',
    color: '#fb923c',
    description: 'Resolve disputes & refunds'
  },
  {
    text: 'Marketing & Promos',
    icon: DashboardIcon,
    path: '/marketing',
    color: '#e91e63',
    description: 'Banners & Seasonal Theme'
  },
  {
    text: 'Live Heatmap',
    icon: MapIcon,
    path: '/heatmap',
    color: '#D32F2F',
    description: 'Demand vs Supply'
  },
];

const PersistentSidebar: React.FC = () => {
  const router = useRouter();
  const pathname = usePathname();

  const handleNavigation = (path: string) => {
    router.push(path);
  };

  return (
    <Drawer
      variant="permanent"
      sx={{
        display: { xs: 'none', md: 'block' },
        width: drawerWidth,
        flexShrink: 0,
        [`& .MuiDrawer-paper`]: {
          width: drawerWidth,
          boxSizing: 'border-box',
          backgroundColor: '#ffffff',
          borderRight: '1px solid rgba(15,23,42,0.06)',
          boxShadow: '4px 0 24px rgba(15, 23, 42, 0.08)',
        },
      }}
    >
      <Box sx={{ height: '100%', position: 'relative' }}>
        <Toolbar />

        {/* Sidebar Header */}
        <Box sx={{ px: 3, py: 2 }}>
          <Typography
            variant="h6"
            sx={{
              fontWeight: 'bold',
              background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
              backgroundClip: 'text',
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
              mb: 1,
            }}
          >
            Navigation
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Manage your platform
          </Typography>
        </Box>

        <Divider sx={{ mx: 2, mb: 1 }} />

        {/* Navigation Items */}
        <List sx={{ px: 2, pt: 1 }}>
          {navigationItems.map((item, index) => {
            const Icon = item.icon;
            const isActive = pathname === item.path;

            return (
              <ListItem key={item.text} disablePadding sx={{ mb: 0.5 }}>
                <ListItemButton
                  onClick={() => handleNavigation(item.path)}
                  sx={{
                    borderRadius: 3,
                    minHeight: 56,
                    backgroundColor: isActive ? `${item.color}15` : 'transparent',
                    border: isActive ? `1px solid ${item.color}30` : '1px solid transparent',
                    color: isActive ? item.color : 'text.primary',
                    position: 'relative',
                    overflow: 'hidden',
                    '&:hover': {
                      backgroundColor: isActive ? `${item.color}20` : 'action.hover',
                      transform: 'translateX(4px)',
                      '& .nav-icon': {
                        transform: 'scale(1.1) rotate(5deg)',
                      },
                    },
                    '&:before': isActive ? {
                      content: '""',
                      position: 'absolute',
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 4,
                      backgroundColor: item.color,
                      borderRadius: '0 4px 4px 0',
                    } : {},
                    transition: 'all 0.3s cubic-bezier(0.4, 0, 0.2, 1)',
                    animation: `slideIn 0.3s ease-out ${index * 0.1}s both`,
                    '@keyframes slideIn': {
                      '0%': {
                        opacity: 0,
                        transform: 'translateX(-20px)',
                      },
                      '100%': {
                        opacity: 1,
                        transform: 'translateX(0)',
                      },
                    },
                  }}
                >
                  <ListItemIcon
                    className="nav-icon"
                    sx={{
                      color: isActive ? item.color : 'text.secondary',
                      minWidth: 44,
                      transition: 'all 0.3s ease-in-out',
                      '& svg': {
                        fontSize: '1.4rem',
                      },
                    }}
                  >
                    <Badge
                      badgeContent={item.badge}
                      color="error"
                      variant="dot"
                      sx={{
                        '& .MuiBadge-badge': {
                          right: -2,
                          top: -2,
                          border: `2px solid white`,
                          padding: '0 4px',
                        },
                      }}
                    >
                      <Icon />
                    </Badge>
                  </ListItemIcon>
                  <ListItemText
                    primary={
                      <Typography
                        variant="body1"
                        sx={{
                          fontWeight: isActive ? 'bold' : 'medium',
                          fontSize: '0.95rem',
                        }}
                      >
                        {item.text}
                      </Typography>
                    }
                    secondary={
                      <Typography
                        variant="caption"
                        sx={{
                          color: isActive ? `${item.color}80` : 'rgba(15,23,42,0.62)',
                          fontSize: '0.75rem',
                          mt: 0.5,
                        }}
                      >
                        {item.description}
                      </Typography>
                    }
                  />
                  {item.badge && (
                    <Chip
                      label={item.badge}
                      size="small"
                      sx={{
                        height: 20,
                        fontSize: '0.7rem',
                        backgroundColor: isActive ? item.color : 'error.main',
                        color: 'white',
                        fontWeight: 'bold',
                      }}
                    />
                  )}
                </ListItemButton>
              </ListItem>
            );
          })}
        </List>

        {/* Footer Section */}
        <Box
          sx={{
            position: 'absolute',
            bottom: 0,
            left: 0,
            right: 0,
            p: 2,
            background: 'linear-gradient(180deg, transparent 0%, rgba(0,0,0,0.02) 100%)',
          }}
        >
          <Box
            sx={{
              p: 2,
              borderRadius: 2,
              backgroundColor: 'rgba(102, 126, 234, 0.1)',
              border: '1px solid rgba(102, 126, 234, 0.2)',
              textAlign: 'center',
            }}
          >
            <Typography variant="body2" color="primary" fontWeight="bold">
              System Status
            </Typography>
            <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'center', mt: 1 }}>
              <Box
                sx={{
                  width: 8,
                  height: 8,
                  borderRadius: '50%',
                  backgroundColor: '#4caf50',
                  mr: 1,
                  animation: 'pulse 2s infinite',
                  '@keyframes pulse': {
                    '0%': { opacity: 1 },
                    '50%': { opacity: 0.5 },
                    '100%': { opacity: 1 },
                  },
                }}
              />
              <Typography variant="caption" color="text.secondary">
                All systems operational
              </Typography>
            </Box>
          </Box>
        </Box>
      </Box>
    </Drawer>
  );
};

export default PersistentSidebar;