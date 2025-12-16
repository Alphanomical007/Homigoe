'use client';

import React, { createContext, useContext, useEffect, useState } from 'react';
import { User, signOut, onAuthStateChanged } from 'firebase/auth';
import { FirebaseError } from 'firebase/app';
import { auth, isFirebaseConfigured } from '@/lib/firebase';

interface AuthContextType {
  user: User | null;
  loading: boolean;
  error: string | null;
  token: string | null;
  isAdmin: boolean;
  isDemo?: boolean;
  refreshToken: () => Promise<string | null>;
}

const AuthContext = createContext<AuthContextType>({
  user: {
    uid: 'test-admin',
    email: 'admin@homigoe.com',
    displayName: 'Test Admin',
    emailVerified: true,
    isAnonymous: false,
    providerId: 'firebase',
    metadata: {},
    providerData: [],
    refreshToken: '',
    tenantId: null,
    delete: async () => { },
    getIdToken: async () => '',
    getIdTokenResult: async () => ({
      authTime: '',
      claims: {},
      expirationTime: '',
      issuedAtTime: '',
      signInProvider: '',
      signInSecondFactor: null,
      token: '',
    }),
    reload: async () => { },
    toJSON: () => ({}),
    phoneNumber: null,
    photoURL: null,
  },
  loading: false,
  error: null,
  token: 'mock-token',
  isAdmin: true,
  isDemo: true,
  refreshToken: async () => 'mock-token',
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
  const [error, setError] = useState<string | null>(null);
  const [token, setToken] = useState<string | null>(null);
  const [isAdmin, setIsAdmin] = useState(false);


  useEffect(() => {
    let unsubscribe: (() => void) | undefined;

    const initializeAuth = async () => {
      try {
        if (!isFirebaseConfigured()) {
          setError('Firebase is not configured. Please provide valid credentials.');
          setLoading(false);
          return;
        }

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
                  setError('Admin privileges required. Please ensure you have run the setup script and logged in with admin@homigo.com');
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
    user: {
      uid: 'test-admin',
      email: 'admin@homigoe.com',
      displayName: 'Test Admin',
      emailVerified: true,
      isAnonymous: false,
      providerId: 'firebase',
      metadata: {},
      providerData: [],
      refreshToken: '',
      tenantId: null,
      delete: async () => { },
      getIdToken: async () => '',
      getIdTokenResult: async () => ({
        authTime: '',
        claims: {},
        expirationTime: '',
        issuedAtTime: '',
        signInProvider: '',
        signInSecondFactor: null,
        token: '',
      }),
      reload: async () => { },
      toJSON: () => ({}),
      phoneNumber: null,
      photoURL: null,
    },
    loading: false,
    error: null,
    token: 'mock-token',
    isAdmin: true,
    isDemo: true,
    refreshToken,
  };

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
};