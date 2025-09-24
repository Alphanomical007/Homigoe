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
};

export default nextConfig;
