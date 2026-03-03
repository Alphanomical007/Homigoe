import * as admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';

// Prevent multiple initializations
let initialized = false;

export const initAdminOrThrow = () => {
    if (initialized) {
        return {
            admin,
            db: admin.firestore(),
            auth: admin.auth(),
            projectId: admin.app().options.projectId
        };
    }

    const projectId = process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID ||
        process.env.FIREBASE_PROJECT_ID ||
        process.env.GCLOUD_PROJECT ||
        'homigoe-2025';

    console.log(`🔌 Initializing Admin SDK for ${projectId}...`);

    // robustly find service account
    const searchPaths = [
        process.env.GOOGLE_APPLICATION_CREDENTIALS, // Explicit env var
        path.resolve(process.cwd(), 'service-account.json'), // Root of where script is run
        path.resolve(__dirname, 'service-account.json'), // Co-located with script (compiled or ts-node)
        path.resolve(__dirname, '../../service-account.json'), // Up 2 levels (src root?)
        path.resolve(__dirname, '../../../service-account.json'), // Up 3 levels (app root)
        'c:\\Users\\anike\\Downloads\\homigoe-2025-firebase-adminsdk-fbsvc-287255bdeb.json' // Hardcoded fallback for this user env
    ];

    let serviceAccountPath: string | undefined;

    for (const p of searchPaths) {
        if (p && fs.existsSync(p)) {
            serviceAccountPath = p;
            break;
        }
    }

    try {
        if (serviceAccountPath) {
            console.log(`   🔑 Found credentials at: ${serviceAccountPath}`);
            // Set env var so Admin SDK picks it up automatically or use cert
            process.env.GOOGLE_APPLICATION_CREDENTIALS = serviceAccountPath;
            const serviceAccount = JSON.parse(
                fs.readFileSync(serviceAccountPath, 'utf8'),
            ) as admin.ServiceAccount;
            admin.initializeApp({
                credential: admin.credential.cert(serviceAccount),
                projectId
            });
        } else {
            // Fallback to ADC (Application Default Credentials)
            console.warn("   ⚠️ No service-account.json found. Trying Application Default Credentials...");
            admin.initializeApp({ projectId });
        }

        initialized = true;
        console.log("   ✅ Firebase Admin Initialized");

        return {
            admin,
            db: admin.firestore(),
            auth: admin.auth(),
            projectId
        };
    } catch (error) {
        console.error("   ❌ Failed to initialize Firebase Admin:", error);
        throw error;
    }
};
