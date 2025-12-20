'use client';

import React, { useEffect, useState } from 'react';
import { Box, Paper, Typography, CircularProgress, Card } from '@mui/material';
import dynamic from 'next/dynamic';
import { collection, query, where, getDocs } from 'firebase/firestore';
import { db } from '../../lib/firebase';
import 'leaflet/dist/leaflet.css';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';

// Dynamic import for Leaflet (client-side only)
const MapContainer = dynamic(
    () => import('react-leaflet').then((mod) => mod.MapContainer),
    { ssr: false }
);
const TileLayer = dynamic(
    () => import('react-leaflet').then((mod) => mod.TileLayer),
    { ssr: false }
);
const CircleMarker = dynamic(
    () => import('react-leaflet').then((mod) => mod.CircleMarker),
    { ssr: false }
);
const Tooltip = dynamic(
    () => import('react-leaflet').then((mod) => mod.Tooltip),
    { ssr: false }
);

interface MapPoint {
    id: string;
    lat: number;
    lng: number;
    type: 'provider' | 'job';
    label: string;
}

export default function HeatmapPage() {
    const [points, setPoints] = useState<MapPoint[]>([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        const fetchData = async () => {
            try {
                const newPoints: MapPoint[] = [];

                // 1. Fetch Online Providers
                const driversRef = collection(db, 'providers');
                const qDrivers = query(driversRef, where('isOnline', '==', true));
                const driverSnaps = await getDocs(qDrivers);

                driverSnaps.forEach((doc) => {
                    const d = doc.data();
                    // location can be GeoPoint or {latitude, longitude}
                    const lat = d.location?.latitude || d.location?.lat;
                    const lng = d.location?.longitude || d.location?.lng;

                    if (lat && lng) {
                        newPoints.push({
                            id: doc.id,
                            lat,
                            lng,
                            type: 'provider',
                            label: `${d.firstName || 'Provider'} (${d.rating || 4.5}★)`
                        });
                    }
                });

                // 2. Fetch Open/Searching Jobs
                const jobsRef = collection(db, 'bookings');
                const qJobs = query(jobsRef, where('status', 'in', ['SEARCHING', 'pending', 'PENDING']));
                const jobSnaps = await getDocs(qJobs);

                jobSnaps.forEach((doc) => {
                    const d = doc.data();
                    // location is usually a simple object {latitude, longitude} in bookings
                    const lat = d.location?.latitude || d.location?.lat;
                    const lng = d.location?.longitude || d.location?.lng;

                    if (lat && lng) {
                        newPoints.push({
                            id: doc.id,
                            lat,
                            lng,
                            type: 'job',
                            label: `Order #${doc.id.slice(0, 5)} - ${d.serviceName || 'Service'}`
                        });
                    }
                });

                setPoints(newPoints);
            } catch (err) {
                console.error('Error loading map data:', err);
            } finally {
                setLoading(false);
            }
        };

        fetchData();
    }, []);

    if (loading) {
        return (
            <Box sx={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '100vh', flexDirection: 'column', gap: 2 }}>
                <CircularProgress />
                <Typography>Loading Heatmap Data...</Typography>
            </Box>
        );
    }

    // Default center (San Francisco or dynamic)
    const defaultCenter = [19.0760, 72.8777]; // Mumbai (Default to India/Mumbai for Homigo)

    return (
        <ProtectedRoute>
            <DashboardLayout>
                <Box sx={{ p: 3, height: '90vh', overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
                    <Typography variant="h4" gutterBottom sx={{ fontWeight: 'bold', mb: 1 }}>
                        Live Demand & Supply Heatmap
                    </Typography>
                    <Typography variant="body1" color="text.secondary" sx={{ mb: 3 }}>
                        Visualize real-time provider density (Blue) vs open orders (Red).
                    </Typography>

                    <Paper elevation={3} sx={{ flex: 1, borderRadius: 2, overflow: 'hidden', position: 'relative' }}>
                        {/* Map */}
                        {typeof window !== 'undefined' && (
                            <MapContainer
                                center={defaultCenter as [number, number]}
                                zoom={11}
                                style={{ height: '100%', width: '100%' }}
                            >
                                <TileLayer
                                    attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                                    url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
                                />

                                {points.map((pt) => (
                                    <CircleMarker
                                        key={pt.id}
                                        center={[pt.lat, pt.lng]}
                                        pathOptions={{
                                            color: pt.type === 'provider' ? '#3b82f6' : '#ef4444',
                                            fillColor: pt.type === 'provider' ? '#3b82f6' : '#ef4444',
                                            fillOpacity: 0.6,
                                        }}
                                        radius={pt.type === 'provider' ? 8 : 12}
                                    >
                                        <Tooltip direction="top" offset={[0, -10]} opacity={1}>
                                            {pt.label}
                                        </Tooltip>
                                    </CircleMarker>
                                ))}
                            </MapContainer>
                        )}

                        {/* Legend */}
                        <Card sx={{ position: 'absolute', bottom: 20, right: 20, p: 2, zIndex: 1000, minWidth: 200 }}>
                            <Box sx={{ display: 'flex', alignItems: 'center', mb: 1 }}>
                                <Box sx={{ w: 12, h: 12, borderRadius: '50%', bgcolor: '#3b82f6', width: 12, height: 12, mr: 1 }} />
                                <Typography variant="body2">Active Provider</Typography>
                            </Box>
                            <Box sx={{ display: 'flex', alignItems: 'center' }}>
                                <Box sx={{ w: 12, h: 12, borderRadius: '50%', bgcolor: '#ef4444', width: 12, height: 12, mr: 1 }} />
                                <Typography variant="body2">Open Order</Typography>
                            </Box>
                        </Card>
                    </Paper>
                </Box>
            </DashboardLayout>
        </ProtectedRoute>
    );
}
