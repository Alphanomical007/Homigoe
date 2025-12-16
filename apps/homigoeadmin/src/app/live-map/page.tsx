'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import {
  Alert,
  Box,
  Card,
  CardContent,
  Chip,
  CircularProgress,
  Typography,
  useTheme,
} from '@mui/material';
import { Person as PersonIcon, Work as WorkIcon } from '@mui/icons-material';
import dynamic from 'next/dynamic';
import DashboardLayout from '@/components/layout/DashboardLayout';
import { db } from '@/lib/firebase';
import {
  collection,
  getDocs,
  onSnapshot,
  query,
  where,
  DocumentData,
  QueryDocumentSnapshot,
} from 'firebase/firestore';

const LiveLeafletMap = dynamic(() => import('@/components/maps/LiveLeafletMap'), {
  ssr: false,
});

const ACTIVE_JOB_STATUSES = ['pending', 'confirmed', 'in_progress'] as const;
const ACTIVE_JOB_STATUS_SET = new Set<string>(ACTIVE_JOB_STATUSES);

interface Coordinates {
  latitude: number;
  longitude: number;
  formattedAddress?: string;
}

const DEFAULT_CENTER: Coordinates = {
  latitude: 40.7128,
  longitude: -74.006,
};

interface Provider {
  id: string;
  name: string;
  photoURL?: string | null;
  rating?: number;
  serviceName?: string;
  location?: Coordinates | null;
  status?: string;
}

interface Job {
  id: string;
  serviceName: string;
  customerName?: string;
  providerName?: string;
  status: string;
  location?: Coordinates | null;
  scheduledDate?: string | null;
}

type ProviderMarker = Provider & { location: Coordinates };
type JobMarker = Job & { location: Coordinates };

type CoordinateSource = {
  latitude?: unknown;
  longitude?: unknown;
  lat?: unknown;
  lng?: unknown;
  lon?: unknown;
  formattedAddress?: unknown;
  formatted_address?: unknown;
  address?: unknown;
  displayName?: unknown;
};

const isCoordinateSource = (value: unknown): value is CoordinateSource =>
  typeof value === 'object' && value !== null;

const extractCoordinates = (source: unknown): Coordinates | null => {
  if (!isCoordinateSource(source)) {
    return null;
  }

  const latitude =
    typeof source.latitude === 'number'
      ? source.latitude
      : typeof source.lat === 'number'
        ? source.lat
        : undefined;

  const longitude =
    typeof source.longitude === 'number'
      ? source.longitude
      : typeof source.lng === 'number'
        ? source.lng
        : typeof source.lon === 'number'
          ? source.lon
          : undefined;

  if (typeof latitude !== 'number' || typeof longitude !== 'number') {
    return null;
  }

  const formattedAddress =
    typeof source.formattedAddress === 'string'
      ? source.formattedAddress
      : typeof source.formatted_address === 'string'
        ? source.formatted_address
        : typeof source.address === 'string'
          ? source.address
          : typeof source.displayName === 'string'
            ? source.displayName
            : undefined;

  return {
    latitude,
    longitude,
    formattedAddress,
  };
};

const mapProviderDoc = (doc: QueryDocumentSnapshot<DocumentData>): Provider => {
  const data = doc.data();
  const location = extractCoordinates(data.location);

  const rating =
    typeof data.rating === 'number'
      ? data.rating
      : typeof data.providerDetails?.averageRating === 'number'
        ? data.providerDetails.averageRating
        : undefined;

  const serviceName =
    data.serviceName ||
    data.providerDetails?.primaryService ||
    data.providerDetails?.linkedServices?.[0];

  const name =
    data.name ||
    data.displayName ||
    data.providerDetails?.businessName ||
    data.providerDetails?.ownerName ||
    'Unknown Provider';

  return {
    id: doc.id,
    name,
    photoURL: data.photoURL || data.profileImage || data.providerDetails?.logoUrl || null,
    rating,
    serviceName,
    location,
    status: data.presenceStatus || data.status || 'offline',
  };
};

