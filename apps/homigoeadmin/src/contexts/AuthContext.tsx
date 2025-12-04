'use client';

import React, { createContext, useContext, useEffect, useState } from 'react';
import { User, signOut, onAuthStateChanged } from 'firebase/auth';
import { FirebaseError } from 'firebase/app';
import { auth, checkDemoMode, isFirebaseConfigured } from '@/lib/firebase';

interface AuthContextType {
  user: User | null;
  loading: boolean;
  isDemo: boolean;
  error: string | null;
  token: string | null;
  isAdmin: boolean;
  refreshToken: () => Promise<string | null>;
}

const AuthContext = createContext<AuthContextType>({
  user: null,
  loading: true,
  isDemo: false,
  error: null,
  token: null,
  isAdmin: false,
  refreshToken: async () => null,
});

// Custom hook with error handling
export const useAuth = (): AuthContextType => {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
};

interface AuthProviderProps {
  children: React.ReactNode;
}

export const AuthProvider: React.FC<AuthProviderProps> = ({ children }) => {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const [isDemo, setIsDemo] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [token, setToken] = useState<string | null>(null);
  const [isAdmin, setIsAdmin] = useState(false);

  useEffect(() => {
    let unsubscribe: (() => void) | undefined;

    const initializeAuth = async () => {
      try {
        if (checkDemoMode() || !isFirebaseConfigured()) {
          // Demo mode - no Firebase configured
          setIsDemo(true);

          // Check for stored demo user
          const storedUser = localStorage.getItem('homigoe_user');
          if (storedUser) {
            try {
              const parsedUser = JSON.parse(storedUser);
              setUser(parsedUser);
              setToken('demo-token');
              setIsAdmin(true);
            } catch (e) {
              console.error('Failed to parse stored user', e);
              localStorage.removeItem('homigoe_user');
            }
          } else {
            // Default demo user if none stored? Or just stay logged out?
            // For now, let's keep it consistent with typical auth flows: start logged out.
            // But if the previous code auto-logged in, we might want to replicate that.
            // Let's assume we start logged out in demo mode unless stored.
          }

          setLoading(false);
          setError(null);
          return;
        }

        // Firebase is configured
        setIsDemo(false);

        if (auth) {
          const firebaseAuth = auth;

          unsubscribe = onAuthStateChanged(
            firebaseAuth,
            async (firebaseUser) => {
              if (!firebaseUser) {
                setUser(null);
                setToken(null);
                setIsAdmin(false);
                setLoading(false);
                return;
              }

              setLoading(true);

              try {
                const tokenResult = await firebaseUser.getIdTokenResult(true);
                const hasAdminClaim = Boolean(tokenResult.claims?.admin);

                if (!hasAdminClaim) {
                  await signOut(firebaseAuth);
                  setUser(null);
                  setToken(null);
                  setIsAdmin(false);
                  setError('Admin privileges required. Please ensure you have run the setup script and logged in with admin@homigoe.com');
                  setLoading(false);
                  return;
                }

                setUser(firebaseUser);
                setToken(tokenResult.token);
                setIsAdmin(true);
                setError(null);
              } catch (tokenError) {
                console.error('Error retrieving ID token:', tokenError);
                setError('Failed to validate authentication');
                setUser(null);
                setToken(null);
                setIsAdmin(false);
              } finally {
                setLoading(false);
              }
            },
            (authError) => {
              console.error('Auth state change error:', authError);
              setError('Authentication error occurred');
              setUser(null);
              setToken(null);
              setIsAdmin(false);
              setLoading(false);
            }
          );
        }
      } catch (initError) {
        console.error('Auth initialization error:', initError);
        setError('Failed to initialize authentication');
        setUser(null);
        setToken(null);
        setIsAdmin(false);
        setLoading(false);
      }
    };

    initializeAuth();

    // Cleanup function
    return () => {
      if (unsubscribe) {
        unsubscribe();
      }
    };
  }, []);

  const refreshToken = async (): Promise<string | null> => {
    if (isDemo) {
      return 'demo-token';
    }

    const currentUser = auth?.currentUser;

    if (!currentUser) {
      setToken(null);
      setIsAdmin(false);
      return null;
    }

    try {
      const result = await currentUser.getIdTokenResult(true);
      setToken(result.token);
      setIsAdmin(Boolean(result.claims?.admin));
      return result.token;
    } catch (refreshError) {
      console.error('Failed to refresh token:', refreshError);

      const shouldForceLogout =
        refreshError instanceof FirebaseError &&
        [
          'auth/id-token-expired',
          'auth/id-token-revoked',
          'auth/user-token-expired',
          'auth/user-disabled',
        ].includes(refreshError.code);

      if (shouldForceLogout && auth) {
        await signOut(auth);
        setUser(null);
        setError('Your session expired. Please sign in again.');
      } else {
        setError('Failed to refresh authentication token');
      }

      setToken(null);
      setIsAdmin(false);
      return null;
    }
  };

  const value: AuthContextType = {
    user,
    loading,
    isDemo,
    error,
    token,
    isAdmin,
    refreshToken,
  };

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
};