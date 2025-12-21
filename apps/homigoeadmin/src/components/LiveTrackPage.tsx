'use client';

import React, { useEffect, useState, useRef } from 'react';
import dynamic from 'next/dynamic';
import {
  Box,
  Card,
  Chip,
  IconButton,
  Stack,
  Typography,
  Avatar,
  CircularProgress,
  Button,
  useTheme
} from '@mui/material';
import {
  RefreshRounded,
  TimelineRounded,
  DirectionsRunRounded,
  NavigationRounded,
  LocalShippingRounded,
  AccessTimeRounded,
  SignalCellularAltRounded,
} from '@mui/icons-material';
import { alpha } from '@mui/material/styles';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';
import { AdminRepository, AdminLiveJob, ProviderLocation } from '@/services/admin_repository';
import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';

const LiveMapLoading: React.FC = () => {
  const theme = useTheme();
  return (
    <Box sx={{ height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: theme.palette.background.default, borderRadius: 3 }}>
      <CircularProgress />
    </Box>
  );
};

// Dynamic import for Leaflet map to avoid SSR issues
const LiveMap = dynamic(() => import('./LiveMap'), {
  ssr: false,
  loading: () => <LiveMapLoading />,
});

interface DashboardJob extends AdminLiveJob {
  location: ProviderLocation | null;
}

const metricTiles = [
  { label: 'Active orders', icon: <LocalShippingRounded />, accent: '#2563eb' },
  { label: 'On-time rate', icon: <SignalCellularAltRounded />, accent: '#16a34a' },
  { label: 'Active fleet', icon: <NavigationRounded />, accent: '#0ea5e9' },
];

