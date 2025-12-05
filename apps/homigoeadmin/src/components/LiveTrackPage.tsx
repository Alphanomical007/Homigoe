'use client';

import React from 'react';
import {
  Box,
  Card,
  Chip,
  Divider,
  IconButton,
  LinearProgress,
  Stack,
  Tooltip,
  Typography,
  Avatar,
  Button,
} from '@mui/material';
import {
  RefreshRounded,
  TimelineRounded,
  DirectionsRunRounded,
  NavigationRounded,
  WarningAmberRounded,
  LocalShippingRounded,
  AccessTimeRounded,
  SignalCellularAltRounded,
} from '@mui/icons-material';
import { alpha } from '@mui/material/styles';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

interface LiveJob {
  id: string;
  provider: string;
  service: string;
  stage: 'En route' | 'On site' | 'Wrapping up';
  etaMinutes: number;
  distanceKm: number;
  progress: number;
  customer: string;
  address: string;
  lastPingMinutesAgo: number;
  startTime: string;
}

const liveJobs: LiveJob[] = [
  {
    id: 'job-23841',
    provider: 'CleanPro Solutions',
    service: 'Premium Home Cleaning',
    stage: 'On site',
    etaMinutes: 12,
    distanceKm: 1.2,
    progress: 68,
    customer: 'Priya Sharma',
    address: '221B Baker Street, MG Road',
    lastPingMinutesAgo: 2,
    startTime: '09:40 AM',
  },
  {
    id: 'job-23856',
    provider: 'FixIt Fast',
    service: 'AC Service & Repair',
    stage: 'En route',
    etaMinutes: 8,
    distanceKm: 0.9,
    progress: 42,
    customer: 'Arjun Reddy',
    address: '12 Residency Road, Koramangala',
    lastPingMinutesAgo: 1,
    startTime: '10:05 AM',
  },
  {
    id: 'job-23867',
    provider: 'ElectroSafe Experts',
    service: 'Electrical Safety Audit',
    stage: 'Wrapping up',
    etaMinutes: 5,
    distanceKm: 0.4,
    progress: 86,
    customer: 'Meera Nair',
    address: '34 Church Street, Indiranagar',
    lastPingMinutesAgo: 4,
    startTime: '09:10 AM',
  },
];

const alertFeed = [
  {
    id: 'alert-1',
    title: 'Route deviation detected',
    detail: 'FixIt Fast reported construction traffic. ETA auto-adjusted (+4 min).',
    severity: 'warning' as const,
    timestamp: '2m ago',
  },
  {
    id: 'alert-2',
    title: 'Low battery ping',
    detail: 'CleanPro Solutions dispatch device at 22%. Consider recharge at next stop.',
    severity: 'info' as const,
    timestamp: '6m ago',
  },
];

const statusStyles: Record<LiveJob['stage'], { color: string; icon: React.ReactElement }> = {
  'En route': {
    color: '#2563eb',
    icon: <NavigationRounded sx={{ fontSize: 18 }} />,
  },
  'On site': {
    color: '#16a34a',
    icon: <DirectionsRunRounded sx={{ fontSize: 18 }} />,
  },
  'Wrapping up': {
    color: '#f97316',
    icon: <TimelineRounded sx={{ fontSize: 18 }} />,
  },
};

const metricTiles: Array<{ label: string; value: string; icon: React.ReactElement; accent: string }> = [
  {
    label: 'Active routes',
    value: liveJobs.length.toString(),
    icon: <LocalShippingRounded />,
    accent: '#2563eb',
  },
  {
    label: 'On-time rate',
    value: '94%',
    icon: <SignalCellularAltRounded />,
    accent: '#16a34a',
  },
  {
    label: 'Average ETA',
    value: `${Math.round(liveJobs.reduce((acc, job) => acc + job.etaMinutes, 0) / liveJobs.length)} min`,
    icon: <AccessTimeRounded />,
    accent: '#0ea5e9',
  },
  {
    label: 'Active alerts',
    value: alertFeed.length.toString(),
    icon: <WarningAmberRounded />,
    accent: '#f97316',
  },
];

