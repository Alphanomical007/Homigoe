import { App, cert, getApps, initializeApp } from 'firebase-admin/app';
import { Auth, getAuth } from 'firebase-admin/auth';
import { Firestore, getFirestore } from 'firebase-admin/firestore';

interface FirebaseAdminConfig {
  projectId: string;
  clientEmail: string;
  privateKey: string;
}

const projectId = process.env.FIREBASE_PROJECT_ID || process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID;
const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
const privateKey = process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n');
const useEmulator = process.env.NEXT_PUBLIC_USE_FIREBASE_EMULATOR === 'true';

let adminApp: App | null = null;
let adminAuth: Auth | null = null;
let adminDb: Firestore | null = null;

// Initialize Firebase Admin
if (useEmulator) {
  // Emulator mode - no credentials needed
  console.log('🔧 Initializing Firebase Admin for EMULATOR mode');
  
  // Set emulator hosts
  process.env.FIRESTORE_EMULATOR_HOST = process.env.NEXT_PUBLIC_FIRESTORE_EMULATOR_HOST || 'localhost:8080';
  process.env.FIREBASE_AUTH_EMULATOR_HOST = process.env.NEXT_PUBLIC_AUTH_EMULATOR_HOST || 'localhost:9099';
  
  if (!getApps().length) {
    adminApp = initializeApp({
      projectId: projectId || 'homigo-admin',
    });
  } else {
    adminApp = getApps()[0];
  }

  adminAuth = getAuth(adminApp);
  adminDb = getFirestore(adminApp);
  
  console.log('✅ Firebase Admin initialized for emulator');
  console.log(`   Firestore: ${process.env.FIRESTORE_EMULATOR_HOST}`);
  console.log(`   Auth: ${process.env.FIREBASE_AUTH_EMULATOR_HOST}`);
  
} else if (projectId && clientEmail && privateKey) {
  // Production mode - use credentials
  console.log('🔥 Initializing Firebase Admin for PRODUCTION mode');
  
  const config: FirebaseAdminConfig = {
    projectId,
    clientEmail,
    privateKey,
  };

  if (!getApps().length) {
    adminApp = initializeApp({
      credential: cert(config),
    });
  } else {
    adminApp = getApps()[0];
  }

  adminAuth = getAuth(adminApp);
  adminDb = getFirestore(adminApp);
  
  console.log('✅ Firebase Admin initialized for production');
  
} else {
  console.warn('⚠️  Firebase Admin SDK is not configured. Server APIs will be disabled.');
  console.warn('   Set NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true for emulator mode');
  console.warn('   Or provide FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, FIREBASE_PRIVATE_KEY for production');
}

export const firebaseAdminApp = adminApp;
export const firebaseAdminAuth = adminAuth;
export const firebaseAdminDb = adminDb;
export const isFirebaseAdminReady = Boolean(adminApp && adminAuth && adminDb);
