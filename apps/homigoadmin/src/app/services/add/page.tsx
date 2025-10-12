'use client';

import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import AddServiceForm from '@/components/services/AddServiceForm';

export default function AddService() {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <AddServiceForm />
      </DashboardLayout>
    </ProtectedRoute>
  );
}
