'use client';

import React, { useState, useEffect } from 'react';
import {
    Box,
    Typography,
    Button,
    Card,
    CardContent,
    Grid,
    Dialog,
    DialogTitle,
    DialogContent,
    DialogActions,
    TextField,
    IconButton,
    Switch,
    FormControlLabel,
    Chip,
    Stack,
    Alert,
} from '@mui/material';
import {
    Add as AddIcon,
    Delete as DeleteIcon,
    Edit as EditIcon,
    Save as SaveIcon,
} from '@mui/icons-material';
import DashboardLayout from '@/components/layout/DashboardLayout';
import { SERVICE_CATALOG } from '@/data/seed_data';
import { db } from '@/lib/firebase';
import { collection, doc, onSnapshot, addDoc, updateDoc, deleteDoc, serverTimestamp, query, orderBy } from 'firebase/firestore';

interface Promotion {
    id: string;
    title: string;
    subtitle: string;
    imageUrl: string;
    targetScreen: string; // e.g., 'service:cleaning' or 'referral'
    actionType?: string;
    actionUrl?: string;
    backgroundColor: string; // Hex code
    displayOrder: number;
    startDate: unknown;
    endDate: unknown;
    isActive: boolean;
}

const CANONICAL_CATEGORY_IDS = new Set<string>(
    SERVICE_CATALOG.map((category) => category.id),
);

const CATEGORY_ALIASES: Record<string, string> = {
    'appliance-repair': 'appliance',
    appliance_repair: 'appliance',
    ac_repair: 'appliance',
    electrical: 'electrician',
    plumbing: 'plumber',
    salon_at_home: 'beauty',
    beauty_salon: 'beauty',
    dry_cleaning: 'laundry',
    packers_movers: 'moving',
    car_wash: 'auto-care',
    food: 'food-delivery',
    takeaway: 'food-delivery',
    insta_grocery: 'grocery',
    pharmacy: 'medicine',
    hotel_booking: 'travel',
    taxi: 'mobility',
    movie_tickets: 'entertainment',
};

function normalizeCategoryId(value: string): string {
    const normalized = value.trim().toLowerCase().replace(/\s+/g, '_');
    if (CANONICAL_CATEGORY_IDS.has(normalized)) {
        return normalized;
    }
    const alias = CATEGORY_ALIASES[normalized];
    return alias && CANONICAL_CATEGORY_IDS.has(alias) ? alias : normalized;
}

