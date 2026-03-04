'use client';

import React, { useEffect, useState, useRef } from 'react';
import dynamic from 'next/dynamic';
import {
  Box,
  Stack,
  Typography,
  Avatar,
  Chip,
  CircularProgress,
  useTheme
} from '@mui/material';
import {
  NavigationRounded,
  AccessTimeRounded,
} from '@mui/icons-material';
import { alpha } from '@mui/material/styles';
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

type JobFilter = 'all' | 'pending' | 'active' | 'tracking';

const LiveTrackPage: React.FC = () => {
  const theme = useTheme();
  const [activeJobs, setActiveJobs] = useState<DashboardJob[]>([]);
  const [pendingJobs, setPendingJobs] = useState<DashboardJob[]>([]);
  const [jobFilter, setJobFilter] = useState<JobFilter>('all');
  const providerUnsubs = useRef<Record<string, () => void>>({});
  const ordersUnsub = useRef<(() => void) | null>(null);
  const pendingUnsub = useRef<(() => void) | null>(null);
  const containerRef = useRef<HTMLDivElement>(null);

  // Combine active and pending jobs for map display
  const allMapJobs = [...activeJobs, ...pendingJobs];
  const visibleJobs = allMapJobs.filter((job) => {
    if (jobFilter === 'pending') {
      return job.status === 'pending' || job.status === 'searching';
    }
    if (jobFilter === 'active') {
      return job.status !== 'pending' && job.status !== 'searching';
    }
    if (jobFilter === 'tracking') {
      return Boolean(job.location);
    }
    return true;
  });

  useEffect(() => {
    const providerSubscriptions = providerUnsubs.current;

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
        if (job.providerId && !providerSubscriptions[job.providerId]) {
          providerSubscriptions[job.providerId] = AdminRepository.subscribeToProviderLocation(job.providerId, (loc) => {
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
      const unsubscribers = Object.values(providerSubscriptions);
      if (ordersUnsub.current) ordersUnsub.current();
      if (pendingUnsub.current) pendingUnsub.current();
      unsubscribers.forEach(unsub => unsub());
    };
  }, []);

  return (
    <div
      ref={containerRef}
      className="bento-section"
      style={{ width: '100%', height: '100%', display: 'flex', flexDirection: 'column', maxWidth: 1400, margin: '0 auto' }}
    >
      <GlobalSpotlight gridRef={containerRef} />

      <Stack direction={{ xs: 'column', lg: 'row' }} spacing={3} sx={{ flex: 1 }}>

        {/* Left Panel: List */}
        <ParticleCard
          className="magic-bento-card magic-bento-card--border-glow"
          enableTilt={false}
          style={{ width: '100%', maxWidth: 420, borderRadius: 12, overflow: 'hidden', display: 'flex', flexDirection: 'column', background: theme.palette.background.paper }}
        >
          <Box
            sx={{
              p: 2,
              borderBottom: `1px solid ${theme.palette.divider}`,
              bgcolor: alpha(theme.palette.primary.main, theme.palette.mode === 'dark' ? 0.08 : 0.04),
            }}
          >
            <Typography variant="subtitle1" fontWeight={700}>Live Jobs</Typography>
            <Stack direction="row" spacing={1} sx={{ mt: 1, flexWrap: 'wrap' }} useFlexGap>
              <Chip
                size="small"
                label={`All ${allMapJobs.length}`}
                color={jobFilter === 'all' ? 'primary' : 'default'}
                variant={jobFilter === 'all' ? 'filled' : 'outlined'}
                onClick={() => setJobFilter('all')}
              />
              <Chip
                size="small"
                label={`Pending ${allMapJobs.filter((j) => j.status === 'pending' || j.status === 'searching').length}`}
                color={jobFilter === 'pending' ? 'warning' : 'default'}
                variant={jobFilter === 'pending' ? 'filled' : 'outlined'}
                onClick={() => setJobFilter('pending')}
              />
              <Chip
                size="small"
                label={`Active ${allMapJobs.filter((j) => j.status !== 'pending' && j.status !== 'searching').length}`}
                color={jobFilter === 'active' ? 'success' : 'default'}
                variant={jobFilter === 'active' ? 'filled' : 'outlined'}
                onClick={() => setJobFilter('active')}
              />
              <Chip
                size="small"
                label={`Tracking ${allMapJobs.filter((j) => Boolean(j.location)).length}`}
                color={jobFilter === 'tracking' ? 'info' : 'default'}
                variant={jobFilter === 'tracking' ? 'filled' : 'outlined'}
                onClick={() => setJobFilter('tracking')}
              />
            </Stack>
          </Box>
          <Stack spacing={0} sx={{ overflowY: 'auto', flex: 1, maxHeight: { xs: 420, lg: '70vh' } }}>
            {visibleJobs.length === 0 ? (
              <Box p={4} textAlign="center">
                <Typography color="text.secondary">No jobs match this filter.</Typography>
              </Box>
            ) : (
              visibleJobs.map((job) => (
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
                            maxWidth: '100%'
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
            markers={visibleJobs.map(job => ({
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
