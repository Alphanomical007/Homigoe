import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Enable strict mode
  reactStrictMode: true,

  turbopack: {
    root: process.cwd(),
  },

  // External packages for server components (Top level in Next.js 15+)
  serverExternalPackages: ['firebase-admin', '@google-cloud/firestore', 'google-gax'],



  // Optimize images
  images: {
    unoptimized: true,
  },

  typescript: {
    ignoreBuildErrors: true,
  },

  // Output configuration
  output: 'export', // For Firebase Hosting static deployment
};

export default nextConfig;
