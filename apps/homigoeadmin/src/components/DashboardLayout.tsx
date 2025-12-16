'use client';

// Updated: Sidebar redesign with professional styling - October 4, 2025

import React, { useState } from 'react';
import {
  AppBar,
  Box,
  CssBaseline,
  Drawer,
  IconButton,
  List,
  ListItem,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Toolbar,
  Typography,
  Avatar,
  Divider,
  useTheme,
  useMediaQuery,
  Badge,
  Tooltip,
} from '@mui/material';
import {
  Menu as MenuIcon,
  Dashboard as DashboardIcon,
  People as PeopleIcon,
  Person as PersonIcon,
  Assignment as AssignmentIcon,
  Map as MapIcon,
  Settings as SettingsIcon,
  Notifications as NotificationsIcon,
  Logout as LogoutIcon,
  ChevronLeft as ChevronLeftIcon,
  ChevronRight as ChevronRightIcon,
  Gavel as GavelIcon,
  Security as SecurityIcon,
} from '@mui/icons-material';
import { useRouter, usePathname } from 'next/navigation';

const drawerWidth = 280;
const collapsedDrawerWidth = 73;

interface DashboardLayoutProps {
  children: React.ReactNode;
}

import {
  Category as CategoryIcon,
  Handyman as HandymanIcon,
  Timeline as TimelineIcon,
} from '@mui/icons-material';

const menuItems = [
  { text: 'Dashboard', icon: <DashboardIcon />, path: '/' },
  { text: 'Live Map', icon: <MapIcon />, path: '/live-map' },
  { text: 'Bookings', icon: <AssignmentIcon />, path: '/bookings' },
  { text: 'Services', icon: <CategoryIcon />, path: '/services' },
  { text: 'Providers', icon: <HandymanIcon />, path: '/providers' },
  { text: 'Users', icon: <PeopleIcon />, path: '/users' },
  { text: 'Notifications', icon: <NotificationsIcon />, path: '/admin/notifications' },
  { text: 'Disputes & Refunds', icon: <GavelIcon />, path: '/disputes' },
  { text: 'Audit Logs', icon: <SecurityIcon />, path: '/audit-logs' },
  // { text: 'Settings', icon: <SettingsIcon />, path: '/settings' },
];

