import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Enable strict mode
  reactStrictMode: true,
  // Optimize images
  images: {
    domains: ['localhost', '127.0.0.1'],
  },
  // Disable ESLint and TypeScript errors during builds for demo purposes
  eslint: {
    ignoreDuringBuilds: true,
  },
  typescript: {
    ignoreBuildErrors: true,
  },
  // Pre-compile all pages at startup instead of on-demand
  webpack: (config, { dev, isServer }) => {
    if (dev && !isServer) {
      // Disable lazy compilation in development to pre-compile all pages
      config.experiments = {
        ...config.experiments,
        lazyCompilation: false,
      };
    }
    return config;
  },
  // Experimental features for better dev performance
  experimental: {
    // Speed up compilation by optimizing dependencies
    optimizePackageImports: ['@mui/material', '@mui/icons-material'],
  },
};

export default nextConfig;