const LiveTrackPage: React.FC = () => {
  const theme = useTheme();
  const [activeJobs, setActiveJobs] = useState<DashboardJob[]>([]);
  const [pendingJobs, setPendingJobs] = useState<DashboardJob[]>([]);
  const providerUnsubs = useRef<Record<string, () => void>>({});
  const ordersUnsub = useRef<(() => void) | null>(null);
  const pendingUnsub = useRef<(() => void) | null>(null);
  const containerRef = useRef<HTMLDivElement>(null);

  // Combine active and pending jobs for map display
  const allMapJobs = [...activeJobs, ...pendingJobs];

  useEffect(() => {
    // 1. Subscribe to active orders
    ordersUnsub.current = AdminRepository.subscribeToActiveOrders((newJobs) => {
      setActiveJobs(prevJobs => {
        // Merge with existing location data to avoid flickering
        return newJobs.map(job => {
          const existing = prevJobs.find(p => p.id === job.id);
          return { ...job, location: existing?.location || null };
        });
      });

      // 2. For each new job, subscribe to provider location if not already observed
      newJobs.forEach(job => {
        if (job.providerId && !providerUnsubs.current[job.providerId]) {
          providerUnsubs.current[job.providerId] = AdminRepository.subscribeToProviderLocation(job.providerId, (loc) => {
            setActiveJobs(current => current.map(j => j.providerId === job.providerId ? { ...j, location: loc } : j));
          });
        }
      });
    });

    // 3. Subscribe to pending orders (Demand)
    pendingUnsub.current = AdminRepository.subscribeToPendingOrders((newJobs) => {
      setPendingJobs(newJobs.map(job => ({
        ...job,
        location: job.initialLocation ? {
          latitude: job.initialLocation.latitude,
          longitude: job.initialLocation.longitude,
          heading: 0,
          speed: 0,
          timestamp: new Date()
        } : null
      })));
    });

    return () => {
      if (ordersUnsub.current) ordersUnsub.current();
      if (pendingUnsub.current) pendingUnsub.current();
      Object.values(providerUnsubs.current).forEach(unsub => unsub());
    };
  }, []);

  return (
    <div ref={containerRef} className="bento-section" style={{ width: '100%', height: '100%', display: 'flex', flexDirection: 'column' }}>
      <GlobalSpotlight gridRef={containerRef} />

      <Stack direction={{ xs: 'column', lg: 'row' }} spacing={3} sx={{ flex: 1 }}>

        {/* Left Panel: List */}
        <ParticleCard
          className="magic-bento-card magic-bento-card--border-glow"
          enableTilt={false}
          style={{ width: '100%', maxWidth: 400, borderRadius: 12, overflow: 'hidden', display: 'flex', flexDirection: 'column', background: theme.palette.background.paper }}
        >
          <Box sx={{ p: 2, borderBottom: `1px solid ${theme.palette.divider}`, bgcolor: theme.palette.mode === 'dark' ? alpha(theme.palette.primary.main, 0.05) : '#f8fafc' }}>
            <Typography variant="subtitle1" fontWeight={700}>Live Jobs</Typography>
          </Box>
          <Stack spacing={0} sx={{ overflowY: 'auto', flex: 1, maxHeight: '70vh' }}>
            {allMapJobs.length === 0 ? (
              <Box p={4} textAlign="center">
                <Typography color="text.secondary">No jobs right now.</Typography>
              </Box>
            ) : (
              allMapJobs.map((job) => (
                <Box
                  key={job.id}
                  sx={{
                    p: 2,
                    borderBottom: `1px solid ${theme.palette.divider}`,
                    '&:hover': { bgcolor: theme.palette.action.hover },
                    cursor: 'pointer'
                  }}
                >
                  <Stack direction="row" spacing={2}>
                    <Avatar sx={{
                      bgcolor: job.status === 'searching' || job.status === 'pending' ? alpha(theme.palette.error.main, 0.1) : (job.location ? alpha(theme.palette.success.main, 0.1) : alpha(theme.palette.action.disabled, 0.1)),
                      color: job.status === 'searching' || job.status === 'pending' ? theme.palette.error.main : (job.location ? theme.palette.success.main : theme.palette.text.secondary)
                    }}>
                      {job.providerId?.charAt(0) || 'U'}
                    </Avatar>
                    <Box flex={1}>
                      <Typography variant="subtitle2" fontWeight={600}>
                        {job.serviceName}
                      </Typography>
                      <Typography variant="caption" color="text.secondary" display="block">
                        ID: {job.id.slice(0, 8)}... • {job.status}
                      </Typography>

                      {/* Vast Info */}
                      <Box sx={{ mt: 1, p: 1, bgcolor: theme.palette.action.selected, borderRadius: 1 }}>
                        <Typography variant="caption" display="block" color="text.primary" fontWeight={500}>
                          Customer: {job.customerName || 'N/A'}
                        </Typography>
                        {job.customerAddress && (
                          <Typography variant="caption" display="block" color="text.secondary" sx={{
                            whiteSpace: 'nowrap',
                            overflow: 'hidden',
                            textOverflow: 'ellipsis',
                            maxWidth: 250
                          }}>
                            📍 {typeof job.customerAddress === 'string' ? job.customerAddress : 'Address map data'}
                          </Typography>
                        )}
                        {job.startTime && (
                          <Typography variant="caption" display="block" color="text.secondary">
                            ⏰ {new Date(job.startTime).toLocaleString()}
                          </Typography>
                        )}
                      </Box>

                      {job.location ? (
                        <Typography variant="caption" color="success.main" sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mt: 0.5 }}>
                          <NavigationRounded style={{ fontSize: 12 }} /> Live Tracking Active
                        </Typography>
                      ) : (
                        <Typography variant="caption" color="warning.main" sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mt: 0.5 }}>
                          <AccessTimeRounded style={{ fontSize: 12 }} /> Waiting for location...
                        </Typography>
                      )}
                    </Box>
                  </Stack>
                </Box>
              ))
            )}
          </Stack>
        </ParticleCard>

        {/* Right Panel: Map */}
        <ParticleCard
          className="magic-bento-card magic-bento-card--border-glow"
          enableTilt={false}
          style={{ flex: 1, borderRadius: 12, overflow: 'hidden', minHeight: 400, background: theme.palette.background.paper }}
        >
          <LiveMap
            markers={allMapJobs.map(job => ({
              id: job.id,
              location: job.location,
              title: job.serviceName,
              subtitle: job.status,
              type: (job.status === 'pending' || job.status === 'searching') ? 'demand' : 'supply'
            }))}
          />
        </ParticleCard>
      </Stack>
    </div>
  );
};

export default LiveTrackPage;
