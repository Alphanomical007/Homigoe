'use client';

import React from 'react';
import { MapContainer, TileLayer, Marker, useMap } from 'react-leaflet';
import L, { LatLngExpression } from 'leaflet';
import 'leaflet/dist/leaflet.css';

L.Icon.Default.mergeOptions({
  iconRetinaUrl: new URL('leaflet/dist/images/marker-icon-2x.png', import.meta.url).toString(),
  iconUrl: new URL('leaflet/dist/images/marker-icon.png', import.meta.url).toString(),
  shadowUrl: new URL('leaflet/dist/images/marker-shadow.png', import.meta.url).toString(),
});

interface SingleLocationMapProps {
  center: LatLngExpression;
  zoom?: number;
  height?: string | number;
}

const Recenter: React.FC<{ center: LatLngExpression }> = ({ center }) => {
  const map = useMap();
  React.useEffect(() => {
    map.setView(center);
  }, [center, map]);
  return null;
};

const SingleLocationMap: React.FC<SingleLocationMapProps> = ({ center, zoom = 14, height = 250 }) => (
  <MapContainer
    center={center}
    zoom={zoom}
    style={{ width: '100%', height, borderRadius: '8px' }}
    scrollWheelZoom={false}
    dragging
    doubleClickZoom
  >
    <Recenter center={center} />
    <TileLayer
      attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
      url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
    />
    <Marker position={center} />
  </MapContainer>
);

export default SingleLocationMap;
