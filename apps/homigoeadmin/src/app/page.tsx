'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/contexts/AuthContext';
import { Box, Typography } from '@mui/material';

export default function Home() {
  const router = useRouter();
  const { user, loading } = useAuth();

  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
    // Safety timeout: If loading takes more than 3 seconds, force redirect based on current user state
    const timeout = setTimeout(() => {
      if (loading) {
        console.warn('Auth loading timed out in root page, forcing redirect');
        if (user) router.replace('/dashboard');
        else router.replace('/login');
      }
    }, 3000);

    if (!loading) {
      if (user) {
        router.replace('/dashboard');
      } else {
        router.replace('/login');
      }
    }

    return () => clearTimeout(timeout);
  }, [user, loading, router]);

  // Prevent hydration mismatch by only rendering after mount
  if (!mounted) return null;

  return (
    <Box sx={{
      display: 'flex',
      justifyContent: 'center',
      alignItems: 'center',
      height: '100vh',
      fontFamily: 'system-ui, -apple-system, "Segoe UI", sans-serif',
      background: '#050915',
      flexDirection: 'column',
      gap: '16px'
    }}>
      <Box sx={{
        width: '40px',
        height: '40px',
        border: '3px solid rgba(126, 232, 250, 0.1)',
        borderTop: '3px solid #7ee8fa',
        borderRadius: '50%',
        animation: 'spin 1s linear infinite',
      }} />
      <style jsx>{`
        @keyframes spin {
          0% { transform: rotate(0deg); }
          100% { transform: rotate(360deg); }
        }
      `}</style>
      <Typography sx={{ color: '#7ee8fa', fontSize: '14px', letterSpacing: '0.05em' }}>INITIALIZING...</Typography>
    </Box>
  );
}
