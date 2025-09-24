'use client';

import React, { createContext, useContext, useEffect, useState } from 'react';
import { User } from 'firebase/auth';
import { auth, checkDemoMode, isFirebaseConfigured } from '@/lib/firebase';
import { onAuthStateChanged } from 'firebase/auth';

interface AuthContextType {
  user: User | null;
  loading: boolean;
  isDemo: boolean;
  error: string | null;
}

const AuthContext = createContext<AuthContextType>({
  user: null,
  loading: true,
  isDemo: false,
  error: null,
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

  useEffect(() => {
    let unsubscribe: (() => void) | undefined;

    const initializeAuth = async () => {
      try {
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
          setLoading(false);
          setError(null);
          return;
        }

        // Firebase is configured
        setIsDemo(false);
        
        if (auth) {
          unsubscribe = onAuthStateChanged(
            auth,
            (user) => {
              setUser(user);
              setLoading(false);
              setError(null);
            },
            (authError) => {
              console.error('Auth state change error:', authError);
              setError('Authentication error occurred');
              setLoading(false);
            }
          );
        }
      } catch (initError) {
        console.error('Auth initialization error:', initError);
        setError('Failed to initialize authentication');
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

  const value: AuthContextType = {
    user,
    loading,
    isDemo,
    error,
  };

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
};