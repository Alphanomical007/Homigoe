'use client';

import { useEffect } from 'react';
import { useRouter } from 'next/navigation';
import ProtectedRoute from '@/components/ProtectedRoute';

export default function Home() {
  const router = useRouter();

  useEffect(() => {
    // Redirect to the new dashboard page
    router.push('/dashboard');
  }, [router]);

  return (
    <ProtectedRoute>
      <div style={{ 
        display: 'flex', 
        justifyContent: 'center', 
        alignItems: 'center', 
        height: '100vh',
        fontFamily: 'Inter, system-ui, sans-serif'
      }}>
        <p>Redirecting to dashboard...</p>
      </div>
    </ProtectedRoute>
  );
}