const mapJobDoc = (doc: QueryDocumentSnapshot<DocumentData>): Job => {
  const data = doc.data();
  const location =
    extractCoordinates(data.location) ||
    extractCoordinates(data.serviceLocation) ||
    extractCoordinates(data.bookingLocation);

  const scheduledRaw =
    data.scheduledAt?.toDate?.() ??
    data.scheduledDate?.toDate?.() ??
    data.scheduledAt ??
    data.scheduledDate ??
    null;

  const scheduledDate =
    scheduledRaw instanceof Date
      ? scheduledRaw.toISOString()
      : typeof scheduledRaw === 'string'
        ? scheduledRaw
        : null;

  return {
    id: doc.id,
    serviceName: data.serviceName || data.service?.name || 'Service',
    customerName: data.customer?.name || data.customerName,
    providerName: data.provider?.name || data.providerName,
    status: data.status || 'pending',
    location,
    scheduledDate,
  };
};

const isProviderMarker = (provider: Provider): provider is ProviderMarker =>
  !!provider.location &&
  typeof provider.location.latitude === 'number' &&
  typeof provider.location.longitude === 'number';

const isJobMarker = (job: Job): job is JobMarker =>
  !!job.location &&
  typeof job.location.latitude === 'number' &&
  typeof job.location.longitude === 'number';

const filterActiveProviders = (items: Provider[]): Provider[] =>
  items.filter((provider) => ['online', 'busy'].includes(provider.status ?? ''));

const filterActiveJobs = (items: Job[]): Job[] =>
  items.filter((job) => ACTIVE_JOB_STATUS_SET.has(job.status));

