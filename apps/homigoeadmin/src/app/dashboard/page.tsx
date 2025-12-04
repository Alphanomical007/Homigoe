'use client';

import React from 'react';
import DashboardLayout from '@/components/layout/DashboardLayout';
import DashboardPage from '@/components/DashboardPage';

export default function Dashboard() {
  return (
    <DashboardLayout>
      <DashboardPage />
    </DashboardLayout>
  );
}
