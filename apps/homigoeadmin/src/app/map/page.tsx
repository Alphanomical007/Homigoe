'use client';

import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import MapPage from '@/components/MapPage';

export default function Map() {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <MapPage />
      </DashboardLayout>
    </ProtectedRoute>
  );
}