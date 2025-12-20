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
} from '@mui/material';
import AddIcon from '@mui/icons-material/Add';
import EditIcon from '@mui/icons-material/Edit';
import DeleteIcon from '@mui/icons-material/Delete';
import { ActionButton } from '../../components/ServicesPage'; // Reusing our hydration-safe button
import AddLocationDialog, { ServiceRule } from '../../components/service-locations/AddLocationDialog';

// Removing local interface ServiceRule as we import it now


export default function ServiceLocationsPage() {
    const [rules, setRules] = useState<ServiceRule[]>([]);
    const [loading, setLoading] = useState(true);
    const [openDialog, setOpenDialog] = useState(false);
    const [editingRule, setEditingRule] = useState<ServiceRule | null>(null);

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
        <Box sx={{ p: 3 }}>
            <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 3 }}>
                <Typography variant="h4" fontWeight="bold">
                    Service Locations
                </Typography>
                <Button
                    variant="contained"
                    startIcon={<AddIcon />}
                    color="primary"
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

            <TableContainer component={Paper} elevation={0} sx={{ border: '1px solid #eee' }}>
                <Table>
                    <TableHead sx={{ bgcolor: '#f5f5f5' }}>
                        <TableRow>
                            <TableCell><strong>Service</strong></TableCell>
                            <TableCell><strong>Location</strong></TableCell>
                            <TableCell><strong>Radius</strong></TableCell>
                            <TableCell><strong>Status</strong></TableCell>
                            <TableCell align="right"><strong>Actions</strong></TableCell>
                        </TableRow>
                    </TableHead>
                    <TableBody>
                        {rules.length === 0 && !loading && (
                            <TableRow>
                                <TableCell colSpan={5} align="center" sx={{ py: 4 }}>
                                    No service location rules found. Add one to control availability.
                                </TableCell>
                            </TableRow>
                        )}
                        {rules.map((rule) => (
                            <TableRow key={rule.id}>
                                <TableCell>{rule.serviceType}</TableCell>
                                <TableCell>{rule.location.name}</TableCell>
                                <TableCell>{rule.location.radiusKm} km</TableCell>
                                <TableCell>
                                    <Chip
                                        label={rule.isActive ? 'Active' : 'Disabled'}
                                        color={rule.isActive ? 'success' : 'default'}
                                        size="small"
                                    />
                                </TableCell>
                                <TableCell align="right">
                                    <div style={{ display: 'flex', justifyContent: 'flex-end' }}>
                                        <ActionButton onClick={() => handleEdit(rule)} color="primary" sx={{ mr: 1 }}>
                                            <EditIcon fontSize="small" />
                                        </ActionButton>
                                        <ActionButton onClick={() => handleDelete(rule.id)} color="error">
                                            <DeleteIcon fontSize="small" />
                                        </ActionButton>
                                    </div>
                                </TableCell>
                            </TableRow>
                        ))}
                    </TableBody>
                </Table>
            </TableContainer>
        </Box>
    );
}
