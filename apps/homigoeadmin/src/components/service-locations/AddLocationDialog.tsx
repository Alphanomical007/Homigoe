'use client';

import { useState, useEffect } from 'react';
import {
    Dialog,
    DialogTitle,
    DialogContent,
    DialogActions,
    TextField,
    Button,
    FormControl,
    InputLabel,
    Select,
    MenuItem,
    FormControlLabel,
    Switch,
    Slider,
    Typography,
    Box,
    Alert,
    Chip
} from '@mui/material';
import { collection, addDoc, serverTimestamp, doc, updateDoc } from 'firebase/firestore';
import { db } from '../../lib/firebase';
import { AdminRepository } from '../../services/admin_repository';
import useServiceTree, { ServiceTreeNode } from '../../hooks/useServiceTree';
import dynamic from 'next/dynamic';
import { CircularProgress } from '@mui/material';

// Define shared interface (could be moved to types file)
export interface ServiceRule {
    id: string;
    serviceType: string;
    location: {
        name: string;
        radiusKm: number;
        lat: number;
        lng: number;
    };
    isActive: boolean;
    serviceId?: string;
}

interface AddLocationDialogProps {
    open: boolean;
    onClose: () => void;
    serviceId?: string; // If pre-selected
    initialData?: ServiceRule | null;
}

