
import * as admin from 'firebase-admin';
import { getApps } from 'firebase-admin/app';

const serviceAccount = process.cwd() + '/service-account.json';

if (!getApps().length) {
    try {
        admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
        });
        console.log('Firebase Admin Initialized with service-account.json');
    } catch (error) {
        console.error('Firebase Admin Initialization Error:', error);
    }
}

export const adminAuth = admin.auth();
export const adminDb = admin.firestore();
export const adminMessaging = admin.messaging();
