'use client';

import React, { useCallback, useMemo, useState } from 'react';
import {
  Avatar,
  Box,
  Button,
  Divider,
  Drawer,
  IconButton,
  Stack,
  Tooltip,
  Typography,
  useMediaQuery,
  useTheme,
} from '@mui/material';
import { useRouter, usePathname } from 'next/navigation';
import {
  ArrowLeftCircle,
  ArrowRightCircle,
  Bell,
  Briefcase,
  Calendar,
  Home,
  Menu,
  Search,
  Settings,
  Users,
} from 'react-feather';

interface DashboardLayoutProps {
  children: React.ReactNode;
}

const NAV_ITEMS = [
  { label: 'Dashboard', href: '/', icon: Home },
  { label: 'Bookings', href: '/bookings', icon: Calendar },
  { label: 'Users', href: '/users', icon: Users },
  { label: 'Providers', href: '/providers', icon: Briefcase },
];

const SECONDARY_ITEMS = [
  { label: 'Services', href: '/services', icon: Settings },
];

const SIDEBAR_WIDTH = 248;
const SIDEBAR_WIDTH_COLLAPSED = 88;

const DashboardLayout: React.FC<DashboardLayoutProps> = ({ children }) => {
  const router = useRouter();
  const pathname = usePathname();
  const theme = useTheme();
  const isDesktop = useMediaQuery(theme.breakpoints.up('md'));

  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);

  const handleToggleCollapse = () => {
    setCollapsed((prev) => !prev);
  };

  const handleMobileToggle = () => {
    setMobileOpen((prev) => !prev);
  };

  const handleNavigate = useCallback((href: string) => {
    router.push(href);
    setMobileOpen(false);
  }, [router]);

  const sidebarContent = useMemo(() => (
    <Box
      sx={{
        display: 'flex',
        flexDirection: 'column',
        height: '100%',
        px: collapsed ? 2 : 3,
        py: 3,
        gap: 3,
        background: 'rgba(255, 255, 255, 0.78)',
        borderRight: '1px solid var(--homigo-border)',
        backdropFilter: 'blur(24px)',
        WebkitBackdropFilter: 'blur(24px)',
        transition: 'padding 0.3s ease',
      }}
    >
      <Stack direction="row" alignItems="center" justifyContent={collapsed ? 'center' : 'space-between'}>
        {!collapsed && (
          <Typography variant="h6" fontWeight={700} letterSpacing="-0.02em">
            Homigo Admin
          </Typography>
        )}
        <IconButton
          size="small"
          onClick={handleToggleCollapse}
          sx={{
            color: 'var(--homigo-text-secondary)',
            borderRadius: 2,
            '&:hover': {
              backgroundColor: 'rgba(10,132,255,0.08)',
            },
          }}
        >
          {collapsed ? <ArrowRightCircle size={18} /> : <ArrowLeftCircle size={18} />}
        </IconButton>
      </Stack>

      <Stack component="nav" spacing={1.2} sx={{ flexGrow: 1 }}>
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const isActive = pathname === item.href;
          const button = (
            <Button
              key={item.href}
              onClick={() => handleNavigate(item.href)}
              variant="text"
              disableRipple
              disableElevation
              sx={{
                justifyContent: collapsed ? 'center' : 'flex-start',
                gap: collapsed ? 0 : 1.5,
                px: collapsed ? 0 : 2.2,
                py: 1.3,
                minHeight: 44,
                borderRadius: 14,
                fontSize: 14,
                fontWeight: isActive ? 600 : 500,
                textTransform: 'none',
                color: isActive ? 'var(--homigo-text-primary)' : 'var(--homigo-text-secondary)',
                backgroundColor: isActive ? 'rgba(10,132,255,0.16)' : 'transparent',
                '&:hover': {
                  backgroundColor: 'rgba(10,132,255,0.18)',
                  color: 'var(--homigo-text-primary)',
                },
              }}
            >
              <Icon size={18} />
              {!collapsed && <span>{item.label}</span>}
            </Button>
          );

          if (collapsed) {
            return (
              <Tooltip key={item.href} title={item.label} placement="right">
                <Box>{button}</Box>
              </Tooltip>
            );
          }

          return button;
        })}
      </Stack>

      {SECONDARY_ITEMS.length > 0 && (
        <>
          <Divider sx={{ borderColor: 'rgba(210,210,215,0.6)' }} />
          <Stack spacing={1}>
            {SECONDARY_ITEMS.map((item) => {
              const Icon = item.icon;
              const isActive = pathname === item.href;
              const button = (
                <Button
                  key={item.href}
                  onClick={() => handleNavigate(item.href)}
                  variant="text"
                  disableRipple
                  disableElevation
                  sx={{
                    justifyContent: collapsed ? 'center' : 'flex-start',
                    gap: collapsed ? 0 : 1.5,
                    px: collapsed ? 0 : 2.2,
                    py: 1.15,
                    borderRadius: 14,
                    fontSize: 13,
                    fontWeight: isActive ? 600 : 500,
                    textTransform: 'none',
                    color: isActive ? 'var(--homigo-text-primary)' : 'var(--homigo-text-secondary)',
                    backgroundColor: isActive ? 'rgba(10,132,255,0.12)' : 'transparent',
                    '&:hover': {
                      backgroundColor: 'rgba(10,132,255,0.16)',
                    },
                  }}
                >
                  <Icon size={18} />
                  {!collapsed && <span>{item.label}</span>}
                </Button>
              );

              if (collapsed) {
                return (
                  <Tooltip key={item.href} title={item.label} placement="right">
                    <Box>{button}</Box>
                  </Tooltip>
                );
              }

              return button;
            })}
          </Stack>
        </>
      )}

      <Box
        sx={{
          mt: 'auto',
          p: collapsed ? 0 : 2,
          borderRadius: 18,
          backgroundColor: collapsed ? 'transparent' : 'rgba(10,132,255,0.12)',
          border: collapsed ? 'none' : '1px solid rgba(10,132,255,0.18)',
          textAlign: collapsed ? 'center' : 'left',
          transition: 'all 0.3s ease',
        }}
      >
        {collapsed ? (
          <Settings size={18} />
        ) : (
          <>
            <Typography variant="caption" color="var(--homigo-text-secondary)">
              System status
            </Typography>
            <Stack direction="row" alignItems="center" spacing={1} mt={1}>
              <Box
                sx={{
                  width: 8,
                  height: 8,
                  borderRadius: '50%',
                  backgroundColor: '#34c759',
                  animation: 'pulse 2s infinite',
                  '@keyframes pulse': {
                    '0%': { opacity: 1 },
                    '50%': { opacity: 0.5 },
                    '100%': { opacity: 1 },
                  },
                }}
              />
              <Typography variant="body2" fontWeight={500} color="var(--homigo-text-primary)">
                All systems nominal
              </Typography>
            </Stack>
          </>
        )}
      </Box>
    </Box>
  ), [collapsed, pathname, handleNavigate]);

  return (
    <Box
      sx={{
        display: 'flex',
        minHeight: '100vh',
        background: 'var(--homigo-bg)',
        color: 'var(--homigo-text-primary)',
      }}
    >
      {/* Desktop sidebar */}
      <Box
        component="aside"
        sx={{
          width: collapsed ? SIDEBAR_WIDTH_COLLAPSED : SIDEBAR_WIDTH,
          transition: 'width 0.3s ease',
          position: 'sticky',
          top: 0,
          height: '100vh',
          display: { xs: 'none', md: 'block' },
          zIndex: 3,
        }}
      >
        {sidebarContent}
      </Box>

      {/* Mobile drawer */}
      <Drawer
        anchor="left"
        open={mobileOpen}
        onClose={handleMobileToggle}
        ModalProps={{ keepMounted: true }}
        sx={{
          display: { xs: 'block', md: 'none' },
          '& .MuiDrawer-paper': {
            width: SIDEBAR_WIDTH,
            background: 'rgba(255,255,255,0.86)',
            borderRight: '1px solid var(--homigo-border)',
            backdropFilter: 'blur(22px)',
            WebkitBackdropFilter: 'blur(22px)',
          },
        }}
      >
        {sidebarContent}
      </Drawer>

      {/* Main content area */}
      <Box
        component="main"
        sx={{
          flexGrow: 1,
          display: 'flex',
          flexDirection: 'column',
          minHeight: '100vh',
          position: 'relative',
        }}
      >
        <Box
          component="header"
          sx={{
            height: 72,
            px: { xs: 2, md: 4 },
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            gap: 2,
            background: 'var(--homigo-surface)',
            borderBottom: '1px solid var(--homigo-border)',
            backdropFilter: 'blur(18px)',
            WebkitBackdropFilter: 'blur(18px)',
            position: 'sticky',
            top: 0,
            zIndex: 2,
          }}
        >
          <Stack direction="row" alignItems="center" spacing={2}>
            {!isDesktop && (
              <IconButton
                onClick={handleMobileToggle}
                size="small"
                sx={{
                  color: 'var(--homigo-text-primary)',
                  borderRadius: 2,
                  '&:hover': { backgroundColor: 'rgba(10,132,255,0.12)' },
                }}
              >
                <Menu size={18} />
              </IconButton>
            )}
            <Typography variant="h6" fontWeight={600} letterSpacing="-0.03em">
              Command Centre
            </Typography>
          </Stack>

          <Stack direction="row" alignItems="center" spacing={1.5}>
            <Tooltip title="Search">
              <IconButton
                size="small"
                sx={{
                  color: 'var(--homigo-text-secondary)',
                  borderRadius: 2,
                  '&:hover': { backgroundColor: 'rgba(10,132,255,0.12)' },
                }}
              >
                <Search size={18} />
              </IconButton>
            </Tooltip>
            <Tooltip title="Notifications">
              <IconButton
                size="small"
                sx={{
                  color: 'var(--homigo-text-secondary)',
                  borderRadius: 2,
                  '&:hover': { backgroundColor: 'rgba(10,132,255,0.12)' },
                }}
              >
                <Bell size={18} />
              </IconButton>
            </Tooltip>
            <Button
              variant="contained"
              disableElevation
              sx={{
                textTransform: 'none',
                fontWeight: 600,
                fontSize: 14,
                borderRadius: 999,
                px: 2.5,
                py: 0.8,
                backgroundColor: 'var(--homigo-accent)',
                '&:hover': { backgroundColor: '#0a6ed1' },
                boxShadow: 'none',
              }}
            >
              New booking
            </Button>
            <Avatar
              sx={{
                width: 36,
                height: 36,
                fontSize: 14,
                bgcolor: 'rgba(10,132,255,0.16)',
                color: 'var(--homigo-accent)',
                border: '1px solid rgba(10,132,255,0.3)',
              }}
            >
              HA
            </Avatar>
          </Stack>
        </Box>

        <Box
          sx={{
            flexGrow: 1,
            display: 'flex',
            flexDirection: 'column',
            pt: { xs: 2, md: 3 },
            pb: { xs: 3, md: 4 },
            px: { xs: 2, md: 4 },
          }}
        >
          <Box
            sx={{
              flexGrow: 1,
              display: 'flex',
              flexDirection: 'column',
            }}
          >
            {children}
          </Box>
        </Box>
      </Box>
    </Box>
  );
};

export default DashboardLayout;