export default function AddLocationDialog({ open, onClose, serviceId, initialData }: AddLocationDialogProps) {
    const { tree } = useServiceTree();
    const [selectedServices, setSelectedServices] = useState<string[]>(serviceId ? [serviceId] : []);
    const [locationName, setLocationName] = useState('');
    const [lat, setLat] = useState('');
    const [lng, setLng] = useState('');
    const [radius, setRadius] = useState<number>(10);
    const [isActive, setIsActive] = useState(true);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');

    useEffect(() => {
        if (open) {
            if (initialData) {
                // In edit mode, we strictly handle the single rule being edited
                setSelectedServices(initialData.serviceId ? [initialData.serviceId] : []);
                setLocationName(initialData.location.name);
                setLat(initialData.location.lat.toString());
                setLng(initialData.location.lng.toString());
                setRadius(initialData.location.radiusKm);
                setIsActive(initialData.isActive);
            } else {
                // Reset defaults for add mode
                setLocationName('');
                setLat('');
                setLng('');
                setRadius(10);
                setIsActive(true);
                if (serviceId) setSelectedServices([serviceId]);
                else setSelectedServices([]);
            }
        }
    }, [initialData, serviceId, open]);

    // Flatten to get ONLY Main Categories/Services
    const getMainServices = (node: ServiceTreeNode | null): { id: string, name: string }[] => {
        if (!node || !node.children) return [];
        const results: { id: string, name: string }[] = [];

        node.children.forEach(category => {
            if (category.type === 'category') {
                results.push({
                    id: category.id,
                    name: category.name,
                });
            }
        });
        return results;
    };

    const allServices = getMainServices(tree);

    const handleSubmit = async () => {
        setError('');
        if (selectedServices.length === 0 || !locationName || !lat || !lng) {
            setError('Please select at least one service and fill all location fields');
            return;
        }

        const latNum = parseFloat(lat);
        const lngNum = parseFloat(lng);
        if (isNaN(latNum) || isNaN(lngNum)) {
            setError('Invalid coordinates');
            return;
        }

        setLoading(true);

        try {
            // Process all selected services
            const promises = selectedServices.map(async (srvId) => {
                const serviceInfo = allServices.find(s => s.id === srvId);
                const serviceType = serviceInfo ? serviceInfo.name : 'Unknown Service';

                const payload = {
                    serviceType: serviceType,
                    location: {
                        name: locationName,
                        lat: latNum,
                        lng: lngNum,
                        radiusKm: radius
                    },
                    isActive,
                    updatedAt: serverTimestamp(),
                    updatedBy: 'admin',
                    serviceId: srvId
                };

                if (initialData && initialData.id && selectedServices.length === 1 && selectedServices[0] === initialData.serviceId) {
                    // Update existing if only 1 selected and it matches original
                    await updateDoc(doc(db, 'service_availability', initialData.id), payload);
                    await AdminRepository.logAuditEvent('update_location_rule', 'service_availability', { id: initialData.id, ...payload }, 'admin');
                } else {
                    // Create new for others (or if multiple selected in add mode)
                    // Note: If editing and user adds more, we create new ones for the new selections.
                    // If user removes original from selection in Edit mode, this logic assumes "Create". 
                    // To handle "Swap service in Edit", we might need more complex logic, but "Add Mode" is primary use case for multi-select.
                    const docRef = await addDoc(collection(db, 'service_availability'), payload);
                    await AdminRepository.logAuditEvent('create_location_rule', 'service_availability', { id: docRef.id, ...payload }, 'admin');
                }
            });

            await Promise.all(promises);

            onClose();
            if (!initialData) {
                setLocationName('');
                setLat('');
                setLng('');
                setRadius(10);
                setSelectedServices([]);
            }
        } catch (e) {
            console.error(e);
            setError('Failed to save location rules');
        } finally {
            setLoading(false);
        }
    };

    const [mapAvailable, setMapAvailable] = useState(false);

    // Dynamic import for Map to avoid SSR issues
    const LocationPickerMap = dynamic(() => import('./LocationPickerMap'), {
        ssr: false,
        loading: () => <Box sx={{ height: 300, display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: '#f1f5f9', borderRadius: 2 }}><CircularProgress /></Box>
    });

    return (
        <Dialog
            open={open}
            onClose={onClose}
            maxWidth="md"
            fullWidth
            PaperProps={{
                sx: {
                    borderRadius: 2 // Standard Material UI rounded corners
                }
            }}
        >
            <DialogTitle sx={{ pb: 1 }}>
                {initialData ? 'Edit Service Location' : 'Add Service Location'}
            </DialogTitle>
            <DialogContent sx={{ pb: 1 }}>
                {error && <Alert severity="error" sx={{ mb: 2, mt: 1 }}>{error}</Alert>}

                <Box sx={{ display: 'flex', flexDirection: { xs: 'column', md: 'row' }, gap: 3, mt: 1 }}>
                    {/* Left Form Column */}
                    <Box sx={{ flex: 1, display: 'flex', flexDirection: 'column', gap: 2 }}>
                        <FormControl fullWidth size="small">
                            <InputLabel>Services</InputLabel>
                            <Select
                                multiple
                                value={selectedServices}
                                label="Services"
                                onChange={(e) => {
                                    const value = e.target.value;
                                    setSelectedServices(typeof value === 'string' ? value.split(',') : value);
                                }}
                                renderValue={(selected) => (
                                    <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 0.5 }}>
                                        {selected.map((value) => {
                                            const s = allServices.find(srv => srv.id === value);
                                            return (
                                                <Chip
                                                    key={value}
                                                    label={s ? s.name : value}
                                                    size="small"
                                                />
                                            );
                                        })}
                                    </Box>
                                )}
                            >
                                {allServices.map((s) => (
                                    <MenuItem key={s.id} value={s.id}>
                                        {s.name}
                                    </MenuItem>
                                ))}
                            </Select>
                        </FormControl>

                        <TextField
                            label="Location Name"
                            placeholder="e.g. Whitefield, Bangalore"
                            value={locationName}
                            onChange={(e) => setLocationName(e.target.value)}
                            fullWidth
                            size="small"
                            helperText="Internal name for this rule"
                        />

                        <Box sx={{ display: 'flex', gap: 2 }}>
                            <TextField
                                label="Latitude"
                                value={lat}
                                onChange={(e) => setLat(e.target.value)}
                                fullWidth
                                size="small"
                                type="number"
                            />
                            <TextField
                                label="Longitude"
                                value={lng}
                                onChange={(e) => setLng(e.target.value)}
                                fullWidth
                                size="small"
                                type="number"
                            />
                        </Box>
                        <Typography variant="caption" color="text.secondary" sx={{ mt: -1 }}>
                            Click on the map to set coordinates automatically.
                        </Typography>

                        <Box sx={{
                            border: 1,
                            borderColor: 'divider',
                            p: 2,
                            borderRadius: 1
                        }}>
                            <Typography gutterBottom variant="subtitle2">
                                Service Radius: {radius} km
                            </Typography>
                            <Slider
                                value={radius}
                                onChange={(_, val) => setRadius(val as number)}
                                valueLabelDisplay="auto"
                                min={1}
                                max={50}
                                step={1}
                            />
                            <Typography variant="caption" color="text.secondary">
                                Drag to adjust service coverage area
                            </Typography>
                        </Box>

                        <FormControlLabel
                            control={<Switch checked={isActive} onChange={(e) => setIsActive(e.target.checked)} />}
                            label={isActive ? "Active (Visible to users)" : "Disabled (Hidden)"}
                        />
                    </Box>

                    {/* Right Map Column */}
                    <Box sx={{ flex: 1, minHeight: 400, position: 'relative' }}>
                        <div style={{ height: '100%', width: '100%', minHeight: 400, borderRadius: 8, overflow: 'hidden', border: '1px solid #e0e0e0' }}>
                            <LocationPickerMap
                                center={[
                                    parseFloat(lat) || 12.9716,
                                    parseFloat(lng) || 77.5946
                                ]}
                                radiusKm={radius}
                                onLocationSelect={(newLat, newLng) => {
                                    setLat(newLat.toFixed(6));
                                    setLng(newLng.toFixed(6));
                                }}
                            />
                        </div>
                        <Typography variant="caption" sx={{
                            position: 'absolute',
                            bottom: 8,
                            left: 8,
                            bgcolor: 'background.paper',
                            px: 1,
                            borderRadius: 1,
                            zIndex: 1000,
                            pointerEvents: 'none',
                            opacity: 0.8
                        }}>
                            Tap or drag pin to move
                        </Typography>
                    </Box>
                </Box>
            </DialogContent>
            <DialogActions sx={{ px: 3, pb: 2 }}>
                <Button onClick={onClose} color="inherit">Cancel</Button>
                <Button
                    onClick={handleSubmit}
                    variant="contained"
                    disabled={loading}
                    sx={{ minWidth: 120 }}
                >
                    {loading ? <CircularProgress size={24} color="inherit" /> : (initialData ? 'Update Location' : 'Add Location')}
                </Button>
            </DialogActions>
        </Dialog>
    );
}
