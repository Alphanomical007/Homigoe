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
        const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
        admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
            projectId: 'homigoe-2025'
        });
    }
} catch (e) {
    console.warn("Init Check:", e);
}

const db = admin.firestore();

// --- PROMOTIONS ---
const PROMOTIONS = [
    {
        id: 'promo_christmas_sale',
        title: 'Christmas Mega Sale',
        subtitle: 'Up to 60% OFF on Deep Cleaning',
        imageUrl: 'https://images.unsplash.com/photo-1543589077-47d81606c1bf?w=800&q=80',
        backgroundColor: '#D32F2F', // Red
        actionUrl: 'cleaning',
        actionType: 'category',
        displayOrder: 1,
        isActive: true,
        isVideo: false
    },
    {
        id: 'promo_ac_service',
        title: 'Expert AC Service',
        subtitle: 'Get ready for summer early!',
        imageUrl: 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800&q=80',
        backgroundColor: '#1976D2', // Blue
        actionUrl: 'appliance',
        actionType: 'category',
        displayOrder: 2,
        isActive: true,
        isVideo: false
    },
    {
        id: 'promo_new_year',
        title: 'New Year Fresh Start',
        subtitle: 'Paint your home, paint your dreams.',
        imageUrl: 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=800&q=80',
        backgroundColor: '#FFA000', // Amber
        actionUrl: 'painting',
        actionType: 'category',
        displayOrder: 3,
        isActive: true,
        isVideo: false
    }
];

async function seedExtras() {
    console.log("🚀 Starting Extas Seeding (Config & Promos)...");
    const batch = db.batch();

    // 1. Config (The Christmas Magic)
    console.log("   🎄 Seeding Christmas Config...");
    batch.set(db.collection('config').doc('global'), {
        themeMode: 'christmas',
        snowEnabled: true,
        maintenanceMode: false,
        minVersion: '1.0.0'
    }, { merge: true });

    // 2. Promotions
    console.log("   🏷️ Seeding Promotions...");
    for (const p of PROMOTIONS) {
        batch.set(db.collection('promotions').doc(p.id), { ...p, createdAt: Timestamp.now() }, { merge: true });
    }

    await batch.commit();
    console.log("✅ EXTRAS SEED COMPLETE.");
}

seedExtras().catch(console.error);
