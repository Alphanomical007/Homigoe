'use client';

// Updated: Sidebar redesign with professional styling - October 4, 2025

import React, { useState } from 'react';
import {
  Box,
  CssBaseline,
  Drawer,
  IconButton,
  List,
  ListItem,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Typography,
  Divider,
  useTheme,
  useMediaQuery,
  Tooltip,
} from '@mui/material';
import {
  Dashboard as DashboardIcon,
  People as PeopleIcon,
  Person as PersonIcon,
  Assignment as AssignmentIcon,
  Map as MapIcon,
  Settings as SettingsIcon,
  Notifications as NotificationsIcon,
  ChevronLeft as ChevronLeftIcon,
  ChevronRight as ChevronRightIcon,
  Build as BuildIcon,
  ReportProblem as ReportProblemIcon,
  Security as SecurityIcon,
} from '@mui/icons-material';
import { useRouter, usePathname } from 'next/navigation';
import TopAppBar from '../TopAppBar';

const drawerWidth = 280;
const collapsedDrawerWidth = 73;

interface DashboardLayoutProps {
  children: React.ReactNode;
}

const menuItems = [
  { text: 'Dashboard', icon: <DashboardIcon />, path: '/dashboard' },
  { text: 'Live Map', icon: <MapIcon />, path: '/live-map' },
  { text: 'Users', icon: <PeopleIcon />, path: '/users' },
  { text: 'Providers', icon: <PersonIcon />, path: '/providers' },
  { text: 'Bookings', icon: <AssignmentIcon />, path: '/bookings' },
  { text: 'Services', icon: <BuildIcon />, path: '/services' },
  { text: 'Notifications', icon: <NotificationsIcon />, path: '/admin/notifications' },
  { text: 'Disputes', icon: <ReportProblemIcon />, path: '/disputes' },
  { text: 'Settings', icon: <SettingsIcon />, path: '/settings' },
  { text: 'Audit Logs', icon: <SecurityIcon />, path: '/audit-logs' },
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

  const drawer = (
    <Box
      sx={{
        height: '100%',
        display: 'flex',
        flexDirection: 'column',
        backgroundColor: 'transparent', // Glass handled by PaperProps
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
        {(desktopOpen || isMobile) && (
          <Typography
            variant="h6"
            fontWeight={700}
            noWrap
            sx={{
              background: 'var(--radiant-gradient)',
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
            }}
          >
            Homigoe Admin
          </Typography>
        )}
      </Box>

      <Divider sx={{ borderColor: 'var(--homigoe-border)' }} />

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
                  ? 'rgba(59, 130, 246, 0.15)'
                  : 'transparent',
                color: isActive ? 'primary.main' : 'text.primary',
                transition: 'all 0.2s ease-in-out',
                '&:hover': {
                  backgroundColor: isActive
                    ? 'rgba(59, 130, 246, 0.25)'
                    : 'rgba(255, 255, 255, 0.05)',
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
                  backgroundColor: '#3b82f6', // Radiant Blue
                  borderRadius: '0 4px 4px 0',
                  boxShadow: '0 0 10px rgba(59, 130, 246, 0.5)',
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

      <Divider sx={{ borderColor: 'var(--homigoe-border)' }} />

      {/* Collapse/Expand Button (Desktop Only) */}
      {!isMobile && (
        <Box sx={{ px: 2, py: 1.5 }}>
          <IconButton
            onClick={handleDrawerToggle}
            sx={{
              width: '100%',
              borderRadius: 2,
              py: 1.5,
              backgroundColor: 'rgba(255, 255, 255, 0.03)',
              '&:hover': {
                backgroundColor: 'rgba(59, 130, 246, 0.15)',
                color: 'primary.main',
              },
            }}
          >
            {desktopOpen ? <ChevronLeftIcon /> : <ChevronRightIcon />}
          </IconButton>
        </Box>
      )}
    </Box>
  );

  return (
    <Box
      sx={{
        display: 'flex',
        minHeight: '100vh',
        background:
          'radial-gradient(circle at 20% 20%, rgba(99,102,241,0.12), transparent 32%), radial-gradient(circle at 80% 0%, rgba(59,130,246,0.16), transparent 36%), linear-gradient(180deg, #0b1224 0%, #0f172a 45%, #0b1224 100%)',
      }}
    >
      <CssBaseline />

      {/* TopAppBar */}
      <TopAppBar
        onMenuClick={handleDrawerToggle}
        open={desktopOpen}
        drawerWidth={drawerWidth}
      />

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
            background: 'linear-gradient(180deg, rgba(255,255,255,0.06) 0%, rgba(255,255,255,0.02) 100%)',
            borderRight: '1px solid rgba(255, 255, 255, 0.08)',
            boxShadow: '12px 0 40px rgba(0,0,0,0.18)',
            backdropFilter: 'blur(16px)',
          },
        }}
        PaperProps={{
          className: 'glass-panel',
          sx: {
            borderRight: '1px solid rgba(255, 255, 255, 0.08)',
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
          },
        }}
        open={desktopOpen}
        PaperProps={{
          className: 'glass-panel',
          sx: {
            margin: 2,
            height: 'calc(100% - 32px)',
            borderRight: '1px solid rgba(255, 255, 255, 0.08)',
            boxShadow: '14px 0 50px rgba(0,0,0,0.22)',
          },
        }}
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
          background: 'radial-gradient(circle at 20% 20%, rgba(99,102,241,0.12), transparent 32%), radial-gradient(circle at 80% 0%, rgba(59,130,246,0.16), transparent 36%), linear-gradient(180deg, #0b1224 0%, #0f172a 45%, #0b1224 100%)',
          minHeight: '100vh',
        }}
      >
        {children}
      </Box>
    </Box>
  );
}
