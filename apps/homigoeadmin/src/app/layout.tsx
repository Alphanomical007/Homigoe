import type { Metadata } from 'next';
import React from 'react';
import AppProviders from '@/components/providers/AppProviders';
import ThemeRegistry from '@/theme/ThemeRegistry';
import './globals.css';

interface RootLayoutProps {
  children: React.ReactNode;
}

export const metadata: Metadata = {
  title: 'Homigoe Admin Dashboard',
  description: 'Admin dashboard for Homigoe platform',
};

export default function RootLayout({ children }: RootLayoutProps) {
  return (
    <html lang="en" suppressHydrationWarning>
      <body suppressHydrationWarning>
        <ThemeRegistry>
          <AppProviders>{children}</AppProviders>
        </ThemeRegistry>
      </body>
    </html>
  );
}
