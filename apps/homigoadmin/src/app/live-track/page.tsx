'use client';

import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/DashboardLayout';
import LiveTrackPage from '@/components/LiveTrackPage';

export default function LiveTrack() {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <LiveTrackPage />
      </DashboardLayout>
    </ProtectedRoute>
  );
}
