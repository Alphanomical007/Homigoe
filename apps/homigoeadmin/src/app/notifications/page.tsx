'use client';

import React from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import NotificationCenter from '@/components/notifications/NotificationCenter';
import { Box, Typography, Grid } from '@mui/material';
import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

const NotificationsPage = () => {
    const containerRef = React.useRef<HTMLDivElement>(null);

    return (
        <ProtectedRoute>
            <DashboardLayout>
                <div ref={containerRef} style={{ position: 'relative', minHeight: '100%' }} className="bento-section">
                    <GlobalSpotlight gridRef={containerRef} />

                    <Box sx={{ mb: 4, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                        <Box>
                            <Typography variant="h4" sx={{ fontWeight: 800, mb: 1, background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
                                Notifications
                            </Typography>
                            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                                <Typography variant="body1" color="text.secondary">
                                    Send and manage push notifications to users.
                                </Typography>
                                <InfoTooltip label="Push notifications are sent via Firebase Cloud Messaging." />
                            </Box>
                        </Box>
                    </Box>

                    <Box sx={{ mb: 3 }}>
                        <ShadcnCallout
                            title="Communication Hub"
                            description="Broadcast messages to Providers or Customers directly."
                            badge="FCM Ready"
                            tone="info"
                        />
                    </Box>

                    <Grid container spacing={3}>
                        <Grid size={{ xs: 12, md: 8 }}>
                            <ParticleCard
                                className="magic-bento-card magic-bento-card--border-glow"
                                enableTilt={false}
                                style={{ borderRadius: 12, borderWidth: 1 }}
                            >
                                <NotificationCenter />
                            </ParticleCard>
                        </Grid>
                        <Grid size={{ xs: 12, md: 4 }}>
                            <ParticleCard
                                className="magic-bento-card magic-bento-card--border-glow"
                                enableTilt={false}
                                style={{ borderRadius: 12, borderWidth: 1, height: '100%' }}
                            >
                                <Box sx={{ p: 2 }}>
                                    <Typography variant="h6" gutterBottom sx={{ fontWeight: 700 }}>
                                        Recent History
                                    </Typography>
                                    <Typography variant="body2" color="text.secondary">
                                        Notification history will appear here.
                                    </Typography>
                                </Box>
                            </ParticleCard>
                        </Grid>
                    </Grid>
                </div>
            </DashboardLayout>
        </ProtectedRoute>
    );
};

export default NotificationsPage;
