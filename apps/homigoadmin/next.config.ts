import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Configure Turbopack (updated to new config format)
  turbopack: {
    root: __dirname,
  },
  // Enable strict mode
  reactStrictMode: true,
  // Optimize images
  images: {
    domains: ['localhost'],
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
};

export default nextConfig;
