import { initializeApp, FirebaseApp } from 'firebase/app';
import { getAuth, Auth, connectAuthEmulator, setPersistence, browserLocalPersistence, inMemoryPersistence } from 'firebase/auth';
import { getFirestore, Firestore, connectFirestoreEmulator } from 'firebase/firestore';
import { getStorage, FirebaseStorage, connectStorageEmulator } from 'firebase/storage';
import { getFunctions, Functions, connectFunctionsEmulator } from 'firebase/functions';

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

// Emulator mode detection
const useEmulator = process.env.NEXT_PUBLIC_USE_FIREBASE_EMULATOR === 'true';

// Initialize Firebase with proper typing - only if NOT in demo mode
let app: FirebaseApp | null = null;
let auth: Auth | null = null;
let db: Firestore | null = null;
let storage: FirebaseStorage | null = null;
let functions: Functions | null = null;

if (isDemoMode) {
  // Demo mode - don't initialize Firebase at all
  console.log('🚀 Running in DEMO MODE - Firebase disabled');
  app = null;
  auth = null;
  db = null;
  storage = null;
  functions = null;
} else {
  try {
    // Only initialize Firebase if we have real credentials
    if (useEmulator) {
      console.log('🔧 Initializing Firebase with EMULATOR...');
    } else {
      console.log('🔥 Initializing Firebase...');
    }
    
    app = initializeApp(firebaseConfig);
    auth = getAuth(app);
    db = getFirestore(app);
    storage = getStorage(app);
    functions = getFunctions(app);
    
    // Set persistence to LOCAL so user stays logged in
    if (auth && typeof window !== 'undefined') {
      setPersistence(auth, browserLocalPersistence).catch((error) => {
        console.warn('Failed to set auth persistence:', error);
      });
    }
    
    // Connect to emulators if enabled
    if (useEmulator && typeof window !== 'undefined') {
      const authHost = process.env.NEXT_PUBLIC_AUTH_EMULATOR_HOST || 'localhost:9099';
      const firestoreHost = process.env.NEXT_PUBLIC_FIRESTORE_EMULATOR_HOST || 'localhost:8080';
      const storageHost = process.env.NEXT_PUBLIC_STORAGE_EMULATOR_HOST || 'localhost:9199';
      const functionsHost = process.env.NEXT_PUBLIC_FUNCTIONS_EMULATOR_HOST || 'localhost:5001';
      
      // Parse host and port
      const [authHostname, authPort] = authHost.split(':');
      const [firestoreHostname, firestorePort] = firestoreHost.split(':');
      const [storageHostname, storagePort] = storageHost.split(':');
      const [functionsHostname, functionsPort] = functionsHost.split(':');
      
      try {
        connectAuthEmulator(auth, `http://${authHost}`, { disableWarnings: true });
        console.log(`✅ Connected to Auth Emulator: ${authHost}`);
      } catch (e) {
        console.warn('Auth emulator already connected');
      }
      
      try {
        connectFirestoreEmulator(db, firestoreHostname, parseInt(firestorePort));
        console.log(`✅ Connected to Firestore Emulator: ${firestoreHost}`);
      } catch (e) {
        console.warn('Firestore emulator already connected');
      }
      
      try {
        connectStorageEmulator(storage, storageHostname, parseInt(storagePort));
        console.log(`✅ Connected to Storage Emulator: ${storageHost}`);
      } catch (e) {
        console.warn('Storage emulator already connected');
      }
      
      try {
        connectFunctionsEmulator(functions, functionsHostname, parseInt(functionsPort));
        console.log(`✅ Connected to Functions Emulator: ${functionsHost}`);
      } catch (e) {
        console.warn('Functions emulator already connected');
      }
      
      console.log('✅ All Firebase Emulators connected successfully');
    } else if (useEmulator) {
      console.log('⏳ Emulators will connect on client-side');
    }
    
    console.log('✅ Firebase initialized successfully');
  } catch (error) {
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    console.error('❌ Firebase initialization failed:', errorMessage);
    // Force demo mode on any Firebase error
    app = null;
    auth = null;
    db = null;
    storage = null;
    functions = null;
  }
}

// Export with proper types
export { auth, db, storage, functions };
export default app;

// Helper function to check if Firebase is configured
export const isFirebaseConfigured = (): boolean => {
  return auth !== null && db !== null;
};

// Demo mode detection function
export const checkDemoMode = (): boolean => {
  return isDemoMode;
};

// Emulator mode detection function
export const isUsingEmulator = (): boolean => {
  return useEmulator;
};