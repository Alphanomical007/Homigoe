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

    /*
    console.log('[adminAuth] Token decoded successfully:', {
      uid: decoded.uid,
      email: decoded.email,
      admin: decoded.admin,
      role: decoded.role,
      isEmulator: !!isEmulator
    });
    */

    // Check for admin privileges
    if (!decoded.admin && decoded.role !== 'admin') {
      console.warn('[adminAuth] User lacks admin privileges:', {
        uid: decoded.uid,
        email: decoded.email,
        customClaims: decoded
      });
      throw new AdminAuthError('Admin privileges required. Please ensure admin claims are set.', 403);
    }

    return decoded;
  } catch (error) {
    if (error instanceof AdminAuthError) {
      throw error;
    }

    console.error('[adminAuth] Token verification error:', error);
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    throw new AdminAuthError(`Invalid or expired token: ${errorMessage}`, 401);
  }
};