export default function MarketingPage() {
    const [promotions, setPromotions] = useState<Promotion[]>([]);
    const [loading, setLoading] = useState(true);
    const [openDialog, setOpenDialog] = useState(false);
    const [editingPromo, setEditingPromo] = useState<Promotion | null>(null);

    // Form State
    const [title, setTitle] = useState('');
    const [subtitle, setSubtitle] = useState('');
    const [imageUrl, setImageUrl] = useState('');
    const [targetScreen, setTargetScreen] = useState('');
    const [backgroundColor, setBackgroundColor] = useState('#202020');
    const [displayOrder, setDisplayOrder] = useState('0');
    const [isActive, setIsActive] = useState(true);

    useEffect(() => {
        if (!db) return;
        const q = query(collection(db, 'promotions'), orderBy('displayOrder', 'asc'));
        const unsub = onSnapshot(q, (snapshot) => {
            const data = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() } as Promotion));
            setPromotions(data);
            setLoading(false);
        }, (snapshotError) => {
            console.error('Error fetching promotions:', snapshotError);
            setLoading(false);
        });
        return () => unsub();
    }, []);

    const handleOpenDialog = (promo?: Promotion) => {
        if (promo) {
            setEditingPromo(promo);
            setTitle(promo.title);
            setSubtitle(promo.subtitle);
            setImageUrl(promo.imageUrl);
            const resolvedTarget = promo.targetScreen || (promo.actionType && promo.actionUrl
                ? `${promo.actionType}:${promo.actionUrl}`
                : '');
            setTargetScreen(resolvedTarget);
            setBackgroundColor(promo.backgroundColor || '#202020');
            setDisplayOrder(promo.displayOrder.toString());
            setIsActive(promo.isActive);
        } else {
            setEditingPromo(null);
            setTitle('');
            setSubtitle('');
            setImageUrl('');
            setTargetScreen('');
            setBackgroundColor('#202020');
            setDisplayOrder('0');
            setIsActive(true);
        }
        setOpenDialog(true);
    };

    const handleSave = async () => {
        try {
            const rawTarget = targetScreen.trim();
            let actionType = '';
            let actionUrl = '';

            if (rawTarget.includes(':')) {
                const parts = rawTarget.split(':');
                actionType = parts[0]?.trim() ?? '';
                actionUrl = parts.slice(1).join(':').trim();
            } else if (rawTarget.length > 0) {
                const normalizedCategory = normalizeCategoryId(rawTarget);
                if (CANONICAL_CATEGORY_IDS.has(normalizedCategory)) {
                    actionType = 'category';
                    actionUrl = normalizedCategory;
                } else {
                    actionType = 'screen';
                    actionUrl = rawTarget;
                }
            }

            if ((actionType === 'category' || actionType === 'service') && actionUrl) {
                actionUrl = normalizeCategoryId(actionUrl);
            }

            const data = {
                title,
                subtitle,
                imageUrl,
                targetScreen: rawTarget,
                actionType,
                actionUrl,
                backgroundColor,
                displayOrder: Number(displayOrder),
                isActive,
                updatedAt: serverTimestamp(),
                // Simple start/end date logic for now (always active if isActive is true)
                startDate: serverTimestamp(),
                endDate: new Date(Date.now() + 365 * 24 * 60 * 60 * 1000), // 1 year
            };

            if (editingPromo) {
                await updateDoc(doc(db, 'promotions', editingPromo.id), data);
            } else {
                await addDoc(collection(db, 'promotions'), {
                    ...data,
                    createdAt: serverTimestamp(),
                });
            }
            setOpenDialog(false);
        } catch (e) {
            console.error("Error saving promo", e);
            alert("Failed to save promotion");
        }
    };

    const handleDelete = async (id: string) => {
        if (confirm('Are you sure you want to delete this banner?')) {
            await deleteDoc(doc(db, 'promotions', id));
        }
    };

    return (
        <DashboardLayout>
            <Box sx={{ p: 3 }}>
                <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
                    <Box>
                        <Typography variant="h4" fontWeight="bold">Marketing & Promotions</Typography>
                        <Typography variant="body2" color="text.secondary">Manage parallax banners and campaigns</Typography>
                    </Box>
                    <Button
                        variant="contained"
                        startIcon={<AddIcon />}
                        onClick={() => handleOpenDialog()}
                        sx={{ borderRadius: 2 }}
                    >
                        Create Banner
                    </Button>
                </Box>

                <Grid container spacing={3}>
                    {promotions.map((promo) => (
                        <Grid size={{ xs: 12, md: 6, lg: 4 }} key={promo.id}>
                            <Card sx={{
                                borderRadius: 4,
                                overflow: 'hidden',
                                boxShadow: '0 4px 12px rgba(0,0,0,0.08)',
                                transition: 'transform 0.2s',
                                '&:hover': { transform: 'translateY(-4px)' }
                            }}>
                                <Box sx={{
                                    height: 140,
                                    bgcolor: promo.backgroundColor,
                                    position: 'relative',
                                    display: 'flex',
                                    alignItems: 'center',
                                    px: 3
                                }}>
                                    {/* Mock Parallax Preview */}
                                    <Box sx={{ flex: 1, zIndex: 1, color: 'white' }}>
                                        <Typography variant="h6" fontWeight="bold" sx={{ textShadow: '0 2px 4px rgba(0,0,0,0.2)' }}>{promo.title}</Typography>
                                        <Typography variant="body2" sx={{ opacity: 0.9 }}>{promo.subtitle}</Typography>
                                    </Box>
                                    {promo.imageUrl && (
                                        <Box
                                            component="img"
                                            src={promo.imageUrl}
                                            sx={{
                                                width: 80,
                                                height: 80,
                                                objectFit: 'cover',
                                                borderRadius: 2,
                                                boxShadow: '0 4px 8px rgba(0,0,0,0.2)'
                                            }}
                                        />
                                    )}
                                    {/* Status Chip */}
                                    <Chip
                                        label={promo.isActive ? 'Active' : 'Inactive'}
                                        size="small"
                                        color={promo.isActive ? 'success' : 'default'}
                                        sx={{ position: 'absolute', top: 12, right: 12 }}
                                    />
                                </Box>
                                <CardContent sx={{ pb: 1 }}>
                                    <Stack direction="row" spacing={1} sx={{ mt: 1 }}>
                                        <Chip label={`Order: ${promo.displayOrder}`} size="small" variant="outlined" />
                                        <Chip label={promo.targetScreen} size="small" variant="outlined" color="primary" />
                                    </Stack>
                                    <Box sx={{ display: 'flex', justifyContent: 'flex-end', mt: 2 }}>
                                        <IconButton size="small" onClick={() => handleOpenDialog(promo)} color="primary"><EditIcon /></IconButton>
                                        <IconButton size="small" onClick={() => handleDelete(promo.id)} color="error"><DeleteIcon /></IconButton>
                                    </Box>
                                </CardContent>
                            </Card>
                        </Grid>
                    ))}
                    {loading && <Grid size={{ xs: 12 }}><Typography>Loading promotions...</Typography></Grid>}
                    {!loading && promotions.length === 0 && (
                        <Grid size={{ xs: 12 }}>
                            <Alert severity="info">No active promotions. Create one to get started!</Alert>
                        </Grid>
                    )}
                </Grid>

                {/* Edit Dialog */}
                <Dialog open={openDialog} onClose={() => setOpenDialog(false)} maxWidth="sm" fullWidth>
                    <DialogTitle>{editingPromo ? 'Edit Banner' : 'New Banner'}</DialogTitle>
                    <DialogContent>
                        <Stack spacing={3} sx={{ mt: 1 }}>
                            <TextField label="Title" fullWidth value={title} onChange={e => setTitle(e.target.value)} />
                            <TextField label="Subtitle" fullWidth value={subtitle} onChange={e => setSubtitle(e.target.value)} />
                            <TextField label="Image URL" fullWidth value={imageUrl} onChange={e => setImageUrl(e.target.value)} helperText="Use a transparent PNG for best parallax effect" />
                            <TextField label="Hex Background Color" fullWidth value={backgroundColor} onChange={e => setBackgroundColor(e.target.value)} helperText="e.g. #FF5722" />
                            <TextField label="Target Screen (Action)" fullWidth value={targetScreen} onChange={e => setTargetScreen(e.target.value)} helperText="e.g., 'service:cleaning' or 'referral'" />
                            <Typography variant="caption" color="text.secondary">
                                Category IDs: {Array.from(CANONICAL_CATEGORY_IDS).join(', ')}
                            </Typography>
                            <TextField label="Display Order" type="number" fullWidth value={displayOrder} onChange={e => setDisplayOrder(e.target.value)} />
                            <FormControlLabel control={<Switch checked={isActive} onChange={e => setIsActive(e.target.checked)} />} label="Is Active?" />
                        </Stack>
                    </DialogContent>
                    <DialogActions>
                        <Button onClick={() => setOpenDialog(false)}>Cancel</Button>
                        <Button variant="contained" onClick={handleSave} startIcon={<SaveIcon />}>Save</Button>
                    </DialogActions>
                </Dialog>
            </Box>
        </DashboardLayout>
    );
}
