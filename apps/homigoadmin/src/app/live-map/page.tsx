'use client';

import React, { useState, useEffect, useCallback } from 'react';
import {
  Box,
  Card,
  CardContent,
  Typography,
  Chip,
  Avatar,
  useTheme,
  CircularProgress,
  Alert,
} from '@mui/material';
import {
  Person as PersonIcon,
  Work as WorkIcon,
  Star as StarIcon,
} from '@mui/icons-material';
import { GoogleMap, LoadScript, Marker, InfoWindow } from '@react-google-maps/api';
import DashboardLayout from '@/components/layout/DashboardLayout';
import { db } from '@/lib/firebase';
import {
  collection,
  query,
  where,
  onSnapshot,
  getDocs,
  QuerySnapshot,
  DocumentData,
  Timestamp,
} from 'firebase/firestore';

// Map container style
const mapContainerStyle = {
  width: '100%',
  height: 'calc(100vh - 120px)',
  borderRadius: '12px',
};

// Default center (you can adjust this to your preferred location)
const defaultCenter = {
  lat: 40.7128, // New York City
  lng: -74.0060,
};

interface Provider {
  id: string;
  name: string;
  photoURL?: string;
  rating?: number;
  serviceName?: string;
  location?: {
    latitude: number;
    longitude: number;
  };
  status?: 'online' | 'offline' | 'busy';
}

interface Job {
  id: string;
  serviceName: string;
  customerName?: string;
  providerName?: string;
  status: 'pending' | 'confirmed' | 'in_progress' | 'completed';
  location?: {
    latitude: number;
    longitude: number;
  };
  scheduledDate?: Timestamp | Date | string | null;
}

