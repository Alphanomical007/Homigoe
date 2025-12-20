'use client';

import React, { useEffect } from 'react';
import { MapContainer, TileLayer, Marker, Popup, useMap } from 'react-leaflet';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { ProviderLocation } from '@/services/admin_repository';

// Fix Leaflet's default icon path issues in Next.js
const DefaultIcon = L.icon({
    iconUrl: 'https://unpkg.com/leaflet@1.7.1/dist/images/marker-icon.png',
    shadowUrl: 'https://unpkg.com/leaflet@1.7.1/dist/images/marker-shadow.png',
    iconSize: [25, 41],
    iconAnchor: [12, 41],
});

L.Marker.prototype.options.icon = DefaultIcon;

// Custom icons
const providerIcon = new L.Icon({ // Green for SUPPLY
    iconUrl: 'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-green.png',
    shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/0.7.7/images/marker-shadow.png',
    iconSize: [25, 41],
    iconAnchor: [12, 41],
    popupAnchor: [1, -34],
    shadowSize: [41, 41]
});

const demandIcon = new L.Icon({ // Red for DEMAND
    iconUrl: 'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-red.png',
    shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/0.7.7/images/marker-shadow.png',
    iconSize: [25, 41],
    iconAnchor: [12, 41],
    popupAnchor: [1, -34],
    shadowSize: [41, 41]
});

interface MapProps {
    markers: Array<{
        id: string;
        location: ProviderLocation | null;
        title: string;
        subtitle: string;
        type?: 'supply' | 'demand';
    }>;
}

const MapUpdater: React.FC<{ center: [number, number] }> = ({ center }) => {
    const map = useMap();
    useEffect(() => {
        map.setView(center, map.getZoom());
    }, [center, map]);
    return null;
};

const LiveMap: React.FC<MapProps> = ({ markers }) => {
    const validMarkers = markers.filter(m => m.location && m.location.latitude && m.location.longitude);
    const center: [number, number] = validMarkers.length > 0
        ? [validMarkers[0].location!.latitude, validMarkers[0].location!.longitude]
        : [12.9716, 77.5946]; // Default to Bangalore

    return (
        <MapContainer
            center={center}
            zoom={13}
            style={{ height: '100%', width: '100%', borderRadius: '12px' }}
        >
            <TileLayer
                attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            />
            {validMarkers.map((marker) => (
                <Marker
                    key={marker.id}
                    position={[marker.location!.latitude, marker.location!.longitude]}
                    icon={marker.type === 'demand' ? demandIcon : providerIcon}
                >
                    <Popup>
                        <strong>{marker.title}</strong><br />
                        {marker.subtitle}
                    </Popup>
                </Marker>
            ))}
            {validMarkers.length > 0 && <MapUpdater center={center} />}
        </MapContainer>
    );
};

export default LiveMap;
