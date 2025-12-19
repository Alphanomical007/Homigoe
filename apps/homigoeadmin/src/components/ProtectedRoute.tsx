'use client';

import React from 'react';
import { useAuth } from '@/contexts/AuthContext';
import { useRouter } from 'next/navigation';
import { Box, Typography, Alert, Button } from '@mui/material';
import { auth } from '@/lib/firebase';
import Loading from './Loading';

interface ProtectedRouteProps {
  children: React.ReactNode;
}

const ProtectedRoute: React.FC<ProtectedRouteProps> = ({ children }) => {
  const { user, loading, error, isAdmin } = useAuth();
  const router = useRouter();

  React.useEffect(() => {
    if (!loading && !user && !error) {
      // Check for user in local storage to prevent flicker if possible,
      // but strictly rely on AuthContext state
      router.push('/login');
    }
  }, [user, loading, error, router]);

  // Show loading spinner while authentication is being determined
  if (loading) {
    return <Loading message="Authenticating..." />;
  }

  // Show error if authentication failed
  if (error) {
    return (
      <Box
        display="flex"
        justifyContent="center"
        alignItems="center"
        minHeight="100vh"
        p={3}
      >
        <Alert severity="error" sx={{ maxWidth: 400 }}>
          <Typography variant="body2">
            Authentication Error: {error}
          </Typography>
          <Button
            variant="outlined"
            color="error"
            size="small"
            onClick={async () => {
              await auth.signOut();
              window.location.href = '/login';
            }}
            sx={{ mt: 2 }}
          >
            Back to Login
          </Button>
        </Alert>
      </Box>
    );
  }

  // Redirect to login if no user (this should be handled by the useEffect, but as a fallback)
  if (!user) {
    return null;
  }

  if (!isAdmin) {
    return (
      <Box
        display="flex"
        justifyContent="center"
        alignItems="center"
        minHeight="100vh"
        p={3}
      >
        <Alert severity="warning" sx={{ maxWidth: 420 }}>
          <Typography variant="body1" fontWeight={600} gutterBottom>
            Admin access required
          </Typography>
          <Typography variant="body2">
            Your account is authenticated but doesn&rsquo;t have administrator privileges. Please contact support to request access.
          </Typography>
        </Alert>
      </Box>
    );
  }

  // Render protected content
  return <>{children}</>;
};

export default ProtectedRoute;