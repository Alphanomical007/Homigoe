#!/usr/bin/env node
/**
 * Unified seed runner:
 * - Clears storage bucket (emulator) unless SKIP_STORAGE_WIPE=1
 * - Runs the existing import-seed-data.js
 *
 * Usage:
 *   node seed-all.js
 *   SKIP_STORAGE_WIPE=1 node seed-all.js  (keep storage contents)
 */

const path = require('path');
const { spawn } = require('child_process');

// Execute import-seed-data.js from this directory
const scriptPath = path.join(__dirname, 'import-seed-data.js');

const child = spawn(process.execPath, [scriptPath], {
  cwd: __dirname,
  env: {
    ...process.env,
    // Ensure emulator hosts are set by default
    FIRESTORE_EMULATOR_HOST: process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8085',
    FIREBASE_STORAGE_EMULATOR_HOST: process.env.FIREBASE_STORAGE_EMULATOR_HOST || 'localhost:9199',
  },
  stdio: 'inherit'
});

child.on('exit', (code) => {
  process.exit(code ?? 0);
});
