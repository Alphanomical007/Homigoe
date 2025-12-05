'use client';

import React, { useEffect, useState } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import { AuditLogService, AuditLog } from '@/services/db/auditLogService';
import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';
import { Box, Typography, Chip, useTheme } from '@mui/material';
import { DataGrid, GridColDef } from '@mui/x-data-grid';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';
import { Security } from '@mui/icons-material';

const AuditLogsPage = () => {
    const theme = useTheme();
    const [logs, setLogs] = useState<AuditLog[]>([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        const fetchLogs = async () => {
            setLoading(true);
            const data = await AuditLogService.getLogs(100);
            setLogs(data);
            setLoading(false);
        };
        fetchLogs();
    }, []);

    const columns: GridColDef[] = [
        {
            field: 'action', headerName: 'Action', width: 220, renderCell: (params) => (
                <Typography variant="body2" fontWeight={600}>{params.value}</Typography>
            )
        },
        { field: 'adminEmail', headerName: 'Admin', width: 250 },
        { field: 'targetId', headerName: 'Target ID', width: 150 },
        {
            field: 'details',
            headerName: 'Details',
            width: 300,
            renderCell: (params) => (
                <Typography variant="caption" color="text.secondary" title={JSON.stringify(params.value)}>
                    {params.value ? JSON.stringify(params.value) : '-'}
                </Typography>
            )
        },
        {
            field: 'timestamp',
            headerName: 'Time',
            width: 200,
            valueFormatter: (params) => {
                if (!params) return '';
                return new Date(params).toLocaleString();
            },
        },
    ];

    return (
        <ProtectedRoute>
            <DashboardLayout>
                <Box sx={{ position: 'relative', minHeight: '100%' }}>
                    <GlobalSpotlight glowColor={theme.palette.mode === 'dark' ? '#3b82f6' : '#60a5fa'} />

                    <Box sx={{ position: 'relative', zIndex: 1 }}>
                        <ParticleCard style={{ padding: '16px', marginBottom: '24px' }}>
                            <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                                <Box>
                                    <Typography variant="h5" sx={{ fontWeight: 'bold', mb: 0.5 }}>Audit Logs</Typography>
                                    <Typography variant="body2" color="text.secondary">Track sensitive administrative actions</Typography>
                                </Box>
                            </Box>
                        </ParticleCard>

                        <Box sx={{ mb: 2 }}>
                            <ShadcnCallout
                                title="Security Audit Trail"
                                description="Immutable record of critical system changes."
                                badge="Security"
                                tone="warn"
                                icon={<Security fontSize="small" />}
                            />
                        </Box>

                        <ParticleCard style={{ padding: 0 }}>
                            <Box sx={{ height: 600, width: '100%' }}>
                                <DataGrid
                                    rows={logs}
                                    columns={columns}
                                    loading={loading}
                                    disableRowSelectionOnClick
                                    sx={{ border: 'none' }}
                                />
                            </Box>
                        </ParticleCard>
                    </Box>
                </Box>
            </DashboardLayout>
        </ProtectedRoute>
    );
};

export default AuditLogsPage;
