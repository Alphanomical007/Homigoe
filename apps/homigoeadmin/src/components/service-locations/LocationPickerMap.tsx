'use client';

import React, { useEffect, useState, useRef, useMemo } from 'react';
import { MapContainer, TileLayer, Marker, Circle, useMap, useMapEvents } from 'react-leaflet';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { useTheme } from '@mui/material/styles';

// Reuse icon logic if possible, or define standard generic "Pin"
const DefaultIcon = L.icon({
    iconUrl: 'https://unpkg.com/leaflet@1.7.1/dist/images/marker-icon.png',
    shadowUrl: 'https://unpkg.com/leaflet@1.7.1/dist/images/marker-shadow.png',
    iconSize: [25, 41],
    iconAnchor: [12, 41],
});
L.Marker.prototype.options.icon = DefaultIcon;

interface LocationPickerMapProps {
    center: [number, number];
    radiusKm: number;
    onLocationSelect: (lat: number, lng: number) => void;
}

// Component to handle clicks on the map
function LocationMarker({ position, radiusKm, onLocationSelect }: { position: [number, number], radiusKm: number, onLocationSelect: (lat: number, lng: number) => void }) {
    const map = useMap();
    const markerRef = useRef<L.Marker>(null);

    const eventHandlers = useMemo(
        () => ({
            dragend() {
                const marker = markerRef.current;
                if (marker != null) {
                    const { lat, lng } = marker.getLatLng();
                    onLocationSelect(lat, lng);
                }
            },
        }),
        [onLocationSelect],
    );

    useMapEvents({
        click(e) {
            onLocationSelect(e.latlng.lat, e.latlng.lng);
            map.flyTo(e.latlng, map.getZoom());
        },
    });

    useEffect(() => {
        // Only fly to position if it changes significantly or initially?
        // Actually, we probably don't want to fly on EVERY drag, but click updates position too.
        // If we drag, position updates.
        // It's fine to flyTo, but maybe smoother without it during drag?
        // Dragging doesn't trigger useEffect until onLocationSelect updates parent state and passes back down.
        map.flyTo(position, map.getZoom());
    }, [position, map]);

    return position === null ? null : (
        <>
            <Marker
                draggable={true}
                eventHandlers={eventHandlers}
                position={position}
                ref={markerRef}
            />
            <Circle
                key={`circle-${radiusKm}-${position[0]}-${position[1]}`} // Force re-render on radius or position change
                center={position}
                radius={radiusKm * 1000} // Leaflet uses meters
                pathOptions={{
                    color: '#2196f3',
                    fillColor: '#2196f3',
                    fillOpacity: 0.2
                }}
            />
        </>
    );
}

const LocationPickerMap: React.FC<LocationPickerMapProps> = ({ center, radiusKm, onLocationSelect }) => {
    const theme = useTheme();

    return (
        <MapContainer
            center={center}
            zoom={13}
            style={{ height: '100%', width: '100%', borderRadius: '16px' }} // consistent border radius
        >
            <TileLayer
                attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            />
            <LocationMarker position={center} radiusKm={radiusKm} onLocationSelect={onLocationSelect} />
        </MapContainer>
    );
};

export default LocationPickerMap;
