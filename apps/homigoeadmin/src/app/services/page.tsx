'use client';

import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import ServicesPage from '@/components/ServicesPage';

export default function Services() {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <ServicesPage />
      </DashboardLayout>
    </ProtectedRoute>
  );
}