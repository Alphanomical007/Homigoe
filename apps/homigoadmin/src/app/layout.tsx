'use client';

import React from 'react';
import { AuthProvider } from '@/contexts/AuthContext';
import ErrorBoundary from '@/components/ErrorBoundary';
import { ThemeModeProvider } from '@/contexts/ThemeContext';
import "./globals.css";

interface RootLayoutProps {
  children: React.ReactNode;
}

export default function RootLayout({ children }: RootLayoutProps) {
  return (
    <html lang="en">
      <head>
        <meta charSet="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>Homigo Admin Dashboard</title>
        <meta name="description" content="Admin dashboard for Homigo platform" />
      </head>
      <body>
        <ErrorBoundary>
          <ThemeModeProvider>
            <AuthProvider>
              {children}
            </AuthProvider>
          </ThemeModeProvider>
        </ErrorBoundary>
      </body>
    </html>
  );
}
