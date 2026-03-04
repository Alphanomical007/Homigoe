'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import {
  Alert,
  Avatar,
  Box,
  Card,
  Chip,
  CircularProgress,
  Divider,
  Drawer,
  Fab,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  Rating,
  Tooltip,
  Typography,
} from '@mui/material';
import {
  Email as EmailIcon,
  Fullscreen as FullscreenIcon,
  FullscreenExit as FullscreenExitIcon,
  LocationOn as LocationIcon,
  Person as PersonIcon,
  Phone as PhoneIcon,
  Refresh as RefreshIcon,
} from '@mui/icons-material';
import dynamic from 'next/dynamic';
import { collection, onSnapshot, query, where } from 'firebase/firestore';
import { db } from '@/lib/firebase';

const LiveLeafletMap = dynamic(() => import('@/components/maps/LiveLeafletMap'), {
  ssr: false,
});

interface ProviderLocation {
  latitude: number;
  longitude: number;
  formattedAddress?: string;
}

interface OnlineProvider {
  id: string;
  name: string;
  serviceCategory?: string;
  averageRating?: number;
  email?: string;
  phone?: string;
  description?: string;
  status: 'online' | 'offline' | 'busy';
  presenceStatus?: string;
  location?: ProviderLocation;
  photoURL?: string;
}



const mapCenterDefault = { lat: 40.7128, lng: -74.006 };

interface ProviderMarker {
  id: string;
  name: string;
  rating?: number;
  serviceName?: string;
  status?: string;
  photoURL?: string;
  location: ProviderLocation;
}

const ProviderInfoDrawer: React.FC<{
  provider: OnlineProvider | null;
  open: boolean;
  onClose: () => void;
}> = ({ provider, open, onClose }) => {
  if (!provider) {
    return null;
  }

  return (
    <Drawer
      anchor="right"
      open={open}
      onClose={onClose}
      sx={{ '& .MuiDrawer-paper': { width: { xs: '100%', sm: 380 }, maxWidth: '100%', p: 0 } }}
    >
      <Box sx={{ p: { xs: 2, sm: 3 } }}>
        <Box sx={{ display: 'flex', alignItems: 'center', mb: 3 }}>
          <Avatar
            src={provider.photoURL}
            sx={{
              width: 60,
              height: 60,
              mr: 2,
              bgcolor: provider.status === 'online' ? 'success.main' : 'warning.main',
            }}
          >
            <PersonIcon fontSize="large" />
          </Avatar>
          <Box>
            <Typography variant="h6" fontWeight="bold">
              {provider.name}
            </Typography>
            <Chip
              label={provider.status === 'online' ? 'Online' : provider.status === 'busy' ? 'Busy' : 'Offline'}
              size="small"
              color={provider.status === 'online' ? 'success' : provider.status === 'busy' ? 'warning' : 'default'}
              sx={{ mt: 0.5 }}
            />
          </Box>
        </Box>

        <Divider sx={{ mb: 3 }} />

        <List sx={{ p: 0 }}>
          {provider.serviceCategory && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <LocationIcon />
              </ListItemIcon>
              <ListItemText primary="Service Category" secondary={provider.serviceCategory} />
            </ListItem>
          )}

          {typeof provider.averageRating === 'number' && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <PersonIcon />
              </ListItemIcon>
              <ListItemText
                primary="Rating"
                secondary={
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <Rating value={provider.averageRating} precision={0.1} readOnly size="small" />
                    <Typography variant="body2" color="text.secondary">
                      ({provider.averageRating.toFixed(1)})
                    </Typography>
                  </Box>
                }
              />
            </ListItem>
          )}

          {provider.email && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <EmailIcon />
              </ListItemIcon>
              <ListItemText primary="Email" secondary={provider.email} />
            </ListItem>
          )}

          {provider.phone && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <PhoneIcon />
              </ListItemIcon>
              <ListItemText primary="Phone" secondary={provider.phone} />
            </ListItem>
          )}

          {provider.description && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <PersonIcon />
              </ListItemIcon>
              <ListItemText primary="Description" secondary={provider.description} />
            </ListItem>
          )}

          {provider.location && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <LocationIcon />
              </ListItemIcon>
              <ListItemText
                primary="Coordinates"
                secondary={`${provider.location.latitude.toFixed(4)}, ${provider.location.longitude.toFixed(4)}`}
              />
            </ListItem>
          )}
        </List>
      </Box>
    </Drawer>
  );
};

