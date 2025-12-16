
import { initializeApp } from "firebase/app";
import {
    getFirestore,
    collection,
    getDocs,
    deleteDoc,
    doc,
    writeBatch
} from "firebase/firestore";
import { getAuth, signInWithEmailAndPassword } from "firebase/auth";
import { config } from "dotenv";

config({ path: '.env.local' });

const firebaseConfig = {
    apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
    authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN,
    projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
    storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET,
    messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID,
    appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID,
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);
const auth = getAuth(app);

async function cleanup() {
    console.log("🔥 STARTING DATABASE RESET...");

    try {
        // Authenticate first!
        await signInWithEmailAndPassword(auth, "admin@homigoe.com", "Admin123!");
        console.log("✅ Authenticated as Admin for Cleanup");
    } catch (e) {
        console.error("❌ Authentication Failed:", e);
        console.log("⚠️ Proceeding anyway (might fail if rules require auth)...");
    }

    const collections = [
        'users',
        'providers',
        'bookings',
        'services',
        'serviceCategories',
        'notifications',
        'admin_notifications',
        'jobs',
        'chats',
        'notificationFeeds',
        'notificationInbox'
    ];

    let totalDeleted = 0;

    for (const colName of collections) {
        console.log(`Scanning ${colName}...`);
        const snapshot = await getDocs(collection(db, colName));
        if (snapshot.empty) {
            console.log(`   - 0 docs found.`);
            continue;
        }

        const batchSize = 400;
        let batch = writeBatch(db);
        let count = 0;

        for (const docSnap of snapshot.docs) {
            batch.delete(doc(db, colName, docSnap.id));
            count++;
            totalDeleted++;

            if (count >= batchSize) {
                await batch.commit();
                console.log(`   - Deleted batch of ${count}`);
                batch = writeBatch(db);
                count = 0;
            }
        }
        if (count > 0) {
            await batch.commit();
            console.log(`   - Deleted final batch of ${count}`);
        }
    }

    console.log(`\n✨ FIRESTORE RESET COMPLETE. Deleted ${totalDeleted} documents.`);
    console.log("Now run: npx ts-node src/scripts/seed_detailed.ts");
    process.exit(0);
}

cleanup().catch(console.error);
