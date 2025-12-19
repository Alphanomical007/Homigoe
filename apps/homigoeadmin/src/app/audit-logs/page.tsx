'use client';

import React, { useEffect, useState } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import { AuditLogService, AuditLog } from '@/services/db/auditLogService';
import { Card, CardContent, Box, Typography, useTheme } from '@mui/material';
import { DataGrid, GridColDef } from '@mui/x-data-grid';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { ParticleCard } from '@/components/react-bits/MagicBento';
import { Security } from '@mui/icons-material';
import { CustomNoRowsOverlay } from '@/components/ui/CustomNoRowsOverlay';
import { CustomLoadingOverlay } from '@/components/ui/CustomLoadingOverlay';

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
                <Box>
                    <Box sx={{ mb: 4 }}>
                        <Typography
                            variant="h4"
                            sx={{
                                fontWeight: 800,
                                background: 'linear-gradient(45deg, #3b82f6 30%, #ec4899 90%)',
                                WebkitBackgroundClip: 'text',
                                WebkitTextFillColor: 'transparent',
                                mb: 1,
                            }}
                        >
                            Audit Logs
                        </Typography>
                        <Typography variant="body1" color="text.secondary">
                            Track sensitive administrative actions and security events.
                        </Typography>
                    </Box>

                    <Box sx={{ mb: 4 }}>
                        <ShadcnCallout
                            title="Security Audit Trail"
                            description="Immutable record of critical system changes."
                            badge="Security"
                            tone="warn"
                            icon={<Security fontSize="small" />}
                        />
                    </Box>

                    <ParticleCard style={{ padding: 0 }}>
                        <Box sx={{ width: '100%', overflowX: 'auto' }}>
                            <DataGrid
                                rows={logs}
                                columns={columns}
                                loading={loading}
                                slots={{
                                    noRowsOverlay: CustomNoRowsOverlay,
                                    loadingOverlay: CustomLoadingOverlay,
                                }}
                                disableRowSelectionOnClick
                                autoHeight
                                sx={{
                                    border: 'none',
                                    '& .MuiDataGrid-cell:focus': { outline: 'none' },
                                }}
                            />
                        </Box>
                    </ParticleCard>
                </Box>
            </DashboardLayout>
        </ProtectedRoute>
    );
};

export default AuditLogsPage;