const MapPage: React.FC = () => {
  const [providers, setProviders] = useState<OnlineProvider[]>([]);
  const [loading, setLoading] = useState(true);

  const [isFullscreen, setIsFullscreen] = useState(false);
  const [selectedProvider, setSelectedProvider] = useState<OnlineProvider | null>(null);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [center, setCenter] = useState(mapCenterDefault);

  useEffect(() => {
    if (!db) {
      setLoading(false);
      return;
    }

    const providersQuery = query(
      collection(db, 'users'),
      where('role', '==', 'provider'),
      where('isActive', '==', true),
    );

    const unsubscribe = onSnapshot(
      providersQuery,
      (snapshot) => {
        const nextProviders: OnlineProvider[] = [];

        snapshot.forEach((docSnapshot) => {
          const data = docSnapshot.data();
          if (!data.location || typeof data.location.latitude !== 'number' || typeof data.location.longitude !== 'number') {
            return;
          }

          nextProviders.push({
            id: docSnapshot.id,
            name: data.name || 'Provider',
            serviceCategory: Array.isArray(data.providerDetails?.serviceCategories)
              ? data.providerDetails.serviceCategories[0]
              : data.providerDetails?.primaryCategory,
            averageRating: data.providerDetails?.averageRating ?? data.providerDetails?.rating,
            email: data.email,
            phone: data.phone,
            description: data.providerDetails?.businessDescription,
            status: data.presenceStatus || 'online',
            presenceStatus: data.presenceStatus,
            location: {
              latitude: data.location.latitude,
              longitude: data.location.longitude,
              formattedAddress: data.location.formattedAddress,
            },
            photoURL: data.profileImage,
          });
        });

        setProviders(nextProviders);
        if (nextProviders.length > 0) {
          const first = nextProviders[0];
          if (first.location) {
            setCenter({ lat: first.location.latitude, lng: first.location.longitude });
          }
        } else {
          setCenter(mapCenterDefault);
        }
        setLoading(false);
      },
      (error) => {
        console.error('Failed to subscribe to providers:', error);
        setCenter(mapCenterDefault);
        setLoading(false);
      },
    );

    return () => unsubscribe();
  }, []);

  const providerMarkers = useMemo<ProviderMarker[]>(
    () =>
      providers
        .filter((provider): provider is OnlineProvider & { location: ProviderLocation } =>
          Boolean(provider.location),
        )
        .map((provider) => ({
          id: provider.id,
          name: provider.name,
          rating: provider.averageRating,
          serviceName: provider.serviceCategory,
          status: provider.status,
          photoURL: provider.photoURL,
          location: provider.location,
        })),
    [providers],
  );

  const handleRefresh = () => {


    setLoading(true);
    setTimeout(() => setLoading(false), 500);
  };

  const handleProviderSelect = useCallback(
    (marker: ProviderMarker) => {
      const provider = providers.find((item) => item.id === marker.id) ?? null;
      setSelectedProvider(provider);
      setDrawerOpen(Boolean(provider));
    },
    [providers],
  );

  const toggleFullscreen = () => {
    setIsFullscreen((prev) => !prev);
  };

  return (
    <Box
      sx={{
        height: isFullscreen ? '100vh' : 'calc(100vh - 100px)',
        position: 'relative',
        maxWidth: isFullscreen ? 'none' : 1280,
        mx: isFullscreen ? 0 : 'auto',
        px: isFullscreen ? 0 : { xs: 1, md: 2 },
      }}
    >


      <Card
        elevation={1}
        sx={{
          height: '100%',
          position: 'relative',
          overflow: 'hidden',
          borderRadius: { xs: 2, md: 3 },
        }}
      >
        {loading ? (
          <Box sx={{ height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <CircularProgress size={60} />
          </Box>
        ) : providerMarkers.length === 0 ? (
          <Box sx={{ height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <Alert severity="info" sx={{ maxWidth: 420 }}>
              No providers with location data are currently online. Invite providers to enable live tracking.
            </Alert>
          </Box>
        ) : (
          <LiveLeafletMap
            center={[center.lat, center.lng]}
            providers={providerMarkers}
            jobs={[]}
            onProviderClick={handleProviderSelect}
          />
        )}

        <Box
          sx={{
            position: 'absolute',
            top: { xs: 10, md: 16 },
            right: { xs: 10, md: 16 },
            display: 'flex',
            flexDirection: 'column',
            gap: 1,
          }}
        >
          <Tooltip title="Refresh Provider Locations">
            <Fab
              size="small"
              onClick={handleRefresh}
              disabled={loading}
              sx={{ bgcolor: 'background.paper', '&:hover': { bgcolor: 'action.hover' } }}
            >
              {loading ? <CircularProgress size={20} /> : <RefreshIcon />}
            </Fab>
          </Tooltip>

          <Tooltip title={isFullscreen ? 'Exit Fullscreen' : 'Enter Fullscreen'}>
            <Fab
              size="small"
              onClick={toggleFullscreen}
              sx={{ bgcolor: 'background.paper', '&:hover': { bgcolor: 'action.hover' } }}
            >
              {isFullscreen ? <FullscreenExitIcon /> : <FullscreenIcon />}
            </Fab>
          </Tooltip>
        </Box>

        {!isFullscreen && providerMarkers.length > 0 && (
          <Card
            sx={{
              position: 'absolute',
              bottom: { xs: 10, md: 16 },
              left: { xs: 10, md: 16 },
              p: 2,
              minWidth: 200,
              maxWidth: { xs: 'calc(100% - 20px)', sm: 280 },
              bgcolor: 'background.paper',
            }}
          >
            <Typography variant="subtitle2" fontWeight="bold" gutterBottom>
              Legend
            </Typography>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
              <Box
                sx={{
                  width: 12,
                  height: 12,
                  borderRadius: '50%',
                  bgcolor: 'primary.main',
                  mr: 1,
                  border: '2px solid white',
                }}
              />
              <Typography variant="body2">Online Provider</Typography>
            </Box>
          </Card>
        )}
      </Card>

      <ProviderInfoDrawer
        provider={selectedProvider}
        open={drawerOpen}
        onClose={() => setDrawerOpen(false)}
      />
    </Box>
  );
};

export default MapPage;