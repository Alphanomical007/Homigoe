'use client';

import React from 'react';
import { AuthProvider } from '@/contexts/AuthContext';
import ErrorBoundary from '@/components/ErrorBoundary';
import { ThemeModeProvider } from '@/contexts/ThemeContext';
import { SmoothScrollProvider } from '@/components/experience/SmoothScrollProvider';

interface AppProvidersProps {
  children: React.ReactNode;
}

export default function AppProviders({ children }: AppProvidersProps) {
  return (
    <ErrorBoundary>
      <ThemeModeProvider>
        <AuthProvider>
          <SmoothScrollProvider>{children}</SmoothScrollProvider>
        </AuthProvider>
      </ThemeModeProvider>
    </ErrorBoundary>
  );
}
