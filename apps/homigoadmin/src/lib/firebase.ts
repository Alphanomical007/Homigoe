import { initializeApp, FirebaseApp } from 'firebase/app';
import { getAuth, Auth } from 'firebase/auth';
import { getFirestore, Firestore } from 'firebase/firestore';

// Firebase configuration interface for type safety
interface FirebaseConfig {
  apiKey: string;
  authDomain: string;
  projectId: string;
  storageBucket: string;
  messagingSenderId: string;
  appId: string;
}

// Firebase configuration with proper typing
const firebaseConfig: FirebaseConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY || 'demo-key',
  authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN || 'demo.firebaseapp.com',
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID || 'demo-project',
  storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET || 'demo-project.appspot.com',
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID || '123456789',
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID || 'demo-app-id'
};

// Demo mode detection - don't try to initialize Firebase at all in demo mode
const isDemoMode = 
  process.env.NEXT_PUBLIC_DEMO_MODE === 'true' || 
  firebaseConfig.apiKey === 'demo-key' ||
  firebaseConfig.apiKey.length <= 10;

// Initialize Firebase with proper typing - only if NOT in demo mode
let app: FirebaseApp | null = null;
let auth: Auth | null = null;
let db: Firestore | null = null;

if (isDemoMode) {
  // Demo mode - don't initialize Firebase at all
  console.log('🚀 Running in DEMO MODE - Firebase disabled');
  app = null;
  auth = null;
  db = null;
} else {
  try {
    // Only initialize Firebase if we have real credentials
    console.log('🔥 Initializing Firebase...');
    app = initializeApp(firebaseConfig);
    auth = getAuth(app);
    db = getFirestore(app);
    console.log('✅ Firebase initialized successfully');
  } catch (error) {
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    console.error('❌ Firebase initialization failed:', errorMessage);
    // Force demo mode on any Firebase error
    app = null;
    auth = null;
    db = null;
  }
}

// Export with proper types
export { auth, db };
export default app;

// Helper function to check if Firebase is configured
export const isFirebaseConfigured = (): boolean => {
  return auth !== null && db !== null;
};

// Demo mode detection function
export const checkDemoMode = (): boolean => {
  return isDemoMode;
};