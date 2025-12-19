'use client';

import React from 'react';
import DashboardLayout from '@/components/layout/DashboardLayout';
import DashboardPage from '@/components/DashboardPage';
import ProtectedRoute from '@/components/ProtectedRoute';

export default function Dashboard() {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <DashboardPage />
      </DashboardLayout>
    </ProtectedRoute>
  );
}