const LiveTrackPage: React.FC = () => {
  return (
    <Stack spacing={3} sx={{ flex: 1 }}>
      <Card
        sx={{
          p: { xs: 2, md: 3 },
          borderRadius: 4,
          border: '1px solid rgba(15,23,42,0.08)',
          boxShadow: '0 24px 45px -20px rgba(15,23,42,0.18)',
          background: 'linear-gradient(135deg, #eff6ff 0%, #ffffff 50%, #f8fafc 100%)',
        }}
      >
        <Stack direction={{ xs: 'column', md: 'row' }} justifyContent="space-between" spacing={3} alignItems="center">
          <Box>
            <Typography variant="h4" fontWeight={800} letterSpacing="-0.04em">
              Live Dispatch Tracking
            </Typography>
            <Typography variant="body1" color="rgba(15,23,42,0.68)">
              Monitor today’s active jobs, ETAs, and health signals across the network.
            </Typography>
          </Box>
          <Stack direction="row" spacing={1.5} flexWrap="wrap" justifyContent="flex-end">
            {metricTiles.map((tile) => (
              <Stack
                key={tile.label}
                direction="row"
                alignItems="center"
                spacing={1}
                sx={{
                  px: 2,
                  py: 1,
                  borderRadius: 999,
                  backgroundColor: alpha(tile.accent, 0.12),
                  color: tile.accent,
                  fontWeight: 600,
                }}
              >
                {tile.icon}
                <Typography fontWeight={700}>{tile.value}</Typography>
                <Typography variant="body2" sx={{ color: 'rgba(15,23,42,0.66)' }}>
                  {tile.label}
                </Typography>
              </Stack>
            ))}
          </Stack>
          <Box sx={{ width: '100%' }}>
            <ShadcnCallout
              title="Data freshness"
              description="Live dispatch feed: refresh pulls the latest pings, and tiles update instantly."
              badge="Live"
              tone="info"
            />
          </Box>
        </Stack>
      </Card>

      <Box
        sx={{
          display: 'grid',
          gap: 3,
          gridTemplateColumns: { xs: '1fr', lg: 'minmax(0, 1.8fr) minmax(0, 1fr)' },
          alignItems: 'stretch',
        }}
      >
        <Card sx={{ p: 3, height: '100%', borderRadius: 3 }}>
          <Stack direction="row" justifyContent="space-between" alignItems="center" spacing={2} mb={3}>
            <Box>
              <Typography variant="h6" fontWeight={700}>
                Fleet progress
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Real-time position and ETA updates for all active bookings
              </Typography>
            </Box>
            <InfoTooltip label="Refresh pulls latest route + ETA snapshots from the live feed." placement="left">
              <IconButton color="primary">
                <RefreshRounded />
              </IconButton>
            </InfoTooltip>
          </Stack>

          <Stack spacing={2.5}>
            {liveJobs.map((job) => {
              const status = statusStyles[job.stage];
              return (
                <Card
                  key={job.id}
                  variant="outlined"
                  sx={{
                    borderRadius: 3,
                    borderColor: 'rgba(15,23,42,0.08)',
                    boxShadow: '0 18px 32px -28px rgba(15,23,42,0.45)',
                  }}
                >
                  <Box sx={{ display: 'flex', flexDirection: { xs: 'column', md: 'row' }, p: 3, gap: 3 }}>
                    <Stack spacing={1.2} flex={1}>
                      <Stack direction="row" spacing={1.5} alignItems="center">
                        <Avatar sx={{ bgcolor: alpha(status.color, 0.18), color: status.color }}>
                          {job.provider.charAt(0)}
                        </Avatar>
                        <Box>
                          <Typography variant="subtitle1" fontWeight={700}>
                            {job.provider}
                          </Typography>
                          <Typography variant="body2" color="text.secondary">
                            {job.service}
                          </Typography>
                        </Box>
                        <Chip
                          icon={status.icon}
                          label={job.stage}
                          size="small"
                          sx={{
                            ml: { xs: 0, md: 'auto' },
                            borderRadius: 999,
                            fontWeight: 600,
                            color: status.color,
                            backgroundColor: alpha(status.color, 0.16),
                          }}
                        />
                      </Stack>

                      <Stack spacing={1}>
                        <LinearProgress
                          variant="determinate"
                          value={job.progress}
                          sx={{
                            height: 8,
                            borderRadius: 999,
                            backgroundColor: 'rgba(148,163,184,0.2)',
                            '& .MuiLinearProgress-bar': {
                              borderRadius: 999,
                              background: `linear-gradient(90deg, ${status.color} 0%, ${alpha(status.color, 0.75)} 100%)`,
                            },
                          }}
                        />
                        <Stack direction={{ xs: 'column', sm: 'row' }} spacing={1.5} justifyContent="space-between">
                          <Typography variant="body2" color="text.secondary">
                            ETA <strong>{job.etaMinutes} min</strong> • {job.distanceKm.toFixed(1)} km to destination
                          </Typography>
                          <Typography variant="body2" color="text.secondary">
                            Last ping {job.lastPingMinutesAgo} min ago
                          </Typography>
                        </Stack>
                      </Stack>
                    </Stack>

                    <Divider flexItem orientation="vertical" sx={{ display: { xs: 'none', md: 'block' } }} />

                    <Stack spacing={1.5} flexBasis={{ xs: '100%', md: 240 }}>
                      <Typography variant="subtitle2" color="text.secondary">
                        Customer
                      </Typography>
                      <Typography fontWeight={600}>{job.customer}</Typography>
                      <Typography variant="body2" color="text.secondary">
                        {job.address}
                      </Typography>
                      <Typography variant="body2" color="text.secondary">
                        Started at {job.startTime}
                      </Typography>
                      <Button
                        variant="outlined"
                        size="small"
                        sx={{ borderRadius: 999, textTransform: 'none', mt: 1 }}
                        endIcon={<TimelineRounded fontSize="small" />}
                      >
                        View timeline
                      </Button>
                      <InfoTooltip label="Timeline opens the job’s event trail without altering the dispatch flow." />
                    </Stack>
                  </Box>
                </Card>
              );
            })}
          </Stack>
        </Card>

        <Stack spacing={3} sx={{ height: '100%' }}>
          <Card sx={{ p: 3, borderRadius: 3 }}>
            <Stack direction="row" justifyContent="space-between" alignItems="center">
              <Typography variant="h6" fontWeight={700}>
                Dispatch alerts
              </Typography>
              <InfoTooltip label="Feed mirrors incoming alert stream; updates on refresh." placement="left">
                <Chip label="Live" size="small" color="success" sx={{ borderRadius: 999 }} />
              </InfoTooltip>
            </Stack>
            <Box sx={{ mt: 2 }}>
              <ShadcnCallout
                title="Alert stream"
                description="Traffic, battery, and route deviations surface here; resolving upstream clears them on next fetch."
                badge="Signals"
                tone="info"
              />
            </Box>
            <Stack spacing={2.5} mt={3}>
              {alertFeed.map((alert) => (
                <Box
                  key={alert.id}
                  sx={{
                    borderRadius: 2,
                    border: '1px solid rgba(15,23,42,0.06)',
                    p: 2,
                    backgroundColor:
                      alert.severity === 'warning'
                        ? 'rgba(251, 191, 36, 0.14)'
                        : 'rgba(14, 165, 233, 0.12)',
                  }}
                >
                  <Typography fontWeight={600}>{alert.title}</Typography>
                  <Typography variant="body2" color="text.secondary" mt={0.5}>
                    {alert.detail}
                  </Typography>
                  <Typography variant="caption" color="text.secondary" mt={1} display="block">
                    {alert.timestamp}
                  </Typography>
                </Box>
              ))}
            </Stack>
          </Card>

          <Card sx={{ p: 3, borderRadius: 3, flexGrow: 1 }}>
            <Stack direction="row" alignItems="center" justifyContent="space-between" mb={2} gap={1}>
              <Typography variant="h6" fontWeight={700}>
                Network timeline
              </Typography>
              <InfoTooltip label="Chronological job events; mirrors dispatch stream without edits." />
            </Stack>
            <Box sx={{ mb: 2 }}>
              <ShadcnCallout
                title="Chronology"
                description="Shows latest job stages and pings; entries refresh alongside fleet data."
                badge="Live"
                tone="info"
              />
            </Box>
            <Stack spacing={2}>
              {liveJobs.map((job) => (
                <Stack key={`${job.id}-timeline`} spacing={0.5}>
                  <Typography variant="subtitle2" fontWeight={600}>
                    {job.provider}
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    {job.stage} • ETA {job.etaMinutes} min • Last ping {job.lastPingMinutesAgo} min ago
                  </Typography>
                </Stack>
              ))}
            </Stack>
          </Card>
        </Stack>
      </Box>
    </Stack>
  );
};

export default LiveTrackPage;
