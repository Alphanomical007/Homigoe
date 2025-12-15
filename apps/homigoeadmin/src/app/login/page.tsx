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
            const possibleMessage = (err as { message?: string }).message;
            errorMessage = possibleMessage || 'An unexpected error occurred.';
        }
      } else if (err && typeof err === 'object' && 'message' in err) {
        errorMessage = String((err as { message: string }).message);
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
        <Box sx={{ width: '100%', maxWidth: 480, position: 'relative' }}>
          {/* Glow behind the card */}
          <Box
            sx={{
              position: 'absolute',
              top: '50%',
              left: '50%',
              transform: 'translate(-50%, -50%)',
              width: '120%',
              height: '120%',
              background: 'conic-gradient(from 180deg at 50% 50%, #2a8af6 0deg, #a853ba 180deg, #e92a67 360deg)',
              filter: 'blur(75px)',
              opacity: 0.15,
              borderRadius: '50%',
              zIndex: -1,
            }}
          />

          <Card
            sx={{
              position: 'relative',
              borderRadius: 4,
              // Glassmorphism
              background: 'rgba(10, 10, 10, 0.4)', // Dark semi-transparent
              backdropFilter: 'blur(20px)',
              WebkitBackdropFilter: 'blur(20px)',
              border: '1px solid rgba(255, 255, 255, 0.08)',
              boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.5)',
              overflow: 'hidden',
            }}
          >
            {/* Inner highlight (border gradient simulation) */}
            <Box
              sx={{
                position: 'absolute',
                inset: 0,
                borderRadius: 4,
                padding: '1px',
                background: 'linear-gradient(135deg, rgba(255,255,255,0.1), rgba(255,255,255,0.02))',
                WebkitMask: 'linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0)',
                WebkitMaskComposite: 'xor',
                maskComposite: 'exclude',
                pointerEvents: 'none',
              }}
            />

            <CardContent sx={{ p: { xs: 4, sm: 5 } }}>
              <Box sx={{ textAlign: 'center', mb: 5 }}>
                <Box
                  sx={{
                    width: 64,
                    height: 64,
                    borderRadius: '24%',
                    background: 'linear-gradient(135deg, #6930c3 0%, #56cfe1 100%)',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    color: '#fff',
                    fontWeight: 800,
                    fontSize: '1.8rem',
                    mx: 'auto',
                    mb: 3,
                    boxShadow: '0 8px 32px rgba(105, 48, 195, 0.3)',
                  }}
                >
                  H
                </Box>
                <Typography
                  variant="h5"
                  sx={{
                    fontWeight: 700,
                    color: '#fff',
                    letterSpacing: '-0.02em',
                    mb: 1,
                  }}
                >
                  Welcome back
                </Typography>
                <Typography sx={{ color: 'rgba(255, 255, 255, 0.5)', fontSize: '0.925rem' }}>
                  Enter your credentials to access the admin panel.
                </Typography>
              </Box>

              {usingEmulator && !error && (
                <Alert
                  severity="info"
                  sx={{
                    mb: 4,
                    borderRadius: 2,
                    border: '1px solid rgba(126, 232, 250, 0.2)',
                    backgroundColor: 'rgba(126, 232, 250, 0.05)',
                    color: '#d0f5ff',
                    '& .MuiAlert-icon': { color: '#7ee8fa' },
                  }}
                >
                  Emulator Credentials: <strong>{seededAdminEmail}</strong> / <strong>{seededAdminPassword}</strong>
                </Alert>
              )}

              {error && (
                <Alert
                  severity="error"
                  onClose={() => setError('')}
                  sx={{
                    mb: 4,
                    borderRadius: 2,
                    border: '1px solid rgba(255, 99, 99, 0.2)',
                    backgroundColor: 'rgba(255, 99, 99, 0.05)',
                    color: '#ffcbcb',
                    '& .MuiAlert-icon': { color: '#ff8a8a' },
                  }}
                >
                  {error}
                </Alert>
              )}

              <Box component="form" onSubmit={handleSubmit} noValidate>
                <Box sx={{ mb: 2.5 }}>
                  <Typography
                    component="label"
                    htmlFor="email-input"
                    sx={{
                      display: 'block',
                      mb: 1,
                      fontSize: '0.875rem',
                      fontWeight: 500,
                      color: 'rgba(255, 255, 255, 0.7)',
                    }}
                  >
                    Email
                  </Typography>
                  <TextField
                    id="email-input"
                    fullWidth
                    // label removed in favor of custom label above for cleaner look
                    placeholder="name@example.com"
                    type="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    required
                    autoComplete="email"
                    autoFocus
                    InputProps={{
                      startAdornment: (
                        <InputAdornment position="start">
                          <EmailIcon sx={{ color: 'rgba(255, 255, 255, 0.4)', fontSize: 20 }} />
                        </InputAdornment>
                      ),
                      sx: {
                        color: '#fff',
                        fontSize: '0.95rem',
                        backgroundColor: 'rgba(255, 255, 255, 0.03)',
                        borderRadius: 2,
                        transition: 'all 0.2s ease',
                        '& fieldset': {
                          borderColor: 'rgba(255, 255, 255, 0.1)',
                          borderWidth: '1px',
                        },
                        '&:hover': {
                          backgroundColor: 'rgba(255, 255, 255, 0.05)',
                          '& fieldset': {
                            borderColor: 'rgba(255, 255, 255, 0.2)',
                          },
                        },
                        '&.Mui-focused': {
                          backgroundColor: 'rgba(255, 255, 255, 0.05)',
                          '& fieldset': {
                            borderColor: '#7ee8fa',
                            boxShadow: '0 0 0 4px rgba(126, 232, 250, 0.1)',
                          },
                        },
                      },
                    }}
                    hiddenLabel
                  />
                </Box>

                <Box sx={{ mb: 4 }}>
                  <Typography
                    component="label"
                    htmlFor="password-input"
                    sx={{
                      display: 'block',
                      mb: 1,
                      fontSize: '0.875rem',
                      fontWeight: 500,
                      color: 'rgba(255, 255, 255, 0.7)',
                    }}
                  >
                    Password
                  </Typography>
                  <TextField
                    id="password-input"
                    fullWidth
                    placeholder="••••••••"
                    type={showPassword ? 'text' : 'password'}
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    required
                    autoComplete="current-password"
                    InputProps={{
                      startAdornment: (
                        <InputAdornment position="start">
                          <LockIcon sx={{ color: 'rgba(255, 255, 255, 0.4)', fontSize: 20 }} />
                        </InputAdornment>
                      ),
                      endAdornment: (
                        <InputAdornment position="end">
                          <IconButton
                            aria-label="toggle password visibility"
                            onClick={() => setShowPassword(!showPassword)}
                            edge="end"
                            sx={{ color: 'rgba(255, 255, 255, 0.4)', mr: -0.5 }}
                          >
                            {showPassword ? <VisibilityOff fontSize="small" /> : <Visibility fontSize="small" />}
                          </IconButton>
                        </InputAdornment>
                      ),
                      sx: {
                        color: '#fff',
                        fontSize: '0.95rem',
                        backgroundColor: 'rgba(255, 255, 255, 0.03)',
                        borderRadius: 2,
                        transition: 'all 0.2s ease',
                        '& fieldset': {
                          borderColor: 'rgba(255, 255, 255, 0.1)',
                          borderWidth: '1px',
                        },
                        '&:hover': {
                          backgroundColor: 'rgba(255, 255, 255, 0.05)',
                          '& fieldset': {
                            borderColor: 'rgba(255, 255, 255, 0.2)',
                          },
                        },
                        '&.Mui-focused': {
                          backgroundColor: 'rgba(255, 255, 255, 0.05)',
                          '& fieldset': {
                            borderColor: '#7ee8fa',
                            boxShadow: '0 0 0 4px rgba(126, 232, 250, 0.1)',
                          },
                        },
                      },
                    }}
                    hiddenLabel
                  />
                </Box>

                <Button
                  fullWidth
                  type="submit"
                  variant="contained"
                  size="large"
                  disabled={loading}
                  sx={{
                    py: 1.75,
                    fontSize: '0.95rem',
                    borderRadius: 2.5,
                    fontWeight: 600,
                    textTransform: 'none',
                    letterSpacing: '0.02em',
                    background: '#fff',
                    color: '#000',
                    boxShadow: '0 4px 12px rgba(255, 255, 255, 0.2)',
                    '&:hover': {
                      background: '#f0f0f0',
                      boxShadow: '0 6px 16px rgba(255, 255, 255, 0.3)',
                    },
                    '&.Mui-disabled': {
                      background: 'rgba(255, 255, 255, 0.12)',
                      color: 'rgba(255, 255, 255, 0.3)',
                    },
                  }}
                >
                  {loading ? <CircularProgress size={24} color="inherit" /> : 'Sign In'}
                </Button>
              </Box>

              <Box sx={{ mt: 4, textAlign: 'center' }}>
                <Typography
                  variant="caption"
                  sx={{
                    color: 'rgba(255, 255, 255, 0.4)',
                    fontSize: '0.75rem',
                  }}
                >
                  Protected by Homigoe Security
                </Typography>
              </Box>
            </CardContent>
          </Card>
        </Box>
      </Box>
    </GridScan>
  );
};

export default LoginPage;