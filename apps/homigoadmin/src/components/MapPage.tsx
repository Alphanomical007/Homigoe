'use client';

import React, { useState, useEffect, useCallback } from 'react';
import {
  Box,
  Card,
  CardContent,
  Typography,
  Paper,
  Chip,
  Avatar,
  Rating,
  IconButton,
  Tooltip,
  CircularProgress,
  Alert,
  Fab,
  Drawer,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  Divider,
} from '@mui/material';
import {
  MyLocation as MyLocationIcon,
  Refresh as RefreshIcon,
  Fullscreen as FullscreenIcon,
  FullscreenExit as FullscreenExitIcon,
  Person as PersonIcon,
  Phone as PhoneIcon,
  Email as EmailIcon,
  LocationOn as LocationIcon,
  Layers as LayersIcon,
  FilterList as FilterListIcon,
} from '@mui/icons-material';
import { Wrapper, Status } from '@googlemaps/react-wrapper';
import { ProviderService, type Provider } from '@/services/userService';

// Google Maps API Key - In production, this should come from environment variables
const GOOGLE_MAPS_API_KEY = process.env.NEXT_PUBLIC_GOOGLE_MAPS_API_KEY || 'YOUR_API_KEY_HERE';

// Demo provider locations (New York area)
const demoProviderLocations = [
  { id: 'provider-1', name: 'CleanPro Services', lat: 40.7128, lng: -74.0060, category: 'Cleaning' },
  { id: 'provider-3', name: 'GreenThumb Landscaping', lat: 40.7589, lng: -73.9851, category: 'Gardening' },
  { id: 'provider-5', name: 'FixIt Fast', lat: 40.6892, lng: -74.0445, category: 'Repair & Maintenance' },
  { id: 'provider-7', name: 'MoveMasters', lat: 40.7505, lng: -73.9934, category: 'Moving' },
  { id: 'provider-8', name: 'ElectroFix Pro', lat: 40.7282, lng: -73.7949, category: 'Repair & Maintenance' },
  { id: 'provider-9', name: 'Sparkle Clean', lat: 40.6782, lng: -73.9442, category: 'Cleaning' },
];

interface OnlineProvider extends Provider {
  location?: {
    lat: number;
    lng: number;
  };
}

interface GoogleMapProps {
  providers: OnlineProvider[];
  selectedProvider: OnlineProvider | null;
  onProviderSelect: (provider: OnlineProvider) => void;
  center: { lat: number; lng: number };
  zoom: number;
}

// Custom Google Maps Component
const GoogleMap: React.FC<GoogleMapProps> = ({
  providers,
  selectedProvider,
  onProviderSelect,
  center,
  zoom,
}) => {
  const [map, setMap] = useState<google.maps.Map | null>(null);
  const [markers, setMarkers] = useState<google.maps.Marker[]>([]);

  const mapRef = useCallback((node: HTMLDivElement) => {
    if (node !== null && !map) {
      const mapInstance = new google.maps.Map(node, {
        center,
        zoom,
        styles: [
          {
            featureType: 'poi',
            elementType: 'labels',
            stylers: [{ visibility: 'off' }],
          },
        ],
      });
      setMap(mapInstance);
    }
  }, [map, center, zoom]);

  useEffect(() => {
    if (!map) return;

    // Clear existing markers
    markers.forEach(marker => marker.setMap(null));
    setMarkers([]);

    // Create new markers for online providers
    const newMarkers = providers.map(provider => {
      if (!provider.location) return null;

      const marker = new google.maps.Marker({
        position: provider.location,
        map,
        title: provider.name,
        icon: {
          path: google.maps.SymbolPath.CIRCLE,
          scale: 8,
          fillColor: provider.status === 'Active' ? '#4caf50' : '#ff9800',
          fillOpacity: 0.8,
          strokeColor: '#ffffff',
          strokeWeight: 2,
        },
      });

      // Add click listener
      marker.addListener('click', () => {
        onProviderSelect(provider);
      });

      return marker;
    }).filter(Boolean) as google.maps.Marker[];

    setMarkers(newMarkers);
  }, [map, providers, onProviderSelect, markers]);

  return <div ref={mapRef} style={{ width: '100%', height: '100%' }} />;
};

