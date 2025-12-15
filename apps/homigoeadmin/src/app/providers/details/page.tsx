'use client';

import React, { Suspense } from 'react';
import { useSearchParams } from 'next/navigation';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import ProviderDetailsPage from '@/components/ProviderDetailsPage';
import { Box, CircularProgress } from '@mui/material';

function ProviderDetailsContent() {
    const searchParams = useSearchParams();
    const providerId = searchParams.get('id');

    if (!providerId) {
        return (
            <Box sx={{ p: 3 }}>
                Provider ID is missing.
            </Box>
        );
    }

    return <ProviderDetailsPage providerId={providerId} />;
}

export default function ProviderDetails() {
    return (
        <ProtectedRoute>
            <DashboardLayout>
                <Suspense fallback={
                    <Box sx={{ display: 'flex', justifyContent: 'center', p: 5 }}>
                        <CircularProgress />
                    </Box>
                }>
                    <ProviderDetailsContent />
                </Suspense>
            </DashboardLayout>
        </ProtectedRoute>
    );
}
