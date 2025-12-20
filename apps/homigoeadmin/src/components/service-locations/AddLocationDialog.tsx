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
    Alert
} from '@mui/material';
import { collection, addDoc, serverTimestamp, doc, updateDoc } from 'firebase/firestore';
import { db } from '../../lib/firebase';
import { AdminRepository } from '../../services/admin_repository';
import useServiceTree, { ServiceTreeNode } from '../../hooks/useServiceTree';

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
    const [selectedService, setSelectedService] = useState(serviceId || '');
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
                setSelectedService(initialData.serviceId || '');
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
                if (!serviceId) setSelectedService('');
            }
        }
    }, [initialData, serviceId, open]);

    // Flatten the tree to get all services
    const getAllServices = (node: ServiceTreeNode | null): { id: string, name: string, subCategoryName: string }[] => {
        if (!node || !node.children) return [];

        const results: { id: string, name: string, subCategoryName: string }[] = [];

        // Traverse Categories
        node.children.forEach(category => {
            if (category.type === 'category' && category.children) {
                // Traverse Subcategories/Headings
                category.children.forEach(child => {
                    if (child.type === 'heading' && child.children) {
                        // Traverse Services
                        child.children.forEach(service => {
                            if (service.type === 'service') {
                                results.push({
                                    id: service.id,
                                    name: service.name,
                                    subCategoryName: `${category.name} > ${child.name}`
                                });
                            }
                        });
                    } else if (child.type === 'service') {
                        // Direct child of category
                        results.push({
                            id: child.id,
                            name: child.name,
                            subCategoryName: category.name
                        });
                    }
                });
            }
        });

        return results;
    };

    const allServices = getAllServices(tree);

    const handleSubmit = async () => {
        setError('');
        if (!selectedService || !locationName || !lat || !lng) {
            setError('All fields are required');
            return;
        }

        // Basic lat/lng validation
        const latNum = parseFloat(lat);
        const lngNum = parseFloat(lng);
        if (isNaN(latNum) || isNaN(lngNum)) {
            setError('Invalid coordinates');
            return;
        }

        setLoading(true);

        try {
            const serviceInfo = allServices.find(s => s.id === selectedService);
            const serviceType = serviceInfo ? serviceInfo.name : 'Unknown Service'; // Store name for easy display

            const payload = {
                serviceType: serviceType, // Or store ID? The prompt says "serviceType: cleaning". Storing Name makes it human readable for now.
                // Better to store BOTH ID and Name if possible, or just ID if we want consistency.
                location: {
                    name: locationName,
                    lat: latNum,
                    lng: lngNum,
                    radiusKm: radius
                },
                isActive,
                updatedAt: serverTimestamp(),
                updatedBy: 'admin', // TODO: Get actual admin ID
                serviceId: selectedService // Store the ID for technical reference
            };

            if (initialData && initialData.id) {
                await updateDoc(doc(db, 'service_availability', initialData.id), payload);
                await AdminRepository.logAuditEvent('update_location_rule', 'service_availability', { id: initialData.id, ...payload }, 'admin');
            } else {
                const docRef = await addDoc(collection(db, 'service_availability'), payload);
                await AdminRepository.logAuditEvent('create_location_rule', 'service_availability', { id: docRef.id, ...payload }, 'admin');
            }

            onClose();
            // Reset form
            if (!initialData) {
                setLocationName('');
                setLat('');
                setLng('');
                setRadius(10);
            }
        } catch (e) {
            console.error(e);
            setError('Failed to save location rule');
        } finally {
            setLoading(false);
        }
    };

    return (
        <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
            <DialogTitle>{initialData ? 'Edit Service Location' : 'Add Service Location'}</DialogTitle>
            <DialogContent>
                {error && <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>}

                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2, mt: 1 }}>
                    <FormControl fullWidth size="small">
                        <InputLabel>Service</InputLabel>
                        <Select
                            value={selectedService}
                            label="Service"
                            onChange={(e) => setSelectedService(e.target.value)}
                        >
                            {allServices.map((s) => (
                                <MenuItem key={s.id} value={s.id}>
                                    {s.name} ({s.subCategoryName})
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
                    <Typography variant="caption" color="text.secondary">
                        Tip: Get lat/lng from Google Maps (Right click to see coordinates)
                    </Typography>

                    <Box>
                        <Typography gutterBottom>Service Radius: {radius} km</Typography>
                        <Slider
                            value={radius}
                            onChange={(_, val) => setRadius(val as number)}
                            valueLabelDisplay="auto"
                            min={1}
                            max={50}
                            step={1}
                        />
                    </Box>

                    <FormControlLabel
                        control={<Switch checked={isActive} onChange={(e) => setIsActive(e.target.checked)} />}
                        label={isActive ? "Active (Visible to users)" : "Disabled (Hidden)"}
                    />
                </Box>
            </DialogContent>
            <DialogActions>
                <Button onClick={onClose}>Cancel</Button>
                <Button onClick={handleSubmit} variant="contained" disabled={loading}>
                    {loading ? 'Saving...' : (initialData ? 'Update Location' : 'Add Location')}
                </Button>
            </DialogActions>
        </Dialog>
    );
}
