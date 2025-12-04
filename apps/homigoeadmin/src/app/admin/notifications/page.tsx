'use client';

import type { JSX } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import AdminNotificationComposer from '@/components/admin/AdminNotificationComposer';

export default function AdminNotificationsPage(): JSX.Element {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <AdminNotificationComposer />
      </DashboardLayout>
    </ProtectedRoute>
  );
}