export default function LiveMapPage() {
  const theme = useTheme();
  const [providers, setProviders] = useState<Provider[]>([]);
  const [jobs, setJobs] = useState<Job[]>([]);
  const [loading, setLoading] = useState(true);
  const [selectedProvider, setSelectedProvider] = useState<Provider | null>(null);
  const [selectedJob, setSelectedJob] = useState<Job | null>(null);
  const [mapCenter, setMapCenter] = useState(defaultCenter);
  const [error, setError] = useState<string | null>(null);

  const generateDemoData = useCallback(() => {
    // Generate demo providers around the default center
    const demoProviders: Provider[] = [
      {
        id: '1',
        name: 'John Smith',
        rating: 4.8,
        serviceName: 'Plumbing',
        location: { latitude: 40.7128, longitude: -74.0060 },
        status: 'online',
      },
      {
        id: '2',
        name: 'Sarah Johnson',
        rating: 4.9,
        serviceName: 'Cleaning',
        location: { latitude: 40.7580, longitude: -73.9855 },
        status: 'online',
      },
      {
        id: '3',
        name: 'Mike Davis',
        rating: 4.7,
        serviceName: 'Electrical',
        location: { latitude: 40.7489, longitude: -73.9680 },
        status: 'online',
      },
      {
        id: '4',
        name: 'Emily Brown',
        rating: 4.9,
        serviceName: 'Carpentry',
        location: { latitude: 40.7306, longitude: -73.9352 },
        status: 'online',
      },
    ];

    const demoJobs: Job[] = [
      {
        id: '1',
        serviceName: 'Plumbing Repair',
        customerName: 'Alice Wilson',
        status: 'in_progress',
        location: { latitude: 40.7282, longitude: -74.0776 },
      },
      {
        id: '2',
        serviceName: 'House Cleaning',
        customerName: 'Bob Anderson',
        status: 'confirmed',
        location: { latitude: 40.7614, longitude: -73.9776 },
      },
      {
        id: '3',
        serviceName: 'Electrical Work',
        customerName: 'Carol Martinez',
        status: 'pending',
        location: { latitude: 40.7589, longitude: -73.9851 },
      },
    ];

    setProviders(demoProviders);
    setJobs(demoJobs);
  }, []);

  const loadMapData = useCallback(async () => {
    setLoading(true);
    setError(null);

    try {
      if (!db) {
        // Demo mode - generate mock data
        generateDemoData();
        setLoading(false);
        return;
      }

      // Fetch initial data
      const providersQuery = query(
        collection(db, 'providers'),
        where('status', '==', 'online')
      );
      const jobsQuery = query(
        collection(db, 'bookings'),
        where('status', 'in', ['pending', 'confirmed', 'in_progress'])
      );

      const [providersSnapshot, jobsSnapshot] = await Promise.all([
        getDocs(providersQuery),
        getDocs(jobsQuery),
      ]);

      const providersData: Provider[] = [];
      providersSnapshot.forEach((doc) => {
        const data = doc.data();
        if (data.location?.latitude && data.location?.longitude) {
          providersData.push({
            id: doc.id,
            name: data.name || 'Unknown Provider',
            photoURL: data.photoURL,
            rating: data.rating,
            serviceName: data.serviceName,
            location: data.location,
            status: data.status,
          });
        }
      });

      const jobsData: Job[] = [];
      jobsSnapshot.forEach((doc) => {
        const data = doc.data();
        if (data.location?.latitude && data.location?.longitude) {
          jobsData.push({
            id: doc.id,
            serviceName: data.serviceName || 'Service',
            customerName: data.customerName,
            providerName: data.providerName,
            status: data.status,
            location: data.location,
            scheduledDate: data.scheduledDate,
          });
        }
      });

      setProviders(providersData);
      setJobs(jobsData);

      // Set map center to first provider or job location
      if (providersData.length > 0 && providersData[0].location) {
        setMapCenter({
          lat: providersData[0].location.latitude,
          lng: providersData[0].location.longitude,
        });
      } else if (jobsData.length > 0 && jobsData[0].location) {
        setMapCenter({
          lat: jobsData[0].location.latitude,
          lng: jobsData[0].location.longitude,
        });
      }
    } catch (err) {
      console.error('Error loading map data:', err);
      setError('Failed to load map data. Using demo mode.');
      generateDemoData();
    } finally {
      setLoading(false);
    }
  }, [generateDemoData]);

  // Fetch online providers and active jobs
  useEffect(() => {
    loadMapData();

    // Set up real-time listeners
    let providersUnsubscribe: (() => void) | undefined;
    let jobsUnsubscribe: (() => void) | undefined;

    if (db) {
      // Real-time listener for providers
      const providersQuery = query(
        collection(db, 'providers'),
        where('status', '==', 'online')
      );
      
      providersUnsubscribe = onSnapshot(providersQuery, (snapshot: QuerySnapshot<DocumentData>) => {
        const providersData: Provider[] = [];
        snapshot.forEach((doc) => {
          const data = doc.data();
          if (data.location?.latitude && data.location?.longitude) {
            providersData.push({
              id: doc.id,
              name: data.name || 'Unknown Provider',
              photoURL: data.photoURL,
              rating: data.rating,
              serviceName: data.serviceName,
              location: data.location,
              status: data.status,
            });
          }
        });
        setProviders(providersData);
      });

      // Real-time listener for active jobs
      const jobsQuery = query(
        collection(db, 'bookings'),
        where('status', 'in', ['pending', 'confirmed', 'in_progress'])
      );
      
      jobsUnsubscribe = onSnapshot(jobsQuery, (snapshot: QuerySnapshot<DocumentData>) => {
        const jobsData: Job[] = [];
        snapshot.forEach((doc) => {
          const data = doc.data();
          if (data.location?.latitude && data.location?.longitude) {
            jobsData.push({
              id: doc.id,
              serviceName: data.serviceName || 'Service',
              customerName: data.customerName,
              providerName: data.providerName,
              status: data.status,
              location: data.location,
              scheduledDate: data.scheduledDate,
            });
          }
        });
        setJobs(jobsData);
      });
    }

    return () => {
      if (providersUnsubscribe) providersUnsubscribe();
      if (jobsUnsubscribe) jobsUnsubscribe();
    };
  }, [loadMapData, generateDemoData]);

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

  const handleProviderClick = useCallback((provider: Provider) => {
    setSelectedProvider(provider);
    setSelectedJob(null);
  }, []);

  const handleJobClick = useCallback((job: Job) => {
    setSelectedJob(job);
    setSelectedProvider(null);
  }, []);

  return (
    <DashboardLayout>
      <Box>
        {/* Page Header */}
        <Box sx={{ mb: 3, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <Box>
            <Typography variant="h4" fontWeight={700} gutterBottom>
              Live Tracking Map
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Real-time locations of providers and active jobs
            </Typography>
          </Box>

          {/* Stats */}
          <Box sx={{ display: 'flex', gap: 2 }}>
            <Chip
              icon={<PersonIcon />}
              label={`${providers.length} Online Providers`}
              color="primary"
              sx={{ fontWeight: 600 }}
            />
            <Chip
              icon={<WorkIcon />}
              label={`${jobs.length} Active Jobs`}
              color="secondary"
              sx={{ fontWeight: 600 }}
            />
          </Box>
        </Box>

        {/* Error Alert */}
        {error && (
          <Alert severity="info" sx={{ mb: 2 }}>
            {error}
          </Alert>
        )}

        {/* Map Container */}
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
              <LoadScript googleMapsApiKey={process.env.NEXT_PUBLIC_GOOGLE_MAPS_API_KEY || ''}>
                <GoogleMap
                  mapContainerStyle={mapContainerStyle}
                  center={mapCenter}
                  zoom={12}
                  options={{
                    styles: [
                      {
                        featureType: 'poi',
                        elementType: 'labels',
                        stylers: [{ visibility: 'off' }],
                      },
                    ],
                  }}
                >
                  {/* Provider Markers */}
                  {providers.map((provider) => (
                    <Marker
                      key={`provider-${provider.id}`}
                      position={{
                        lat: provider.location!.latitude,
                        lng: provider.location!.longitude,
                      }}
                      icon={{
                        url: 'data:image/svg+xml;charset=UTF-8,' + encodeURIComponent(`
                          <svg width="40" height="40" viewBox="0 0 40 40" xmlns="http://www.w3.org/2000/svg">
                            <circle cx="20" cy="20" r="18" fill="${theme.palette.primary.main}" stroke="white" stroke-width="3"/>
                            <text x="20" y="26" text-anchor="middle" fill="white" font-size="20" font-weight="bold">P</text>
                          </svg>
                        `),
                        scaledSize: new google.maps.Size(40, 40),
                      }}
                      onClick={() => handleProviderClick(provider)}
                    />
                  ))}

                  {/* Job Markers */}
                  {jobs.map((job) => (
                    <Marker
                      key={`job-${job.id}`}
                      position={{
                        lat: job.location!.latitude,
                        lng: job.location!.longitude,
                      }}
                      icon={{
                        url: 'data:image/svg+xml;charset=UTF-8,' + encodeURIComponent(`
                          <svg width="40" height="40" viewBox="0 0 40 40" xmlns="http://www.w3.org/2000/svg">
                            <circle cx="20" cy="20" r="18" fill="${getJobStatusColor(job.status)}" stroke="white" stroke-width="3"/>
                            <text x="20" y="26" text-anchor="middle" fill="white" font-size="20" font-weight="bold">J</text>
                          </svg>
                        `),
                        scaledSize: new google.maps.Size(40, 40),
                      }}
                      onClick={() => handleJobClick(job)}
                    />
                  ))}

                  {/* Provider Info Window */}
                  {selectedProvider && selectedProvider.location && (
                    <InfoWindow
                      position={{
                        lat: selectedProvider.location.latitude,
                        lng: selectedProvider.location.longitude,
                      }}
                      onCloseClick={() => setSelectedProvider(null)}
                    >
                      <Box sx={{ p: 1, minWidth: 200 }}>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.5, mb: 1 }}>
                          <Avatar
                            src={selectedProvider.photoURL}
                            sx={{ width: 48, height: 48 }}
                          >
                            {selectedProvider.name.charAt(0)}
                          </Avatar>
                          <Box>
                            <Typography variant="subtitle1" fontWeight={600}>
                              {selectedProvider.name}
                            </Typography>
                            <Typography variant="caption" color="text.secondary">
                              {selectedProvider.serviceName}
                            </Typography>
                          </Box>
                        </Box>
                        {selectedProvider.rating && (
                          <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                            <StarIcon sx={{ fontSize: 16, color: '#f59e0b' }} />
                            <Typography variant="body2" fontWeight={600}>
                              {selectedProvider.rating.toFixed(1)}
                            </Typography>
                          </Box>
                        )}
                        <Chip
                          label="Online"
                          size="small"
                          color="success"
                          sx={{ mt: 1, fontWeight: 600 }}
                        />
                      </Box>
                    </InfoWindow>
                  )}

                  {/* Job Info Window */}
                  {selectedJob && selectedJob.location && (
                    <InfoWindow
                      position={{
                        lat: selectedJob.location.latitude,
                        lng: selectedJob.location.longitude,
                      }}
                      onCloseClick={() => setSelectedJob(null)}
                    >
                      <Box sx={{ p: 1, minWidth: 200 }}>
                        <Typography variant="subtitle1" fontWeight={600} gutterBottom>
                          {selectedJob.serviceName}
                        </Typography>
                        {selectedJob.customerName && (
                          <Typography variant="body2" color="text.secondary" gutterBottom>
                            Customer: {selectedJob.customerName}
                          </Typography>
                        )}
                        {selectedJob.providerName && (
                          <Typography variant="body2" color="text.secondary" gutterBottom>
                            Provider: {selectedJob.providerName}
                          </Typography>
                        )}
                        <Chip
                          label={selectedJob.status.replace('_', ' ').toUpperCase()}
                          size="small"
                          sx={{
                            mt: 1,
                            fontWeight: 600,
                            backgroundColor: getJobStatusColor(selectedJob.status),
                            color: 'white',
                          }}
                        />
                      </Box>
                    </InfoWindow>
                  )}
                </GoogleMap>
              </LoadScript>
            )}
          </CardContent>
        </Card>

        {/* Legend */}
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
                    backgroundColor: theme.palette.info.main,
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
                    backgroundColor: theme.palette.success.main,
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
                    backgroundColor: theme.palette.warning.main,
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
