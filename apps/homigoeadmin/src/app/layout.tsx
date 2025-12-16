'use client';

import React from 'react';
import { AuthProvider } from '@/contexts/AuthContext';
import ErrorBoundary from '@/components/ErrorBoundary';
import { ThemeModeProvider } from '@/contexts/ThemeContext';
import { SmoothScrollProvider } from '@/components/experience/SmoothScrollProvider';
import "./globals.css";

interface RootLayoutProps {
  children: React.ReactNode;
}

export default function RootLayout({ children }: RootLayoutProps) {
  return (
    <html lang="en" suppressHydrationWarning>
      <head>
        <meta charSet="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>Homigoe Admin Dashboard</title>
        <meta name="description" content="Admin dashboard for Homigoe platform" />
      </head>
      <body suppressHydrationWarning>
        <ErrorBoundary>
          <ThemeModeProvider>
            <AuthProvider>
              <SmoothScrollProvider>
                {children}
              </SmoothScrollProvider>
            </AuthProvider>
          </ThemeModeProvider>
        </ErrorBoundary>
      </body>
    </html>
  );
}
