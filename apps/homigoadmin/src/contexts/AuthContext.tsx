'use client';

import React, { createContext, useContext, useEffect, useState } from 'react';
import { User, signOut } from 'firebase/auth';
import { FirebaseError } from 'firebase/app';
import { auth, checkDemoMode, isFirebaseConfigured } from '@/lib/firebase';
import { onAuthStateChanged } from 'firebase/auth';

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
        console.log('[AuthContext] Initializing auth...');
        console.log('[AuthContext] Demo mode check:', checkDemoMode());
        console.log('[AuthContext] Firebase configured:', isFirebaseConfigured());
        
        if (checkDemoMode() || !isFirebaseConfigured()) {
          // Demo mode - no Firebase configured
          console.log('🚀 Running in demo mode');
          setIsDemo(true);
          setUser({ 
            email: 'demo@homigo.com',
            uid: 'demo-user-id',
            emailVerified: true,
            displayName: 'Demo Admin',
          } as User);
          setToken('demo-token');
          setIsAdmin(true);
          setLoading(false);
          setError(null);
          console.log('[AuthContext] ✅ Demo mode initialized, loading set to FALSE');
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

                console.log('[AuthContext] Token claims:', {
                  admin: tokenResult.claims?.admin,
                  role: tokenResult.claims?.role,
                  email: firebaseUser.email
                });

                if (!hasAdminClaim) {
                  await signOut(firebaseAuth);
                  setUser(null);
                  setToken(null);
                  setIsAdmin(false);
                  setError('Admin privileges required. Please ensure you have run the setup script (setup-admin.bat or setup-admin.ps1) and logged in with admin@homigo.com');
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