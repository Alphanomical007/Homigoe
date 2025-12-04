'use client';

import React, { useState } from 'react';
import {
  AppBar,
  Toolbar,
  Typography,
  IconButton,
  Box,
  Badge,
  Avatar,
  Menu,
  MenuItem,
  Divider,
  ListItemIcon,
  ListItemText,
  Chip,
  Tooltip,
} from '@mui/material';
import {
  Menu as MenuIcon,
  Logout,
  Notifications as NotificationsIcon,
  Settings as SettingsIcon,
  Person as PersonIcon,
  DarkMode as DarkModeIcon,
  LightMode as LightModeIcon,
} from '@mui/icons-material';
import { signOut } from 'firebase/auth';
import { useRouter } from 'next/navigation';
import { auth } from '@/lib/firebase';
import { useAuth } from '@/contexts/AuthContext';
import { useThemeMode } from '@/contexts/ThemeContext';
import { alpha, useTheme } from '@mui/material/styles';
import { NotificationService } from '@/services/notificationService';

interface TopAppBarProps {
  onMenuClick: () => void;
  open?: boolean;
  drawerWidth?: number;
}

const TopAppBar: React.FC<TopAppBarProps> = ({ onMenuClick, open = true, drawerWidth = 280 }) => {
  const { user } = useAuth();
  const router = useRouter();
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [notificationAnchorEl, setNotificationAnchorEl] = useState<null | HTMLElement>(null);
  const { mode, toggleTheme } = useThemeMode();
  const theme = useTheme();

  const handleProfileMenuOpen = (event: React.MouseEvent<HTMLElement>) => {
    setAnchorEl(event.currentTarget);
  };

  const handleProfileMenuClose = () => {
    setAnchorEl(null);
  };

  const handleNotificationMenuOpen = (event: React.MouseEvent<HTMLElement>) => {
    setNotificationAnchorEl(event.currentTarget);
  };

  const handleNotificationMenuClose = () => {
    setNotificationAnchorEl(null);
  };

  const handleThemeToggle = () => {
    toggleTheme();
  };

  const handleLogout = async () => {
    try {
      if (auth) {
        await signOut(auth);
      } else {
        // Demo mode - just reload the page
        window.location.href = '/login';
      }
    } catch (error) {
      console.error('Error signing out:', error);
    }
    handleProfileMenuClose();
  };

  const handleViewAllNotifications = () => {
    handleNotificationMenuClose();
    router.push('/admin/notifications');
  };

  // Real-time notifications
  const [notifications, setNotifications] = useState<unknown[]>([]);

  React.useEffect(() => {
    if (user?.uid) {
      const unsubscribe = NotificationService.subscribeToNotifications(user.uid, (newNotifications: unknown[]) => {
        setNotifications(newNotifications);
      });
      return () => unsubscribe();
    }
  }, [user]);

  return (
    <>
      <AppBar
        position="fixed"
        className="frosted-toolbar" // Use the new glassmorphism class
        sx={{
          zIndex: (theme) => theme.zIndex.drawer + 1,
          transition: theme.transitions.create(['width', 'margin'], {
            easing: theme.transitions.easing.sharp,
            duration: theme.transitions.duration.leavingScreen,
          }),
          ...(open && {
            marginLeft: `${drawerWidth}px`,
            width: `calc(100% - ${drawerWidth}px)`,
            transition: theme.transitions.create(['width', 'margin'], {
              easing: theme.transitions.easing.sharp,
              duration: theme.transitions.duration.enteringScreen,
            }),
          }),
        }}
      >
        <Toolbar>
          <IconButton
            color="inherit"
            aria-label="open drawer"
            edge="start"
            onClick={onMenuClick}
            sx={{
              mr: 2,
              borderRadius: 12,
              padding: 1,
              display: { md: 'none' }, // Only show on mobile if drawer is permanent on desktop
              '&:hover': {
                backgroundColor: alpha(theme.palette.primary.main, 0.12),
              },
            }}
          >
            <MenuIcon />
          </IconButton>

          {/* Desktop Toggle (if needed) - DashboardLayout handles this separately usually, but we can add it here if we want the toggle in the bar */}
          <IconButton
            color="inherit"
            aria-label="toggle drawer"
            edge="start"
            onClick={onMenuClick}
            sx={{
              mr: 2,
              display: { xs: 'none', md: 'flex' },
              ...(open && { display: 'none' }), // Hide when open if we want specific behavior
            }}
          >
            <MenuIcon />
          </IconButton>


          <Typography
            variant="h6"
            noWrap
            component="div"
            sx={{
              flexGrow: 1,
              fontWeight: 700,
              letterSpacing: '-0.02em',
              background: 'var(--radiant-gradient)',
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
            }}
          >
            Homigoe Admin
          </Typography>

          {/* Live Status Indicator */}
          <Chip
            label="LIVE"
            size="small"
            sx={{
              mr: 2,
              backgroundColor: alpha(theme.palette.success.main, 0.1),
              color: theme.palette.success.main,
              fontWeight: 'bold',
              border: `1px solid ${alpha(theme.palette.success.main, 0.2)}`,
              animation: 'pulse 2s infinite',
              '@keyframes pulse': {
                '0%': { opacity: 1 },
                '50%': { opacity: 0.7 },
                '100%': { opacity: 1 },
              },
            }}
          />

          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            {/* Theme Toggle */}
            <Tooltip title="Toggle theme">
              <IconButton
                onClick={handleThemeToggle}
                sx={{
                  color: 'text.primary',
                  '&:hover': {
                    backgroundColor: alpha(theme.palette.primary.main, 0.12),
                    transform: 'rotate(160deg)',
                  },
                  transition: 'all 0.3s ease-in-out',
                }}
              >
                {mode === 'dark' ? <LightModeIcon /> : <DarkModeIcon />}
              </IconButton>
            </Tooltip>

            {/* Notifications */}
            <Tooltip title="Notifications">
              <IconButton
                onClick={handleNotificationMenuOpen}
                sx={{
                  color: 'text.primary',
                  '&:hover': {
                    backgroundColor: alpha(theme.palette.primary.main, 0.12),
                  },
                }}
              >
                <Badge badgeContent={notifications.length} color="error">
                  <NotificationsIcon />
                </Badge>
              </IconButton>
            </Tooltip>

            {/* User Profile */}
            <Tooltip title="Profile menu">
              <IconButton
                onClick={handleProfileMenuOpen}
                sx={{
                  p: 0.5,
                  '&:hover': {
                    transform: 'scale(1.05)',
                    backgroundColor: alpha(theme.palette.primary.main, 0.12),
                  },
                  transition: 'all 0.2s ease-in-out',
                }}
              >
                <Avatar
                  sx={{
                    width: 36,
                    height: 36,
                    bgcolor: 'transparent',
                    color: theme.palette.primary.main,
                    border: `2px solid ${theme.palette.primary.main}`,
                  }}
                >
                  {user?.email?.[0]?.toUpperCase() || 'A'}
                </Avatar>
              </IconButton>
            </Tooltip>
          </Box>
        </Toolbar>
      </AppBar>

      {/* Profile Menu */}
      <Menu
        anchorEl={anchorEl}
        open={Boolean(anchorEl)}
        onClose={handleProfileMenuClose}
        onClick={handleProfileMenuClose}
        PaperProps={{
          className: 'glass-panel',
          elevation: 0,
          sx: {
            overflow: 'visible',
            mt: 1.5,
            '& .MuiAvatar-root': {
              width: 32,
              height: 32,
              ml: -0.5,
              mr: 1,
            },
          },
        }}
        transformOrigin={{ horizontal: 'right', vertical: 'top' }}
        anchorOrigin={{ horizontal: 'right', vertical: 'bottom' }}
      >
        <Box sx={{ px: 2, py: 1 }}>
          <Typography variant="subtitle1" fontWeight="bold">
            {user?.email || 'Admin User'}
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Super Administrator
          </Typography>
        </Box>
        <Divider sx={{ borderColor: 'var(--homigoe-border)' }} />
        <MenuItem onClick={handleProfileMenuClose}>
          <ListItemIcon>
            <PersonIcon fontSize="small" />
          </ListItemIcon>
          <ListItemText>Profile</ListItemText>
        </MenuItem>
        <MenuItem onClick={handleProfileMenuClose}>
          <ListItemIcon>
            <SettingsIcon fontSize="small" />
          </ListItemIcon>
          <ListItemText>Settings</ListItemText>
        </MenuItem>
        <Divider sx={{ borderColor: 'var(--homigoe-border)' }} />
        <MenuItem onClick={handleLogout}>
          <ListItemIcon>
            <Logout fontSize="small" />
          </ListItemIcon>
          <ListItemText>Logout</ListItemText>
        </MenuItem>
      </Menu>

      {/* Notifications Menu */}
      <Menu
        anchorEl={notificationAnchorEl}
        open={Boolean(notificationAnchorEl)}
        onClose={handleNotificationMenuClose}
        PaperProps={{
          className: 'glass-panel',
          sx: {
            width: 320,
            maxHeight: 400,
            mt: 1.5,
          },
        }}
      >
        <Box sx={{ px: 2, py: 1, borderBottom: '1px solid var(--homigoe-border)' }}>
          <Typography variant="h6" fontWeight="bold">
            Notifications
          </Typography>
        </Box>
        {notifications.length === 0 ? (
          <Box sx={{ p: 2, textAlign: 'center' }}>
            <Typography variant="body2" color="text.secondary">
              No new notifications
            </Typography>
          </Box>
        ) : (
          // eslint-disable-next-line @typescript-eslint/no-explicit-any
          notifications.map((notification: any) => (
            <MenuItem key={notification.id} onClick={handleNotificationMenuClose}>
              <Box sx={{ width: '100%' }}>
                <Typography variant="body2" sx={{ mb: 0.5, fontWeight: 600 }}>
                  {notification.title}
                </Typography>
                <Typography variant="body2" color="text.secondary" sx={{ mb: 0.5 }}>
                  {notification.body}
                </Typography>
                <Typography variant="caption" color="text.secondary">
                  {notification.createdAt?.toLocaleString()}
                </Typography>
              </Box>
            </MenuItem>
          ))
        )}
        <Divider sx={{ borderColor: 'var(--homigoe-border)' }} />
        <MenuItem onClick={handleViewAllNotifications}>
          <Typography variant="body2" color="primary" sx={{ width: '100%', textAlign: 'center' }}>
            View all notifications
          </Typography>
        </MenuItem>
      </Menu>
    </>
  );
};

export default TopAppBar;