// Loading component for Google Maps
const MapLoadingComponent: React.FC<{ error?: Error }> = ({ error }) => {
  if (error) {
    return (
      <Alert severity="error" sx={{ height: '100%', display: 'flex', alignItems: 'center' }}>
        <Box>
          <Typography variant="h6" gutterBottom>
            Google Maps Load Error
          </Typography>
          <Typography variant="body2">
            {GOOGLE_MAPS_API_KEY === 'YOUR_API_KEY_HERE' 
              ? 'Please configure your Google Maps API key in environment variables.'
              : `Error loading Google Maps: ${error.message}`
            }
          </Typography>
        </Box>
      </Alert>
    );
  }

  return (
    <Box 
      sx={{ 
        height: '100%', 
        display: 'flex', 
        alignItems: 'center', 
        justifyContent: 'center',
        flexDirection: 'column',
        gap: 2,
      }}
    >
      <CircularProgress size={60} />
      <Typography variant="h6" color="text.secondary">
        Loading Google Maps...
      </Typography>
    </Box>
  );
};

// Provider Info Drawer Component
const ProviderInfoDrawer: React.FC<{
  provider: OnlineProvider | null;
  open: boolean;
  onClose: () => void;
}> = ({ provider, open, onClose }) => {
  if (!provider) return null;

  return (
    <Drawer
      anchor="right"
      open={open}
      onClose={onClose}
      sx={{
        '& .MuiDrawer-paper': {
          width: 350,
          p: 0,
        },
      }}
    >
      <Box sx={{ p: 3 }}>
        <Box sx={{ display: 'flex', alignItems: 'center', mb: 3 }}>
          <Avatar
            sx={{ 
              width: 60, 
              height: 60, 
              mr: 2,
              bgcolor: provider.status === 'Active' ? '#4caf50' : '#ff9800',
            }}
          >
            <PersonIcon fontSize="large" />
          </Avatar>
          <Box>
            <Typography variant="h6" sx={{ fontWeight: 'bold' }}>
              {provider.name}
            </Typography>
            <Chip
              label={`${provider.status} • Online`}
              color={provider.status === 'Active' ? 'success' : 'warning'}
              size="small"
              sx={{ mt: 0.5 }}
            />
          </Box>
        </Box>

        <Divider sx={{ mb: 3 }} />

        <List sx={{ p: 0 }}>
          <ListItem sx={{ px: 0 }}>
            <ListItemIcon>
              <LocationIcon />
            </ListItemIcon>
            <ListItemText
              primary="Service Category"
              secondary={provider.serviceCategory}
            />
          </ListItem>

          <ListItem sx={{ px: 0 }}>
            <ListItemIcon>
              <PersonIcon />
            </ListItemIcon>
            <ListItemText
              primary="Rating"
              secondary={
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                  <Rating value={provider.averageRating} readOnly size="small" />
                  <Typography variant="body2" color="text.secondary">
                    ({provider.averageRating.toFixed(1)})
                  </Typography>
                </Box>
              }
            />
          </ListItem>

          {provider.email && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <EmailIcon />
              </ListItemIcon>
              <ListItemText
                primary="Email"
                secondary={provider.email}
              />
            </ListItem>
          )}

          {provider.phone && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <PhoneIcon />
              </ListItemIcon>
              <ListItemText
                primary="Phone"
                secondary={provider.phone}
              />
            </ListItem>
          )}

          {provider.description && (
            <ListItem sx={{ px: 0 }}>
              <ListItemIcon>
                <PersonIcon />
              </ListItemIcon>
              <ListItemText
                primary="Description"
                secondary={provider.description}
              />
            </ListItem>
          )}

          <ListItem sx={{ px: 0 }}>
            <ListItemIcon>
              <LocationIcon />
            </ListItemIcon>
            <ListItemText
              primary="Location"
              secondary={
                provider.location 
                  ? `${provider.location.lat.toFixed(4)}, ${provider.location.lng.toFixed(4)}`
                  : 'Location not available'
              }
            />
          </ListItem>
        </List>
      </Box>
    </Drawer>
  );
};

