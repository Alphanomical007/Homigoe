import { App, cert, getApps, initializeApp } from 'firebase-admin/app';
import { Auth, getAuth } from 'firebase-admin/auth';
import { Firestore, getFirestore } from 'firebase-admin/firestore';

interface FirebaseAdminConfig {
  projectId: string;
  clientEmail: string;
  privateKey: string;
}

const projectId = process.env.FIREBASE_PROJECT_ID;
const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
const privateKey = process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n');

let adminApp: App | null = null;
let adminAuth: Auth | null = null;
let adminDb: Firestore | null = null;

if (projectId && clientEmail && privateKey) {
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
} else {
  console.warn('Firebase Admin SDK is not fully configured. Server APIs will be disabled.');
}

export const firebaseAdminApp = adminApp;
export const firebaseAdminAuth = adminAuth;
export const firebaseAdminDb = adminDb;
export const isFirebaseAdminReady = Boolean(adminApp && adminAuth && adminDb);
