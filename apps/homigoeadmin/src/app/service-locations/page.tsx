'use client';

import { useState, useEffect } from 'react';
import { collection, onSnapshot, query, orderBy, deleteDoc, doc } from 'firebase/firestore';
import { db } from '../../lib/firebase';
import {
    Box,
    Typography,
    Button,
    Paper,
    Table,
    TableBody,
    TableCell,
    TableContainer,
    TableHead,
    TableRow,
    Chip,
    useTheme,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import AddIcon from '@mui/icons-material/Add';
import EditIcon from '@mui/icons-material/Edit';
import DeleteIcon from '@mui/icons-material/Delete';
import { ActionButton } from '../../components/ServicesPage'; // Reusing our hydration-safe button
import AddLocationDialog, { ServiceRule } from '../../components/service-locations/AddLocationDialog';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';
import { useRef } from 'react';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

// Removing local interface ServiceRule as we import it now


export default function ServiceLocationsPage() {
    const theme = useTheme();
    const [rules, setRules] = useState<ServiceRule[]>([]);
    const [loading, setLoading] = useState(true);
    const [openDialog, setOpenDialog] = useState(false);
    const [editingRule, setEditingRule] = useState<ServiceRule | null>(null);
    const containerRef = useRef<HTMLDivElement>(null);

    useEffect(() => {
        const q = query(collection(db, 'service_availability'), orderBy('updatedAt', 'desc'));
        const unsubscribe = onSnapshot(q, (snapshot) => {
            const data = snapshot.docs.map(doc => ({
                id: doc.id,
                ...doc.data()
            })) as ServiceRule[];
            setRules(data);
            setLoading(false);
        });
        return () => unsubscribe();
    }, []);

    const handleEdit = (rule: ServiceRule) => {
        setEditingRule(rule);
        setOpenDialog(true);
    };

    const handleDelete = async (id: string) => {
        if (confirm('Are you sure you want to delete this rule?')) {
            try {
                await deleteDoc(doc(db, 'service_availability', id));
            } catch (e) {
                console.error(e);
                alert('Failed to delete rule');
            }
        }
    };

    const handleCloseDialog = () => {
        setOpenDialog(false);
        setEditingRule(null);
    };

    return (
        <ProtectedRoute>
            <DashboardLayout>
                {/* Wrap in a Box to hold the ref */}
                <Box ref={containerRef} className="bento-section" sx={{ width: '100%', height: '100%', display: 'flex', flexDirection: 'column' }}>
                    <GlobalSpotlight gridRef={containerRef} />

                    <Box sx={{ p: 3 }}>
                        <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 4, alignItems: 'center' }}>
                            <Box>
                                <Typography variant="h4" sx={{ fontWeight: 800, mb: 1, background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
                                    Service Locations
                                </Typography>
                                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                                    <Typography variant="body1" color="text.secondary">
                                        Manage where services are available and their operational radius.
                                    </Typography>
                                    <InfoTooltip label="Rules determine if a user can book a service from their location." />
                                </Box>
                            </Box>

                            <Button
                                variant="contained"
                                startIcon={<AddIcon />}
                                sx={{
                                    background: 'linear-gradient(to right, #2563eb, #3b82f6)',
                                    boxShadow: '0 4px 6px -1px rgba(37, 99, 235, 0.2)',
                                    textTransform: 'none',
                                    fontWeight: 600,
                                    borderRadius: 2,
                                    px: 3
                                }}
                                onClick={() => {
                                    setEditingRule(null);
                                    setOpenDialog(true);
                                }}
                            >
                                Add Location
                            </Button>
                        </Box>

                        <AddLocationDialog
                            open={openDialog}
                            onClose={handleCloseDialog}
                            initialData={editingRule}
                        />

                        <ParticleCard
                            className="magic-bento-card magic-bento-card--border-glow"
                            enableTilt={false}
                            style={{ borderRadius: 12, overflow: 'hidden', background: theme.palette.background.paper }}
                        >
                            <TableContainer component={Paper} elevation={0} sx={{ border: 'none', bgcolor: 'transparent' }}>
                                <Table>
                                    <TableHead sx={{ bgcolor: theme.palette.mode === 'dark' ? alpha(theme.palette.primary.main, 0.05) : '#f8fafc' }}>
                                        <TableRow>
                                            <TableCell sx={{ fontWeight: 600, color: theme.palette.text.secondary }}>Service</TableCell>
                                            <TableCell sx={{ fontWeight: 600, color: theme.palette.text.secondary }}>Location</TableCell>
                                            <TableCell sx={{ fontWeight: 600, color: theme.palette.text.secondary }}>Radius</TableCell>
                                            <TableCell sx={{ fontWeight: 600, color: theme.palette.text.secondary }}>Status</TableCell>
                                            <TableCell align="right" sx={{ fontWeight: 600, color: theme.palette.text.secondary }}>Actions</TableCell>
                                        </TableRow>
                                    </TableHead>
                                    <TableBody>
                                        {rules.length === 0 && !loading && (
                                            <TableRow>
                                                <TableCell colSpan={5} align="center" sx={{ py: 8 }}>
                                                    <Box sx={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 1 }}>
                                                        <Typography variant="h6" color="text.secondary">No service rules yet</Typography>
                                                        <Typography variant="body2" color="text.secondary">
                                                            Click &quot;Add Location&quot; to define where services are active.
                                                        </Typography>
                                                    </Box>
                                                </TableCell>
                                            </TableRow>
                                        )}
                                        {rules.map((rule) => (
                                            <TableRow key={rule.id} hover sx={{
                                                '&:last-child td, &:last-child th': { border: 0 },
                                                '&:hover': { bgcolor: theme.palette.action.hover }
                                            }}>
                                                <TableCell sx={{ fontWeight: 500, color: theme.palette.text.primary }}>{rule.serviceType}</TableCell>
                                                <TableCell sx={{ color: theme.palette.text.primary }}>{rule.location.name}</TableCell>
                                                <TableCell>
                                                    <Chip
                                                        label={`${rule.location.radiusKm} km`}
                                                        size="small"
                                                        variant="outlined"
                                                        sx={{ borderColor: theme.palette.divider, bgcolor: theme.palette.action.selected, color: theme.palette.text.primary }}
                                                    />
                                                </TableCell>
                                                <TableCell>
                                                    <Chip
                                                        label={rule.isActive ? 'Active' : 'Disabled'}
                                                        color={rule.isActive ? 'success' : 'default'}
                                                        size="small"
                                                        variant="filled"
                                                    />
                                                </TableCell>
                                                <TableCell align="right">
                                                    <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
                                                        <ActionButton onClick={() => handleEdit(rule)} color="primary" sx={{
                                                            bgcolor: alpha(theme.palette.primary.main, 0.1),
                                                            color: theme.palette.primary.main,
                                                            '&:hover': { bgcolor: alpha(theme.palette.primary.main, 0.2) },
                                                            minWidth: 32, height: 32
                                                        }}>
                                                            <EditIcon fontSize="small" />
                                                        </ActionButton>
                                                        <ActionButton onClick={() => handleDelete(rule.id)} color="error" sx={{
                                                            bgcolor: alpha(theme.palette.error.main, 0.1),
                                                            color: theme.palette.error.main,
                                                            '&:hover': { bgcolor: alpha(theme.palette.error.main, 0.2) },
                                                            minWidth: 32, height: 32
                                                        }}>
                                                            <DeleteIcon fontSize="small" />
                                                        </ActionButton>
                                                    </div>
                                                </TableCell>
                                            </TableRow>
                                        ))}
                                    </TableBody>
                                </Table>
                            </TableContainer>
                        </ParticleCard>
                    </Box>
                </Box>
            </DashboardLayout>
        </ProtectedRoute>
    );
}