const MapPage: React.FC = () => {
  const [providers, setProviders] = useState<OnlineProvider[]>([]);
  const [selectedProvider, setSelectedProvider] = useState<OnlineProvider | null>(null);
  const [loading, setLoading] = useState(true);
  const [isDemoMode, setIsDemoMode] = useState(false);
  const [isFullscreen, setIsFullscreen] = useState(false);
  const [drawerOpen, setDrawerOpen] = useState(false);

  // New York City center coordinates
  const [mapCenter] = useState({ lat: 40.7128, lng: -74.0060 });
  const [mapZoom] = useState(11);

  const fetchOnlineProviders = useCallback(async () => {
    try {
      setLoading(true);
      const allProviders = await ProviderService.getAllProviders();
      
      // Check if demo mode
      const demoCheck = allProviders.some(provider => provider.id.startsWith('provider-'));
      setIsDemoMode(demoCheck);

      // Filter online providers and add demo locations
      const onlineProviders = allProviders
        .filter(provider => provider.status === 'Active')
        .map(provider => {
          // In demo mode, add random locations from our demo data
          if (demoCheck) {
            const demoLocation = demoProviderLocations.find(loc => loc.id === provider.id);
            if (demoLocation) {
              return {
                ...provider,
                location: {
                  lat: demoLocation.lat,
                  lng: demoLocation.lng,
                },
              };
            }
          }
          
          // In real mode, providers would have actual location data
          return {
            ...provider,
            location: undefined, // This would come from Firestore in real implementation
          };
        })
        .filter(provider => provider.location); // Only show providers with locations

      setProviders(onlineProviders);
    } catch (error) {
      console.error('Error fetching online providers:', error);
      setIsDemoMode(true);
      
      // Fallback to demo data
      const demoProviders: OnlineProvider[] = demoProviderLocations.map(loc => ({
        id: loc.id,
        name: loc.name,
        serviceCategory: loc.category,
        averageRating: 4.0 + Math.random(),
        status: 'Active' as const,
        email: `${loc.name.toLowerCase().replace(/\s+/g, '')}@example.com`,
        phone: `+1-555-${Math.floor(Math.random() * 9000) + 1000}`,
        description: `Professional ${loc.category.toLowerCase()} services`,
        joinDate: new Date(),
        location: {
          lat: loc.lat,
          lng: loc.lng,
        },
      }));
      
      setProviders(demoProviders);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchOnlineProviders();
    
    // Refresh every 30 seconds in demo mode to simulate real-time updates
    const interval = setInterval(() => {
      if (isDemoMode) {
        fetchOnlineProviders();
      }
    }, 30000);

    return () => clearInterval(interval);
  }, [fetchOnlineProviders, isDemoMode]);

  const handleProviderSelect = (provider: OnlineProvider) => {
    setSelectedProvider(provider);
    setDrawerOpen(true);
  };

  const toggleFullscreen = () => {
    setIsFullscreen(!isFullscreen);
  };

  const render = (status: Status) => {
    if (status === Status.LOADING) return <MapLoadingComponent />;
    if (status === Status.FAILURE) return <MapLoadingComponent error={new Error('Failed to load Google Maps')} />;
    return <MapLoadingComponent />;
  };

  return (
    <Box sx={{ height: isFullscreen ? '100vh' : 'calc(100vh - 100px)', position: 'relative' }}>
      {/* Demo Mode Banner */}
      {isDemoMode && !isFullscreen && (
        <Paper
          elevation={2}
          sx={{
            p: 2,
            mb: 2,
            background: 'linear-gradient(135deg, #2196f3 0%, #1976d2 100%)',
            color: 'white',
            borderRadius: 2,
            textAlign: 'center',
          }}
        >
          <Typography variant="h6" sx={{ fontWeight: 'bold', mb: 1 }}>
            🗺️ Real-Time Provider Map (Demo Mode)
          </Typography>
          <Typography variant="body2" sx={{ opacity: 0.9 }}>
            Showing {providers.length} online providers in the New York area with simulated real-time locations.
          </Typography>
        </Paper>
      )}

      {/* Map Container */}
      <Card 
        elevation={3} 
        sx={{ 
          height: isDemoMode && !isFullscreen ? 'calc(100% - 120px)' : '100%',
          position: 'relative',
          overflow: 'hidden',
        }}
      >
        {GOOGLE_MAPS_API_KEY === 'YOUR_API_KEY_HERE' ? (
          <Box sx={{ p: 3, textAlign: 'center', height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <Alert severity="warning" sx={{ maxWidth: 500 }}>
              <Typography variant="h6" gutterBottom>
                Google Maps API Key Required
              </Typography>
              <Typography variant="body2">
                To enable the real-time provider map, please add your Google Maps API key to the environment variables as NEXT_PUBLIC_GOOGLE_MAPS_API_KEY.
                <br /><br />
                Get your API key from the Google Cloud Console and enable the Maps JavaScript API.
              </Typography>
            </Alert>
          </Box>
        ) : (
          <Wrapper apiKey={GOOGLE_MAPS_API_KEY} render={render}>
            <GoogleMap
              providers={providers}
              selectedProvider={selectedProvider}
              onProviderSelect={handleProviderSelect}
              center={mapCenter}
              zoom={mapZoom}
            />
          </Wrapper>
        )}

        {/* Map Controls */}
        <Box
          sx={{
            position: 'absolute',
            top: 16,
            right: 16,
            display: 'flex',
            flexDirection: 'column',
            gap: 1,
          }}
        >
          <Tooltip title="Refresh Provider Locations">
            <Fab
              size="small"
              onClick={fetchOnlineProviders}
              disabled={loading}
              sx={{ bgcolor: 'white', '&:hover': { bgcolor: 'grey.100' } }}
            >
              {loading ? <CircularProgress size={20} /> : <RefreshIcon />}
            </Fab>
          </Tooltip>

          <Tooltip title={isFullscreen ? 'Exit Fullscreen' : 'Enter Fullscreen'}>
            <Fab
              size="small"
              onClick={toggleFullscreen}
              sx={{ bgcolor: 'white', '&:hover': { bgcolor: 'grey.100' } }}
            >
              {isFullscreen ? <FullscreenExitIcon /> : <FullscreenIcon />}
            </Fab>
          </Tooltip>
        </Box>

        {/* Map Legend */}
        {!isFullscreen && (
          <Card
            sx={{
              position: 'absolute',
              bottom: 16,
              left: 16,
              p: 2,
              minWidth: 200,
            }}
          >
            <Typography variant="subtitle2" sx={{ fontWeight: 'bold', mb: 1 }}>
              Legend
            </Typography>
            <Box sx={{ display: 'flex', alignItems: 'center', mb: 1 }}>
              <Box
                sx={{
                  width: 12,
                  height: 12,
                  borderRadius: '50%',
                  bgcolor: '#4caf50',
                  mr: 1,
                  border: '2px solid white',
                }}
              />
              <Typography variant="body2">Active Provider</Typography>
            </Box>
            <Box sx={{ display: 'flex', alignItems: 'center' }}>
              <Box
                sx={{
                  width: 12,
                  height: 12,
                  borderRadius: '50%',
                  bgcolor: '#ff9800',
                  mr: 1,
                  border: '2px solid white',
                }}
              />
              <Typography variant="body2">Provider (Other Status)</Typography>
            </Box>
          </Card>
        )}
      </Card>

      {/* Provider Info Drawer */}
      <ProviderInfoDrawer
        provider={selectedProvider}
        open={drawerOpen}
        onClose={() => setDrawerOpen(false)}
      />
    </Box>
  );
};

export default MapPage;