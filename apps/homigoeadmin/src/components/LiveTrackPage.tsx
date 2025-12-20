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
  Button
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

// Dynamic import for Leaflet map to avoid SSR issues
const LiveMap = dynamic(() => import('./LiveMap'), {
  ssr: false,
  loading: () => (
    <Box sx={{ height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: '#f1f5f9', borderRadius: 3 }}>
      <CircularProgress />
    </Box>
  )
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
  const [activeJobs, setActiveJobs] = useState<DashboardJob[]>([]);
  const [pendingJobs, setPendingJobs] = useState<DashboardJob[]>([]);
  const providerUnsubs = useRef<Record<string, () => void>>({});
  const ordersUnsub = useRef<(() => void) | null>(null);
  const pendingUnsub = useRef<(() => void) | null>(null);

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
          ...job.initialLocation,
          heading: 0,
          speed: 0,
          timestamp: new Date()
        } as ProviderLocation : null
      })));
    });

    return () => {
      if (ordersUnsub.current) ordersUnsub.current();
      if (pendingUnsub.current) pendingUnsub.current();
      // eslint-disable-next-line react-hooks/exhaustive-deps
      Object.values(providerUnsubs.current).forEach(unsub => unsub());
    };
  }, []);

  const activeCount = activeJobs.length;
  const pendingCount = pendingJobs.length;
  const onlineFleet = activeJobs.filter(j => j.location).length;

  // Combine for map display
  const allMapJobs = [...activeJobs, ...pendingJobs];

  return (
    <Stack spacing={3} sx={{ flex: 1, height: '85vh' }}>
      {/* Header Card */}
      <Card
        sx={{
          p: { xs: 2, md: 3 },
          borderRadius: 4,
          border: '1px solid rgba(15,23,42,0.08)',
          boxShadow: '0 4px 6px -1px rgba(0,0,0,0.05)',
          background: 'white',
        }}
      >
        <Stack direction={{ xs: 'column', md: 'row' }} justifyContent="space-between" spacing={3} alignItems="center">
          <Box>
            <Typography variant="h4" fontWeight={800} letterSpacing="-0.04em">
              Live Dispatch
            </Typography>
            <Typography variant="body1" color="text.secondary">
              Real-time map view of all active service providers.
            </Typography>
          </Box>
          <Stack direction="row" spacing={2}>
            <Chip
              icon={<LocalShippingRounded />}
              label={`${activeCount} Active`}
              color="primary"
              variant="outlined"
              sx={{ fontWeight: 700 }}
            />
            <Chip
              icon={<AccessTimeRounded />}
              label={`${pendingCount} Pending`}
              color="error" // Red for demand
              variant="outlined"
              sx={{ fontWeight: 700 }}
            />
            <Chip
              icon={<DirectionsRunRounded />}
              label={`${onlineFleet} Online`}
              color="success"
              variant="outlined"
              sx={{ fontWeight: 700 }}
            />
          </Stack>
        </Stack>
      </Card>

      <Stack direction={{ xs: 'column', lg: 'row' }} spacing={3} sx={{ flex: 1 }}>

        {/* Left Panel: List */}
        <Card sx={{ width: { xs: '100%', lg: 400 }, display: 'flex', flexDirection: 'column', borderRadius: 3, overflow: 'hidden' }}>
          <Box sx={{ p: 2, borderBottom: '1px solid #e2e8f0', bgcolor: '#f8fafc' }}>
            <Typography variant="subtitle1" fontWeight={700}>Live Jobs</Typography>
          </Box>
          <Stack spacing={0} sx={{ overflowY: 'auto', flex: 1 }}>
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
                    borderBottom: '1px solid #f1f5f9',
                    '&:hover': { bgcolor: '#f8fafc' },
                    cursor: 'pointer'
                  }}
                >
                  <Stack direction="row" spacing={2}>
                    <Avatar sx={{
                      bgcolor: job.status === 'searching' || job.status === 'pending' ? '#fee2e2' : (job.location ? '#dcfce7' : '#f1f5f9'),
                      color: job.status === 'searching' || job.status === 'pending' ? '#dc2626' : (job.location ? '#16a34a' : '#64748b')
                    }}>
                      {job.providerId?.charAt(0) || 'U'}
                    </Avatar>
                    <Box flex={1}>
                      <Typography variant="subtitle2" fontWeight={600}>
                        {job.serviceName}
                      </Typography>
                      <Typography variant="caption" color="text.secondary" display="block">
                        {job.id} • {job.status}
                      </Typography>
                      {job.location ? (
                        <Typography variant="caption" color="success.main" sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mt: 0.5 }}>
                          <NavigationRounded style={{ fontSize: 12 }} /> Live
                        </Typography>
                      ) : (
                        <Typography variant="caption" color="warning.main" sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mt: 0.5 }}>
                          <AccessTimeRounded style={{ fontSize: 12 }} /> Waiting...
                        </Typography>
                      )}
                    </Box>
                  </Stack>
                </Box>
              ))
            )}
          </Stack>
        </Card>

        {/* Right Panel: Map */}
        <Card sx={{ flex: 1, borderRadius: 3, overflow: 'hidden', minHeight: 400 }}>
          <LiveMap
            markers={allMapJobs.map(job => ({
              id: job.id,
              location: job.location,
              title: job.serviceName,
              subtitle: job.status,
              type: (job.status === 'pending' || job.status === 'searching') ? 'demand' : 'supply'
            }))}
          />
        </Card>
      </Stack>
    </Stack>
  );
};

export default LiveTrackPage;
