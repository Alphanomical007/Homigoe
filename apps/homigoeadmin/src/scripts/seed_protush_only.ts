
import admin from 'firebase-admin';
import { Timestamp } from 'firebase-admin/firestore';

import { initAdminOrThrow } from './_init_admin';

const { db, auth, projectId } = initAdminOrThrow();
console.log(`✅ Admin Initialized (projectId: ${projectId})`);

type FirebaseAuthErrorLike = { code?: unknown };

const getErrorCode = (err: unknown): string | undefined => {
    if (!err || typeof err !== 'object') return undefined;
    const code = (err as FirebaseAuthErrorLike).code;
    return typeof code === 'string' ? code : undefined;
};

async function seedProtushOnly() {
    console.log("🚀 Seeding ONLY Protush Provider...");

    const email = "protush@homigoe.com";
    let uid = "";

    try {
        const u = await auth.getUserByEmail(email);
        uid = u.uid;
        console.log(`   ✅ Found existing Auth User: ${uid}`);
    } catch (e: unknown) {
        if (getErrorCode(e) === 'auth/user-not-found') {
            const u = await auth.createUser({
                uid: 'seed_provider_protush',
                email: email,
                password: "password123",
                emailVerified: true,
                displayName: "Protush Provider"
            });
            uid = u.uid;
            console.log(`   ✅ Created NEW Auth User: ${uid}`);
        } else {
            console.error("   ❌ Auth Error:", e);
            return;
        }
    }

    // 1. Fetch relevant services from Firestore to ensure IDs are correct
    console.log("   📦 Fetching 'cleaning' and 'pest_control' services...");
    const relevantCategories = ["cleaning", "pest_control"];
    const serviceCatalog: Array<{ id?: string; [key: string]: unknown }> = [];

    // We need to query services that belong to these categories
    // Assuming 'services' collection has 'categoryId' field
    const servicesSnapshot = await db.collection('services')
        .where('categoryId', 'in', relevantCategories)
        .get();

    servicesSnapshot.forEach(doc => {
        const data = doc.data() as Record<string, unknown>;

        // IMPORTANT:
        // Provider profile `serviceCatalog` entries are consumed by the provider app's
        // `ProviderServiceOffering.fromFirestoreMap`, which interprets `basePrice` as
        // a rupee amount. Our service docs store `basePrice` in minor units.
        // To avoid showing 100x inflated prices in the provider profile catalog,
        // omit `basePrice` so the app falls back to `basePriceCents / 100`.
        const normalized = { ...data } as Record<string, unknown>;
        if (
            typeof normalized.basePriceCents === 'number' ||
            typeof normalized.basePriceCents === 'string'
        ) {
            delete normalized.basePrice;
        }

        serviceCatalog.push(normalized);
    });

    console.log(`   found ${serviceCatalog.length} services for Protush configuration.`);

    if (serviceCatalog.length === 0) {
        console.warn("   ⚠️ NO SERVICES FOUND! Run the full seed_db.ts first if you need services.");
    }

    const pData = {
        uid: uid,
        email: email,
        displayName: "Protush Provider",
        businessName: "ProClean Services",
        role: 'provider',
        photoURL: `https://ui-avatars.com/api/?name=Protush+Provider&background=random`,
        isVerified: true,
        isOnline: true,
        status: 'Active',
        categories: relevantCategories,

        // The Critical Part: Embedding the service objects
        serviceCatalog: serviceCatalog,
        servicesOffered: serviceCatalog
            .map(s => s.id)
            .filter((id): id is string => typeof id === 'string'), // List<String>
        services: relevantCategories, // Legacy List<String> of categories or service names

        rating: 4.8,
        reviewCount: 120,
        experienceYears: 7,
        bio: "Dedicated to providing a spotless and pest-free environment for my clients.",
        city: "Kolkata",
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
        latitude: 22.5726,
        longitude: 88.3639,
        address: "123, Park Street, Kolkata, West Bengal 700016",

        addressDetails: {
            street: "123, Park Street",
            city: "Kolkata",
            state: "West Bengal",
            zip: "700016",
            country: "India"
        },

        bankDetails: {
            bankName: "SBI",
            accountNumber: "9876543210",
            ifsc: "SBIN0001234",
            accountHolder: "Protush Provider"
        },

        portfolio: [
            "https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80",
            "https://images.unsplash.com/photo-1556911220-bff31c812dba?w=800&q=80"
        ],

        // Legacy/compatibility fields
        bankName: "SBI",
        bankAccountNumber: "9876543210",
        ifscCode: "SBIN0001234",
        bankAccountHolderName: "Protush Provider",

        completedJobs: 350,
        cancelledJobs: 2,
        totalEarned: 450000.0,
        notificationsEnabled: true
    };

    // Update 'users' collection
    await db.collection('users').doc(uid).set(pData, { merge: true });
    console.log("   ✅ Updated 'users' collection.");

    // Update legacy 'providers' collection (just in case)
    await db.collection('providers').doc(uid).set(pData, { merge: true });
    console.log("   ✅ Updated 'providers' collection.");

    console.log("🎉 Protush Provider Data Populated Successfully!");
}

seedProtushOnly().then(() => process.exit(0)).catch(e => {
    console.error(e);
    process.exit(1);
});
