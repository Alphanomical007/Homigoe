'use client';

import React, { useState } from 'react';
import {
  Box,
  TextField,
  Button,
  Typography,
  Alert,
  Card,
  CardContent,
  InputAdornment,
  IconButton,
  CircularProgress,
} from '@mui/material';
import {
  Visibility,
  VisibilityOff,
  Email as EmailIcon,
  Lock as LockIcon,
} from '@mui/icons-material';
import { signInWithEmailAndPassword } from 'firebase/auth';
import { auth } from '@/lib/firebase';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/contexts/AuthContext';
import { FirebaseError } from 'firebase/app';
import GridScan from '@/components/react-bits/GridScan';

const LoginPage: React.FC = () => {
  const usingEmulator = process.env.NEXT_PUBLIC_USE_FIREBASE_EMULATOR === 'true';
  const seededAdminEmail = process.env.NEXT_PUBLIC_SEEDED_ADMIN_EMAIL || 'admin@homigo.com';
  const seededAdminPassword = process.env.NEXT_PUBLIC_SEEDED_ADMIN_PASSWORD || 'Admin123!';

  const [email, setEmail] = useState(usingEmulator ? seededAdminEmail : '');
  const [password, setPassword] = useState(usingEmulator ? seededAdminPassword : '');
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const router = useRouter();
  const { user } = useAuth();

  // Redirect if already authenticated
  React.useEffect(() => {
    if (user) {
      router.push('/dashboard');
    }
  }, [user, router]);

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    // Basic validation
    if (!email.trim() || !password.trim()) {
      setError('Please enter both email and password');
      setLoading(false);
      return;
    }

    if (!email.includes('@')) {
      setError('Please enter a valid email address');
      setLoading(false);
      return;
    }

    try {
      if (!auth) {
        throw new Error('Authentication is not configured. Please set Firebase credentials.');
      }

      await signInWithEmailAndPassword(auth, email, password);
      router.push('/dashboard');
    } catch (err: unknown) {
      console.error('Login error:', err);

      // Handle specific Firebase error codes
      let errorMessage = 'Login failed. Please try again.';

      if (err instanceof FirebaseError) {
        switch (err.code) {
          case 'auth/invalid-email':
            errorMessage = 'Invalid email address.';
            break;
          case 'auth/user-disabled':
            errorMessage = 'This account has been disabled.';
            break;
          case 'auth/user-not-found':
            errorMessage = usingEmulator
              ? `Admin account not found. Run "node firebase/create-auth-users.js" and sign in with ${seededAdminEmail}.`
              : 'No account found with this email.';
            break;
          case 'auth/wrong-password':
            errorMessage = 'Incorrect password.';
            break;
          case 'auth/too-many-requests':
            errorMessage = 'Too many failed attempts. Please try again later.';
            break;
          default:
            errorMessage = err.message || 'An unexpected error occurred.';
        }
      } else if (typeof err === 'object' && err !== null) {
        const possibleMessage = (err as { message?: unknown }).message;
        if (typeof possibleMessage === 'string' && possibleMessage.trim().length > 0) {
          errorMessage = possibleMessage;
        }
      }

      setError(errorMessage);
    } finally {
      setLoading(false);
    }
  };

  if (user) {
    return null; // Don't render login form if user is authenticated
  }

  return (
    <GridScan
      gridScale={0.11}
      lineThickness={1.25}
      lineJitter={0.22}
      linesColor="#2d114b"
      scanColor="#7ee8fa"
      scanOpacity={0.55}
      scanGlow={0.85}
      chromaticAberration={0.003}
      noiseIntensity={0.02}
      bloomIntensity={0.45}
      className="admin-login-grid"
    >
      <Box
        sx={{
          minHeight: '100vh',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          px: { xs: 2, sm: 4, md: 6 },
          py: { xs: 6, md: 8 },
        }}
      >
        <Box sx={{ width: '100%', maxWidth: 520, position: 'relative' }}>
          <Box
            sx={{
              position: 'absolute',
              inset: 'auto -15% -20% -15%',
              height: 280,
              background: 'radial-gradient(circle at 35% 20%, rgba(126, 232, 250, 0.45), transparent 55%)',
              filter: 'blur(55px)',
              opacity: 0.9,
              zIndex: 0,
            }}
          />

          <Card
            sx={{
              position: 'relative',
              maxWidth: 520,
              width: '100%',
              borderRadius: 4,
              border: '1px solid rgba(255, 255, 255, 0.08)',
              background: 'linear-gradient(145deg, rgba(8, 11, 32, 0.92), rgba(4, 7, 20, 0.78))',
              boxShadow: '0 40px 80px rgba(2, 4, 24, 0.65)',
              backdropFilter: 'blur(22px)',
              overflow: 'hidden',
            }}
          >
            <CardContent sx={{ p: { xs: 4, md: 5 } }}>
              <Box sx={{ textAlign: 'center', mb: 4 }}>
                <Box
                  sx={{
                    width: 84,
                    height: 84,
                    borderRadius: '32%',
                    background: 'linear-gradient(135deg, #6930c3 0%, #56cfe1 100%)',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    color: '#fff',
                    fontWeight: 700,
                    fontSize: '2.4rem',
                    mx: 'auto',
                    mb: 2.5,
                    boxShadow: '0 12px 30px rgba(105, 48, 195, 0.45)',
                  }}
                >
                  H
                </Box>
                <Typography
                  variant="overline"
                  sx={{
                    letterSpacing: '0.35em',
                    color: 'rgba(255, 255, 255, 0.6)',
                    fontSize: '0.75rem',
                  }}
                >
                  CONTROL ROOM
                </Typography>
                <Typography
                  variant="h4"
                  sx={{
                    mt: 1,
                    fontWeight: 700,
                    background: 'linear-gradient(120deg, #fdfbfb 0%, #bebaff 60%, #94bbe9 100%)',
                    WebkitBackgroundClip: 'text',
                    color: 'transparent',
                  }}
                >
                  Homigoe Admin
                </Typography>
                <Typography sx={{ color: 'rgba(235, 237, 255, 0.72)' }}>
                  Authenticate to orchestrate experiences, providers, and live ops.
                </Typography>
              </Box>

              {usingEmulator && !error && (
                <Alert
                  severity="info"
                  sx={{
                    mb: 3,
                    borderRadius: 2,
                    border: '1px solid rgba(126, 232, 250, 0.3)',
                    backgroundColor: 'rgba(5, 9, 28, 0.8)',
                    color: '#d0f5ff',
                  }}
                >
                  Emulator credentials: <strong>{seededAdminEmail}</strong> / <strong>{seededAdminPassword}</strong>. Ensure you run <code>node firebase/create-auth-users.js</code> when reseeding.
                </Alert>
              )}

              {error && (
                <Alert
                  severity="error"
                  sx={{
                    mb: 3,
                    borderRadius: 2,
                    border: '1px solid rgba(255, 138, 128, 0.35)',
                    backgroundColor: 'rgba(32, 6, 12, 0.8)',
                  }}
                >
                  {error}
                </Alert>
              )}

              <Box component="form" onSubmit={handleSubmit} noValidate>
                <TextField
                  fullWidth
                  label="Email address"
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  required
                  autoComplete="email"
                  autoFocus
                  sx={{ mb: 2.5 }}
                  InputProps={{
                    startAdornment: (
                      <InputAdornment position="start">
                        <EmailIcon sx={{ color: 'rgba(255, 255, 255, 0.65)' }} />
                      </InputAdornment>
                    ),
                    sx: {
                      color: '#fff',
                      '& .MuiOutlinedInput-notchedOutline': {
                        borderColor: 'rgba(255, 255, 255, 0.2)',
                      },
                      '&:hover .MuiOutlinedInput-notchedOutline': {
                        borderColor: 'rgba(126, 232, 250, 0.65)',
                      },
                      '&.Mui-focused .MuiOutlinedInput-notchedOutline': {
                        borderColor: '#7ee8fa',
                      },
                    },
                  }}
                  InputLabelProps={{
                    sx: {
                      color: 'rgba(255, 255, 255, 0.7)',
                      '&.Mui-focused': {
                        color: '#fafbff',
                      },
                    },
                  }}
                />

                <TextField
                  fullWidth
                  label="Password"
                  type={showPassword ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  required
                  autoComplete="current-password"
                  sx={{ mb: 3 }}
                  InputProps={{
                    startAdornment: (
                      <InputAdornment position="start">
                        <LockIcon sx={{ color: 'rgba(255, 255, 255, 0.65)' }} />
                      </InputAdornment>
                    ),
                    endAdornment: (
                      <InputAdornment position="end">
                        <IconButton
                          aria-label="toggle password visibility"
                          onClick={() => setShowPassword(!showPassword)}
                          edge="end"
                          sx={{ color: '#fff' }}
                        >
                          {showPassword ? <VisibilityOff /> : <Visibility />}
                        </IconButton>
                      </InputAdornment>
                    ),
                    sx: {
                      color: '#fff',
                      '& .MuiOutlinedInput-notchedOutline': {
                        borderColor: 'rgba(255, 255, 255, 0.2)',
                      },
                      '&:hover .MuiOutlinedInput-notchedOutline': {
                        borderColor: 'rgba(126, 232, 250, 0.65)',
                      },
                      '&.Mui-focused .MuiOutlinedInput-notchedOutline': {
                        borderColor: '#7ee8fa',
                      },
                    },
                  }}
                  InputLabelProps={{
                    sx: {
                      color: 'rgba(255, 255, 255, 0.7)',
                      '&.Mui-focused': {
                        color: '#fafbff',
                      },
                    },
                  }}
                />

                <Button
                  fullWidth
                  type="submit"
                  variant="contained"
                  size="large"
                  disabled={loading}
                  sx={{
                    py: 1.5,
                    fontSize: '1rem',
                    borderRadius: 3,
                    fontWeight: 600,
                    letterSpacing: '0.04em',
                    background: 'linear-gradient(120deg, #6930c3 0%, #56cfe1 100%)',
                    boxShadow: '0 18px 35px rgba(86, 207, 225, 0.35)',
                    '&:hover': {
                      background: 'linear-gradient(120deg, #4c1d95 0%, #48bfe3 100%)',
                    },
                  }}
                >
                  {loading ? <CircularProgress size={24} color="inherit" /> : 'Sign In'}
                </Button>
              </Box>

              <Typography
                variant="caption"
                sx={{
                  display: 'block',
                  textAlign: 'center',
                  mt: 4,
                  color: 'rgba(226, 229, 255, 0.54)',
                }}
              >
                © 2025 Homigoe. All rights reserved.
              </Typography>
            </CardContent>
          </Card>
        </Box>
      </Box>
    </GridScan>
  );
};

export default LoginPage;