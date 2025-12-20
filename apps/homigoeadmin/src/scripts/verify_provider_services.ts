
import admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';
import * as dotenv from 'dotenv';
import { Timestamp } from 'firebase-admin/firestore';

// --- INIT ---
const envPath = path.resolve(process.cwd(), '.env.local');
if (fs.existsSync(envPath)) dotenv.config({ path: envPath });

const serviceAccountPath = path.resolve(process.cwd(), 'service-account.json');
try {
    if (!admin.apps.length) {
        if (fs.existsSync(serviceAccountPath)) {
            const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
            admin.initializeApp({
                credential: admin.credential.cert(serviceAccount),
                projectId: 'homigoe-2025' // Explicitly set based on seed_db.ts
            });
        } else {
            console.log("No service-account.json found. Trying default init...");
            admin.initializeApp();
        }
    }
} catch (e) {
    console.warn("Init Check:", e);
}

const db = admin.firestore();

async function verifyProviderServices() {
    console.log("🔍 Verifying Provider Services...");

    // Check 'users' collection for providers
    console.log("Checking 'users' collection for role='provider'...");
    const usersSnapshot = await db.collection('users').where('role', '==', 'provider').get();

    console.log(`Found ${usersSnapshot.size} providers in 'users'.`);

    if (usersSnapshot.empty) {
        console.log("⚠️ No providers found in 'users' collection.");
    } else {
        usersSnapshot.docs.forEach((doc, index) => {
            const data = doc.data();
            console.log(`\n[${index + 1}] Provider: ${data.displayName || data.name} (${doc.id})`);

            const services = data.services;
            const serviceCatalog = data.serviceCatalog;

            console.log(`   - services (List<String>): ${services ? JSON.stringify(services) : 'UNDEFINED'}`);
            console.log(`   - serviceCatalog (List<Map>): ${serviceCatalog ? `Array[${serviceCatalog.length}]` : 'UNDEFINED'}`);

            if (serviceCatalog && serviceCatalog.length > 0) {
                console.log(`   - First Item: ${JSON.stringify(serviceCatalog[0]).substring(0, 100)}...`);
            } else {
                console.log("   ⚠️ serviceCatalog is EMPTY or undefined.");
            }
        });
    }

    console.log("\n---------------------------------------------------\n");

    // Check legacy 'providers' collection just in case
    console.log("Checking 'providers' collection...");
    const provSnapshot = await db.collection('providers').get();
    console.log(`Found ${provSnapshot.size} docs in 'providers'.`);
    if (!provSnapshot.empty) {
        provSnapshot.docs.slice(0, 3).forEach((doc, index) => {
            const data = doc.data();
            console.log(`\n[Legacy Prov ${index + 1}] ${data.displayName || data.name}`);
            console.log(`   - serviceCatalog: ${data.serviceCatalog ? `Array[${data.serviceCatalog.length}]` : 'UNDEFINED'}`);
        });
    }
}

verifyProviderServices().then(() => {
    console.log("\n✅ Verification Complete.");
    process.exit(0);
}).catch(e => {
    console.error("❌ Error:", e);
    process.exit(1);
});
