'use client';

import React, { useState } from 'react';
import {
    Box,
    Card,
    CardContent,
    Typography,
    TextField,
    Button,
    FormControl,
    InputLabel,
    Select,
    MenuItem,
    Snackbar,
    Alert,
    CircularProgress,
} from '@mui/material';
import { Send as SendIcon } from '@mui/icons-material';
import { NotificationService, NotificationPayload } from '@/services/notificationService';
import { auth } from '@/lib/firebase';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

const NotificationCenter = () => {
    const [loading, setLoading] = useState(false);
    const [formData, setFormData] = useState<NotificationPayload>({
        title: '',
        body: '',
        targetAudience: 'all',
        type: 'general',
    });
    const [snackbar, setSnackbar] = useState<{ open: boolean; message: string; severity: 'success' | 'error' }>({
        open: false,
        message: '',
        severity: 'success',
    });

    const handleChange = (field: keyof NotificationPayload, value: string) => {
        setFormData((prev) => ({ ...prev, [field]: value }));
    };

    const handleSend = async () => {
        if (!formData.title || !formData.body) {
            setSnackbar({ open: true, message: 'Please fill in all fields', severity: 'error' });
            return;
        }

        if (!auth?.currentUser) {
            setSnackbar({ open: true, message: 'You must be logged in to send notifications', severity: 'error' });
            return;
        }

        setLoading(true);
        try {
            await NotificationService.sendNotification(formData);
            setSnackbar({ open: true, message: 'Notification sent successfully!', severity: 'success' });
            setFormData({
                title: '',
                body: '',
                targetAudience: 'all',
                type: 'general',
            });
        } catch (error) {
            console.error(error);
            const errorMessage = error instanceof Error ? error.message : 'Failed to send notification';
            setSnackbar({ open: true, message: errorMessage, severity: 'error' });
        } finally {
            setLoading(false);
        }
    };

    return (
        <Card>
            <CardContent>
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                    <Typography variant="h6">
                        Send Broadcast Notification
                    </Typography>
                    <InfoTooltip label="Push to customers/providers; requires auth and fills from this form." />
                </Box>

                <Box sx={{ mb: 2 }}>
                  <ShadcnCallout
                    title="Reach everyone fast"
                    description="Fill the payload and dispatch via NotificationService; auth required to send."
                    badge={auth?.currentUser ? 'Ready' : 'Login required'}
                    tone={auth?.currentUser ? 'success' : 'warn'}
                  />
                </Box>
                <Box component="form" sx={{ display: 'flex', flexDirection: 'column', gap: 2, mt: 2 }}>
                    <TextField
                        label="Title"
                        value={formData.title}
                        onChange={(e) => handleChange('title', e.target.value)}
                        fullWidth
                        required
                    />
                    <TextField
                        label="Message Body"
                        value={formData.body}
                        onChange={(e) => handleChange('body', e.target.value)}
                        multiline
                        rows={4}
                        fullWidth
                        required
                    />
                    <FormControl fullWidth>
                        <InputLabel>Target Audience</InputLabel>
                        <Select
                            value={formData.targetAudience}
                            label="Target Audience"
                            onChange={(e) => handleChange('targetAudience', e.target.value as NotificationPayload['targetAudience'])}
                        >
                            <MenuItem value="all">All Users</MenuItem>
                            <MenuItem value="customers">Customers Only</MenuItem>
                            <MenuItem value="providers">Providers Only</MenuItem>
                        </Select>
                    </FormControl>
                    <FormControl fullWidth>
                        <InputLabel>Type</InputLabel>
                        <Select
                            value={formData.type}
                            label="Type"
                            onChange={(e) => handleChange('type', e.target.value as NotificationPayload['type'])}
                        >
                            <MenuItem value="general">General</MenuItem>
                            <MenuItem value="promotion">Promotion</MenuItem>
                            <MenuItem value="alert">Alert</MenuItem>
                        </Select>
                    </FormControl>
                    <Button
                        variant="contained"
                        startIcon={loading ? <CircularProgress size={20} color="inherit" /> : <SendIcon />}
                        onClick={handleSend}
                        disabled={loading}
                        sx={{ alignSelf: 'flex-start' }}
                    >
                        {loading ? 'Sending...' : 'Send Notification'}
                    </Button>
                </Box>
            </CardContent>
            <Snackbar
                open={snackbar.open}
                autoHideDuration={6000}
                onClose={() => setSnackbar({ ...snackbar, open: false })}
            >
                <Alert severity={snackbar.severity} onClose={() => setSnackbar({ ...snackbar, open: false })}>
                    {snackbar.message}
                </Alert>
            </Snackbar>
        </Card>
    );
};

export default NotificationCenter;
