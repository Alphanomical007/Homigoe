'use client';

import React, { useMemo } from 'react';
import { MapContainer, TileLayer, Marker, Popup, useMap } from 'react-leaflet';
import L, { LatLngExpression } from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { Avatar, Box, Chip, Typography } from '@mui/material';
import StarIcon from '@mui/icons-material/Star';

// Fix default icon assets when using webpack/Next.js
L.Icon.Default.mergeOptions({
  iconRetinaUrl: new URL('leaflet/dist/images/marker-icon-2x.png', import.meta.url).toString(),
  iconUrl: new URL('leaflet/dist/images/marker-icon.png', import.meta.url).toString(),
  shadowUrl: new URL('leaflet/dist/images/marker-shadow.png', import.meta.url).toString(),
});

const createMarkerIcon = (label: string, background: string) =>
  L.divIcon({
    className: 'homigoe-map-icon',
    html: `
      <div style="
        width: 42px;
        height: 42px;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-weight: 700;
        font-size: 16px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.25);
        background: ${background};
        border: 3px solid #ffffff;
      ">
        ${label}
      </div>
    `,
    iconSize: [42, 42],
    iconAnchor: [21, 42],
    popupAnchor: [0, -36],
  });

interface ProviderMarker {
  id: string;
  name: string;
  rating?: number;
  serviceName?: string;
  status?: string;
  photoURL?: string;
  location: {
    latitude: number;
    longitude: number;
  };
}

interface JobMarker {
  id: string;
  serviceName: string;
  customerName?: string;
  providerName?: string;
  status: string;
  scheduledDate?: string;
  location: {
    latitude: number;
    longitude: number;
  };
}

interface LiveLeafletMapProps {
  center: LatLngExpression;
  zoom?: number;
  providers: ProviderMarker[];
  jobs: JobMarker[];
  onProviderClick?: (provider: ProviderMarker) => void;
  onJobClick?: (job: JobMarker) => void;
}

const statusColor = (status: string) => {
  switch (status) {
    case 'in_progress':
    case 'In Progress':
      return '#0288d1';
    case 'confirmed':
    case 'Confirmed':
      return '#2e7d32';
    case 'pending':
    case 'Pending':
      return '#f9a825';
    default:
      return '#6d4c41';
  }
};

const Recenter: React.FC<{ center: LatLngExpression }> = ({ center }) => {
  const map = useMap();
  React.useEffect(() => {
    map.setView(center);
  }, [center, map]);
  return null;
};

const LiveLeafletMap: React.FC<LiveLeafletMapProps> = ({
  center,
  zoom = 12,
  providers,
  jobs,
  onProviderClick,
  onJobClick,
}) => {
  const providerMarkers = useMemo(
    () =>
      providers.map((provider) => ({
        ...provider,
        icon: createMarkerIcon('P', '#1976d2'),
      })),
    [providers],
  );

  const jobMarkers = useMemo(
    () =>
      jobs.map((job) => ({
        ...job,
        icon: createMarkerIcon('J', statusColor(job.status)),
      })),
    [jobs],
  );

  return (
    <MapContainer
      center={center}
      zoom={zoom}
      style={{ width: '100%', height: '100%' }}
      scrollWheelZoom
    >
      <Recenter center={center} />
      <TileLayer
        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
        url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
      />

      {providerMarkers.map((provider) => (
        <Marker
          key={`provider-${provider.id}`}
          position={[provider.location.latitude, provider.location.longitude]}
          icon={provider.icon}
          eventHandlers={{
            click: () => onProviderClick?.(provider),
          }}
        >
          <Popup minWidth={220}>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.5, mb: 1 }}>
              <Avatar src={provider.photoURL} sx={{ width: 48, height: 48 }}>
                {provider.name.charAt(0)}
              </Avatar>
              <Box>
                <Typography variant="subtitle1" fontWeight={600}>
                  {provider.name}
                </Typography>
                {provider.serviceName && (
                  <Typography variant="caption" color="text.secondary">
                    {provider.serviceName}
                  </Typography>
                )}
              </Box>
            </Box>
            {provider.rating != null && (
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                <StarIcon sx={{ fontSize: 16, color: '#f59e0b' }} />
                <Typography variant="body2" fontWeight={600}>
                  {provider.rating.toFixed(1)}
                </Typography>
              </Box>
            )}
            {provider.status && (
              <Chip
                label={provider.status}
                size="small"
                color="success"
                sx={{ mt: 1, fontWeight: 600 }}
              />
            )}
          </Popup>
        </Marker>
      ))}

      {jobMarkers.map((job) => (
        <Marker
          key={`job-${job.id}`}
          position={[job.location.latitude, job.location.longitude]}
          icon={job.icon}
          eventHandlers={{
            click: () => onJobClick?.(job),
          }}
        >
          <Popup minWidth={220}>
            <Typography variant="subtitle1" fontWeight={600} gutterBottom>
              {job.serviceName}
            </Typography>
            {job.customerName && (
              <Typography variant="body2" color="text.secondary">
                Customer: {job.customerName}
              </Typography>
            )}
            {job.providerName && (
              <Typography variant="body2" color="text.secondary">
                Provider: {job.providerName}
              </Typography>
            )}
            <Chip
              label={job.status.replace('_', ' ').toUpperCase()}
              size="small"
              sx={{
                mt: 1,
                fontWeight: 600,
                backgroundColor: statusColor(job.status),
                color: 'white',
              }}
            />
          </Popup>
        </Marker>
      ))}
    </MapContainer>
  );
};

export default LiveLeafletMap;
