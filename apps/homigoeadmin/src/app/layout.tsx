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
    <html lang="en">
      <head>
        <meta charSet="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>Homigoe Admin Dashboard</title>
        <meta name="description" content="Admin dashboard for Homigoe platform" />
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet" />
      </head>
      <body>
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
