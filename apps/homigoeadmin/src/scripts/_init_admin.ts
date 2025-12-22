import admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';
import * as dotenv from 'dotenv';

let envLoaded = false;

export type AdminInitResult = {
    projectId: string;
    serviceAccountPath: string;
    app: admin.app.App;
    db: FirebaseFirestore.Firestore;
    auth: admin.auth.Auth;
};

function loadEnvOnce() {
    if (envLoaded) return;
    envLoaded = true;

    const envPath = path.resolve(process.cwd(), '.env.local');
    if (fs.existsSync(envPath)) {
        dotenv.config({ path: envPath });
    }
}

function resolveProjectId() {
    return (
        process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID ??
        process.env.FIREBASE_PROJECT_ID ??
        process.env.GCLOUD_PROJECT ??
        'homigoe-2025'
    );
}

function resolveServiceAccountPath() {
    const candidates = [
        path.resolve(process.cwd(), 'service-account.json'),
        // Support running from repo root or other working dirs
        path.resolve(__dirname, 'service-account.json'),
    ];

    for (const candidate of candidates) {
        if (fs.existsSync(candidate)) return candidate;
    }

    const cwdHint = candidates[0];
    const scriptsHint = candidates[1];
    throw new Error(
        `Service account file not found. Expected at either:\n- ${cwdHint}\n- ${scriptsHint}`
    );
}

export function initAdminOrThrow(): AdminInitResult {
    loadEnvOnce();

    const projectId = resolveProjectId();
    const serviceAccountPath = resolveServiceAccountPath();

    if (!admin.apps.length) {
        const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
        admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
            projectId,
        });
    }

    const app = admin.app();
    const db = admin.firestore();
    const auth = admin.auth();

    return { projectId, serviceAccountPath, app, db, auth };
}
