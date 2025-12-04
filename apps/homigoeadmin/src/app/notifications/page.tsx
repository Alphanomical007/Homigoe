'use client';

import React from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import NotificationCenter from '@/components/notifications/NotificationCenter';
import { Box, Typography, Paper, Grid } from '@mui/material';

const NotificationsPage = () => {
    return (
        <ProtectedRoute>
            <DashboardLayout>
                <Box sx={{ p: 3 }}>
                    <Typography variant="h4" gutterBottom>
                        Notifications
                    </Typography>
                    <Grid container spacing={3}>
                        <Grid size={{ xs: 12, md: 8 }}>
                            <NotificationCenter />
                        </Grid>
                        <Grid size={{ xs: 12, md: 4 }}>
                            <Paper sx={{ p: 2, height: '100%' }}>
                                <Typography variant="h6" gutterBottom>
                                    Recent History
                                </Typography>
                                <Typography variant="body2" color="text.secondary">
                                    Notification history will appear here.
                                </Typography>
                            </Paper>
                        </Grid>
                    </Grid>
                </Box>
            </DashboardLayout>
        </ProtectedRoute>
    );
};

export default NotificationsPage;
