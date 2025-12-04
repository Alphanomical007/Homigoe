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
} from '@mui/material';
import {
  Dashboard as DashboardIcon,
  BookOnline as BookingsIcon,
  People as UsersIcon,
  Business as ProvidersIcon,
  Map as MapIcon,
  Build as ServicesIcon,
  NotificationsActive as NotificationsIcon,
} from '@mui/icons-material';
import { useRouter, usePathname } from 'next/navigation';

const drawerWidth = 280;

interface SidebarProps {
  open: boolean;
  onClose: () => void;
}

const navigationItems = [
  { text: 'Dashboard', icon: DashboardIcon, path: '/' },
  { text: 'Map View', icon: MapIcon, path: '/map' },
  { text: 'Bookings', icon: BookingsIcon, path: '/bookings' },
  { text: 'Users', icon: UsersIcon, path: '/users' },
  { text: 'Providers', icon: ProvidersIcon, path: '/providers' },
  { text: 'Services', icon: ServicesIcon, path: '/services' },
  { text: 'Notifications', icon: NotificationsIcon, path: '/admin/notifications' },
];

const Sidebar: React.FC<SidebarProps> = ({ open, onClose }) => {
  const router = useRouter();
  const pathname = usePathname();

  const handleNavigation = (path: string) => {
    router.push(path);
    onClose();
  };

  const drawerContent = (
    <Box sx={{ height: '100%', backgroundColor: '#f8fafc' }}>
      <Toolbar />
      <Divider />
      <List sx={{ px: 2, pt: 2 }}>
        {navigationItems.map((item) => {
          const Icon = item.icon;
          const isActive = pathname === item.path;
          
          return (
            <ListItem key={item.text} disablePadding sx={{ mb: 1 }}>
              <ListItemButton
                onClick={() => handleNavigation(item.path)}
                sx={{
                  borderRadius: 2,
                  backgroundColor: isActive ? 'primary.main' : 'transparent',
                  color: isActive ? 'white' : 'text.primary',
                  '&:hover': {
                    backgroundColor: isActive ? 'primary.dark' : 'action.hover',
                  },
                  transition: 'all 0.2s ease-in-out',
                }}
              >
                <ListItemIcon
                  sx={{
                    color: isActive ? 'white' : 'primary.main',
                    minWidth: 40,
                  }}
                >
                  <Icon />
                </ListItemIcon>
                <ListItemText 
                  primary={item.text}
                  primaryTypographyProps={{
                    fontWeight: isActive ? 'bold' : 'medium',
                  }}
                />
              </ListItemButton>
            </ListItem>
          );
        })}
      </List>
    </Box>
  );

  return (
    <Drawer
      variant="temporary"
      open={open}
      onClose={onClose}
      ModalProps={{
        keepMounted: true, // Better open performance on mobile.
      }}
      sx={{
        display: { xs: 'block', md: 'none' },
        '& .MuiDrawer-paper': {
          boxSizing: 'border-box',
          width: drawerWidth,
        },
      }}
    >
      {drawerContent}
    </Drawer>
  );
};

export default Sidebar;