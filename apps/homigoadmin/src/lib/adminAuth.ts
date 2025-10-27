import { NextRequest } from 'next/server';
import type { DecodedIdToken } from 'firebase-admin/auth';
import {
  firebaseAdminAuth,
  isFirebaseAdminReady,
} from './firebaseAdmin';

export class AdminAuthError extends Error {
  status: number;

  constructor(message: string, status: number) {
    super(message);
    this.name = 'AdminAuthError';
    this.status = status;
  }
}

export const requireAdminAuth = async (request: NextRequest): Promise<DecodedIdToken> => {
  if (!isFirebaseAdminReady || !firebaseAdminAuth) {
    throw new AdminAuthError('Firebase admin is not configured', 503);
  }

  const authHeader = request.headers.get('authorization');

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    throw new AdminAuthError('Missing Authorization header', 401);
  }

  const token = authHeader.substring(7).trim();

  if (!token) {
    throw new AdminAuthError('Invalid Authorization header', 401);
  }

  try {
    // For emulator mode, use checkRevoked: false to avoid issues
    const isEmulator = process.env.FIRESTORE_EMULATOR_HOST || process.env.FIREBASE_AUTH_EMULATOR_HOST;
    const decoded = await firebaseAdminAuth.verifyIdToken(token, !isEmulator);

    // Check for admin privileges
    if (!decoded.admin) {
      throw new AdminAuthError('Admin privileges required', 403);
    }

    return decoded;
  } catch (error) {
    if (error instanceof AdminAuthError) {
      throw error;
    }

    console.error('Token verification error:', error);
    throw new AdminAuthError('Invalid or expired token', 401);
  }
};
