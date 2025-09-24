'use client';

import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/DashboardLayout';
import ProviderDetailsPage from '@/components/ProviderDetailsPage';

export default function ProviderDetails({ params }: { params: { id: string } }) {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <ProviderDetailsPage providerId={params.id} />
      </DashboardLayout>
    </ProtectedRoute>
  );
}