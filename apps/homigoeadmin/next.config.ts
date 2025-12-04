import type { NextConfig } from "next";

const experimentalConfig = {
  // Speed up compilation by optimizing dependencies
  optimizePackageImports: ['@mui/material', '@mui/icons-material'],
} satisfies NextConfig['experimental'];

const nextConfig: NextConfig = {
  // Enable strict mode
  reactStrictMode: true,

  // External packages for server components (Top level in Next.js 15+)
  serverExternalPackages: ['firebase-admin', '@google-cloud/firestore', 'google-gax'],

  // Optimize images
  images: {
    domains: ['localhost', '127.0.0.1', 'firebasestorage.googleapis.com'],
    remotePatterns: [
      {
        protocol: 'https',
        hostname: '**.pravatar.cc',
      },
      {
        protocol: 'https',
        hostname: 'picsum.photos',
      },
    ],
  },

  // Disable ESLint and TypeScript errors during builds for demo purposes
  eslint: {
    ignoreDuringBuilds: true,
  },
  typescript: {
    ignoreBuildErrors: true,
  },

  // Pre-compile all pages at startup
  webpack: (config, { dev, isServer }) => {
    if (dev && !isServer) {
      // Completely disable lazy compilation - force immediate compilation
      config.experiments = {
        ...config.experiments,
        lazyCompilation: false,
      };

      // Disable caching in development for immediate updates
      config.cache = false;
    }
    return config;
  },

  // Experimental features for better performance
  experimental: experimentalConfig,

  // Compiler options to force static generation where possible
  compiler: {
    removeConsole: process.env.NODE_ENV === 'production' ? {
      exclude: ['error', 'warn'],
    } : false,
  },

  // Output configuration
  output: 'standalone', // For better build optimization
};

export default nextConfig;