export default function LiveMapPage() {
  const theme = useTheme();
  const [providers, setProviders] = useState<Provider[]>([]);
  const [jobs, setJobs] = useState<Job[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const providerMarkers = useMemo(() => providers.filter(isProviderMarker), [providers]);
  const jobMarkers = useMemo(() => jobs.filter(isJobMarker), [jobs]);

  const mapCenter = useMemo<[number, number]>(() => {
    if (providerMarkers.length > 0) {
      const { latitude, longitude } = providerMarkers[0].location;
      return [latitude, longitude];
    }

    if (jobMarkers.length > 0) {
      const { latitude, longitude } = jobMarkers[0].location;
      return [latitude, longitude];
    }

    return [DEFAULT_CENTER.latitude, DEFAULT_CENTER.longitude];
  }, [providerMarkers, jobMarkers]);

  const loadMapData = useCallback(async () => {
    setLoading(true);
    setError(null);

    if (!db) {
      setError('Live map requires a configured Firestore connection.');
      setLoading(false);
      return;
    }

    try {
      const providersQuery = query(collection(db, 'users'), where('role', '==', 'provider'));
      const jobsQuery = query(collection(db, 'bookings'), where('status', 'in', ACTIVE_JOB_STATUSES));

      const [providersSnapshot, jobsSnapshot] = await Promise.all([
        getDocs(providersQuery),
        getDocs(jobsQuery),
      ]);

      const initialProviders = filterActiveProviders(
        providersSnapshot.docs.map((doc) => mapProviderDoc(doc)),
      );
      const initialJobs = filterActiveJobs(jobsSnapshot.docs.map((doc) => mapJobDoc(doc)));

      setProviders(initialProviders);
      setJobs(initialJobs);
    } catch (err) {
      console.error('Error loading map data:', err);
      setError('Failed to load live map data. Showing last known data.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadMapData();
  }, [loadMapData]);

  useEffect(() => {
    if (!db) {
      return;
    }

    const providersQuery = query(collection(db, 'users'), where('role', '==', 'provider'));
    // Use 'bookings' instead of 'orders'
    const jobsQuery = query(collection(db, 'bookings'), where('status', 'in', ACTIVE_JOB_STATUSES));

    const providersUnsubscribe = onSnapshot(
      providersQuery,
      (snapshot) => {
        const realtimeProviders = filterActiveProviders(
          snapshot.docs.map((doc) => mapProviderDoc(doc)),
        );
        setProviders(realtimeProviders);
      },
      (snapshotError) => {
        console.error('Providers listener error:', snapshotError);
        setError('Real-time provider updates unavailable. Showing last known data.');
      },
    );

    const jobsUnsubscribe = onSnapshot(
      jobsQuery,
      (snapshot) => {
        const realtimeJobs = filterActiveJobs(snapshot.docs.map((doc) => mapJobDoc(doc)));
        setJobs(realtimeJobs);
      },
      (snapshotError) => {
        console.error('Jobs listener error:', snapshotError);
        setError('Real-time job updates unavailable. Showing last known data.');
      },
    );

    return () => {
      providersUnsubscribe();
      jobsUnsubscribe();
    };
  }, []);

  const getJobStatusColor = (status: string) => {
    switch (status) {
      case 'in_progress':
        return theme.palette.info.main;
      case 'confirmed':
        return theme.palette.success.main;
      case 'pending':
        return theme.palette.warning.main;
      default:
        return theme.palette.grey[500];
    }
  };

  return (
    <DashboardLayout>
      <Box>
        <Box sx={{ mb: 3, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <Box>
            <Typography variant="h4" sx={{ fontWeight: 800, mb: 1, background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
              Live Tracking Map
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Real-time locations of providers and active jobs
            </Typography>
          </Box>
          <Box sx={{ display: 'flex', gap: 2 }}>
            <Chip
              icon={<PersonIcon />}
              label={`${providerMarkers.length} Online Providers`}
              color="primary"
              sx={{ fontWeight: 600 }}
            />
            <Chip
              icon={<WorkIcon />}
              label={`${jobMarkers.length} Active Jobs`}
              color="secondary"
              sx={{ fontWeight: 600 }}
            />
          </Box>
        </Box>

        {error && (
          <Alert severity="info" sx={{ mb: 2 }}>
            {error}
          </Alert>
        )}

        <Card sx={{ overflow: 'hidden' }}>
          <CardContent sx={{ p: 0, '&:last-child': { pb: 0 } }}>
            {loading ? (
              <Box
                sx={{
                  height: 'calc(100vh - 120px)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                }}
              >
                <CircularProgress />
              </Box>
            ) : (
              <Box sx={{ height: 'calc(100vh - 120px)' }}>
                <LiveLeafletMap center={mapCenter} providers={providerMarkers} jobs={jobMarkers} />
              </Box>
            )}
          </CardContent>
        </Card>

        <Card sx={{ mt: 2 }}>
          <CardContent>
            <Typography variant="subtitle2" fontWeight={600} gutterBottom>
              Map Legend
            </Typography>
            <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Box
                  sx={{
                    width: 24,
                    height: 24,
                    borderRadius: '50%',
                    backgroundColor: theme.palette.primary.main,
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    color: 'white',
                    fontSize: 12,
                    fontWeight: 700,
                  }}
                >
                  P
                </Box>
                <Typography variant="body2">Online Provider</Typography>
              </Box>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Box
                  sx={{
                    width: 24,
                    height: 24,
                    borderRadius: '50%',
                    backgroundColor: getJobStatusColor('in_progress'),
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    color: 'white',
                    fontSize: 12,
                    fontWeight: 700,
                  }}
                >
                  J
                </Box>
                <Typography variant="body2">In Progress Job</Typography>
              </Box>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Box
                  sx={{
                    width: 24,
                    height: 24,
                    borderRadius: '50%',
                    backgroundColor: getJobStatusColor('confirmed'),
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    color: 'white',
                    fontSize: 12,
                    fontWeight: 700,
                  }}
                >
                  J
                </Box>
                <Typography variant="body2">Confirmed Job</Typography>
              </Box>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Box
                  sx={{
                    width: 24,
                    height: 24,
                    borderRadius: '50%',
                    backgroundColor: getJobStatusColor('pending'),
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    color: 'white',
                    fontSize: 12,
                    fontWeight: 700,
                  }}
                >
                  J
                </Box>
                <Typography variant="body2">Pending Job</Typography>
              </Box>
            </Box>
          </CardContent>
        </Card>
      </Box>
    </DashboardLayout>
  );
}