export default function DashboardLayout({ children }: DashboardLayoutProps) {
  const theme = useTheme();
  const router = useRouter();
  const pathname = usePathname();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));

  const [mobileOpen, setMobileOpen] = useState(false);
  const [desktopOpen, setDesktopOpen] = useState(true);

  const handleDrawerToggle = () => {
    if (isMobile) {
      setMobileOpen(!mobileOpen);
    } else {
      setDesktopOpen(!desktopOpen);
    }
  };

  const handleLogout = () => {
    // TODO: Implement Firebase logout
    router.push('/login');
  };

  const drawer = (
    <Box
      sx={{
        height: '100%',
        display: 'flex',
        flexDirection: 'column',
        backgroundColor: 'background.paper',
      }}
    >
      {/* Logo Section */}
      <Box
        sx={{
          p: desktopOpen || isMobile ? 3 : 2,
          display: 'flex',
          alignItems: 'center',
          justifyContent: desktopOpen || isMobile ? 'flex-start' : 'center',
          gap: 2,
          minHeight: 80,
        }}
      >
        <Box
          sx={{
            width: 40,
            height: 40,
            borderRadius: 2,
            background: 'linear-gradient(135deg, #2563eb 0%, #8b5cf6 100%)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            color: 'white',
            fontWeight: 'bold',
            fontSize: '1.25rem',
            boxShadow: '0px 4px 12px rgba(37, 99, 235, 0.3)',
          }}
        >
          H
        </Box>
        {(desktopOpen || isMobile) && (
          <Typography variant="h6" fontWeight={700} color="primary" noWrap>
            Homigoe Admin
          </Typography>
        )}
      </Box>

      <Divider sx={{ borderColor: 'rgba(0, 0, 0, 0.08)' }} />

      {/* Navigation Menu */}
      <List sx={{ px: 2, py: 2, flexGrow: 1 }}>
        {menuItems.map((item) => {
          const isActive = pathname === item.path;

          const listItemButton = (
            <ListItemButton
              onClick={() => {
                router.push(item.path);
                if (isMobile) setMobileOpen(false);
              }}
              sx={{
                borderRadius: 2,
                py: 1.5,
                px: desktopOpen || isMobile ? 2 : 1.5,
                mb: 0.5,
                position: 'relative',
                backgroundColor: isActive
                  ? 'rgba(37, 99, 235, 0.08)'
                  : 'transparent',
                color: isActive ? 'primary.main' : 'text.primary',
                transition: 'all 0.2s ease-in-out',
                '&:hover': {
                  backgroundColor: isActive
                    ? 'rgba(37, 99, 235, 0.12)'
                    : 'rgba(0, 0, 0, 0.04)',
                  transform: 'translateX(4px)',
                },
                // Active indicator bar on the left
                '&::before': isActive ? {
                  content: '""',
                  position: 'absolute',
                  left: 0,
                  top: '50%',
                  transform: 'translateY(-50%)',
                  width: 4,
                  height: 24,
                  backgroundColor: 'primary.main',
                  borderRadius: '0 4px 4px 0',
                } : {},
              }}
            >
              <ListItemIcon
                sx={{
                  color: isActive ? 'primary.main' : 'text.secondary',
                  minWidth: desktopOpen || isMobile ? 40 : 'auto',
                  justifyContent: 'center',
                  transition: 'color 0.2s ease-in-out',
                }}
              >
                {item.icon}
              </ListItemIcon>
              {(desktopOpen || isMobile) && (
                <ListItemText
                  primary={item.text}
                  primaryTypographyProps={{
                    fontWeight: isActive ? 600 : 500,
                    fontSize: '0.9375rem',
                    color: isActive ? 'primary.main' : 'text.primary',
                  }}
                />
              )}
            </ListItemButton>
          );

          return (
            <ListItem key={item.text} disablePadding>
              {!desktopOpen && !isMobile ? (
                <Tooltip title={item.text} placement="right" arrow>
                  {listItemButton}
                </Tooltip>
              ) : (
                listItemButton
              )}
            </ListItem>
          );
        })}
      </List>

      <Divider sx={{ borderColor: 'rgba(0, 0, 0, 0.08)' }} />

      {/* Collapse/Expand Button (Desktop Only) */}
      {!isMobile && (
        <Box sx={{ px: 2, py: 1.5 }}>
          <IconButton
            onClick={handleDrawerToggle}
            sx={{
              width: '100%',
              borderRadius: 2,
              py: 1.5,
              backgroundColor: 'rgba(0, 0, 0, 0.02)',
              '&:hover': {
                backgroundColor: 'rgba(37, 99, 235, 0.08)',
                color: 'primary.main',
              },
            }}
          >
            {desktopOpen ? <ChevronLeftIcon /> : <ChevronRightIcon />}
          </IconButton>
        </Box>
      )}

      <Divider sx={{ borderColor: 'rgba(0, 0, 0, 0.08)' }} />

      {/* Logout Button */}
      <List sx={{ px: 2, py: 2 }}>
        <ListItem disablePadding>
          <Tooltip
            title={!desktopOpen && !isMobile ? 'Logout' : ''}
            placement="right"
            arrow
          >
            <ListItemButton
              onClick={handleLogout}
              sx={{
                borderRadius: 2,
                py: 1.5,
                px: desktopOpen || isMobile ? 2 : 1.5,
                color: 'text.secondary',
                transition: 'all 0.2s ease-in-out',
                '&:hover': {
                  backgroundColor: 'rgba(239, 68, 68, 0.08)',
                  color: 'error.main',
                  transform: 'translateX(4px)',
                  '& .MuiListItemIcon-root': {
                    color: 'error.main',
                  },
                },
              }}
            >
              <ListItemIcon
                sx={{
                  minWidth: desktopOpen || isMobile ? 40 : 'auto',
                  justifyContent: 'center',
                  transition: 'color 0.2s ease-in-out',
                }}
              >
                <LogoutIcon />
              </ListItemIcon>
              {(desktopOpen || isMobile) && (
                <ListItemText
                  primary="Logout"
                  primaryTypographyProps={{
                    fontWeight: 500,
                    fontSize: '0.9375rem',
                  }}
                />
              )}
            </ListItemButton>
          </Tooltip>
        </ListItem>
      </List>
    </Box>
  );

  return (
    <Box
      sx={{
        display: 'flex',
        minHeight: '100vh',
        backgroundColor: 'background.default',
        // Optional: Subtle gradient overlay for extra "slickness" if desired, but kept minimal
        // background: (theme) => theme.palette.mode === 'dark' 
        //   ? 'linear-gradient(180deg, #111827 0%, #000000 100%)' 
        //   : 'background.default'
      }}
    >
      <CssBaseline />

      {/* AppBar */}
      <AppBar
        position="fixed"
        elevation={0}
        sx={{
          width: {
            md: desktopOpen ? `calc(100% - ${drawerWidth}px)` : `calc(100% - ${collapsedDrawerWidth}px)`,
          },
          ml: {
            md: desktopOpen ? `${drawerWidth}px` : `${collapsedDrawerWidth}px`,
          },
          backgroundColor: 'rgba(15, 23, 42, 0.75)',
          color: 'rgba(255,255,255,0.9)',
          borderBottom: '1px solid rgba(255, 255, 255, 0.08)',
          boxShadow: '0 20px 70px rgba(0,0,0,0.35)',
          backdropFilter: 'blur(14px)',
          transition: theme.transitions.create(['width', 'margin'], {
            easing: theme.transitions.easing.sharp,
            duration: theme.transitions.duration.leavingScreen,
          }),
        }}
      >
        <Toolbar>
          <IconButton
            color="inherit"
            aria-label="toggle drawer"
            edge="start"
            onClick={handleDrawerToggle}
            sx={{
              mr: 2,
              display: { md: 'none' },
            }}
          >
            <MenuIcon />
          </IconButton>

          <Typography variant="h6" noWrap component="div" sx={{ flexGrow: 1, fontWeight: 600 }}>
            {menuItems.find((item) => item.path === pathname)?.text || 'Dashboard'}
          </Typography>

          <IconButton color="inherit" sx={{ mr: 1 }}>
            <Badge badgeContent={3} color="error">
              <NotificationsIcon />
            </Badge>
          </IconButton>

          <Avatar
            sx={{
              width: 36,
              height: 36,
              bgcolor: 'primary.main',
              cursor: 'pointer',
            }}
          >
            A
          </Avatar>
        </Toolbar>
      </AppBar>

      {/* Drawer - Mobile */}
      <Drawer
        variant="temporary"
        open={mobileOpen}
        onClose={handleDrawerToggle}
        ModalProps={{
          keepMounted: true,
        }}
        sx={{
          display: { xs: 'block', md: 'none' },
          '& .MuiDrawer-paper': {
            boxSizing: 'border-box',
            width: drawerWidth,
            backgroundColor: 'background.paper',
            borderRight: '1px solid rgba(0, 0, 0, 0.12)',
          },
        }}
      >
        {drawer}
      </Drawer>

      {/* Drawer - Desktop */}
      <Drawer
        variant="permanent"
        sx={{
          display: { xs: 'none', md: 'block' },
          width: desktopOpen ? drawerWidth : collapsedDrawerWidth,
          flexShrink: 0,
          '& .MuiDrawer-paper': {
            width: desktopOpen ? drawerWidth : collapsedDrawerWidth,
            boxSizing: 'border-box',
            background: 'linear-gradient(180deg, rgba(255,255,255,0.06) 0%, rgba(255,255,255,0.02) 100%)',
            borderRight: '1px solid rgba(255, 255, 255, 0.08)',
            boxShadow: '12px 0 40px rgba(0,0,0,0.18)',
            transition: theme.transitions.create('width', {
              easing: theme.transitions.easing.sharp,
              duration: theme.transitions.duration.enteringScreen,
            }),
            overflowX: 'hidden',
            backdropFilter: 'blur(18px)',
            '&:hover': {
              boxShadow: '14px 0 50px rgba(0,0,0,0.22)',
            },
          },
        }}
        open={desktopOpen}
      >
        {drawer}
      </Drawer>

      {/* Main Content */}
      <Box
        component="main"
        sx={{
          flexGrow: 1,
          p: 3,
          width: {
            md: desktopOpen ? `calc(100% - ${drawerWidth}px)` : `calc(100% - ${collapsedDrawerWidth}px)`,
          },
          mt: 8,
          backgroundColor: 'background.default',
          minHeight: '100vh',
        }}
      >
        {children}
      </Box>
    </Box>
  );
}

