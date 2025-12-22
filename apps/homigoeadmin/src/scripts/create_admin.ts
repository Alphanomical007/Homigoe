
import admin from 'firebase-admin';
import { initAdminOrThrow } from './_init_admin';

const { db, auth, projectId } = initAdminOrThrow();
console.log(`🔥 Firebase Admin Initialized (projectId: ${projectId})`);

async function createAdmin() {
    const email = 'admin@homigoe.com';
    const password = 'password123';

    console.log(`Creating Admin User: ${email}...`);

    let uid;
    try {
        const user = await auth.getUserByEmail(email);
        uid = user.uid;
        console.log("User already exists, updating claims...");
    } catch (error) {
        console.log("User not found, creating new user...");
        const user = await auth.createUser({
            uid: 'seed_admin',
            email,
            password,
            displayName: 'Aniket Saha',
            emailVerified: true,
            photoURL: 'https://ui-avatars.com/api/?name=Aniket+Saha&background=0D8ABC&color=fff'
        });
        uid = user.uid;
    }

    // Set Custom Claims (CRITICAL for Admin Auth)
    await auth.setCustomUserClaims(uid, { admin: true, role: 'admin' });
    console.log("✅ Custom Claims set: { admin: true, role: 'admin' }");

    // Create/Update Firestore Profile
    await db.collection('users').doc(uid).set({
        uid,
        email,
        displayName: 'Aniket Saha',
        role: 'admin',
        isActive: true,
        phoneNumber: '+919876543210',
        photoURL: 'https://ui-avatars.com/api/?name=Aniket+Saha&background=0D8ABC&color=fff',
        bio: 'Super Admin & System Architect',
        location: 'Bangalore, India',
        createdAt: admin.firestore.Timestamp.now(),
        lastLogin: admin.firestore.Timestamp.now()
    }, { merge: true });

    // Also create adminProfile for settings
    await db.collection('adminProfiles').doc('default').set({
        displayName: 'Aniket Saha',
        email: email,
        title: 'System Administrator',
        bio: 'Super Admin & System Architect',
        phoneNumber: '+919876543210',
        location: 'Bangalore, India',
        photoURL: 'https://ui-avatars.com/api/?name=Aniket+Saha&background=0D8ABC&color=fff',
        preferences: {
            notifications: { email: true, push: true, sms: false },
            theme: 'system'
        }
    }, { merge: true });

    console.log("✅ Admin Profile created in Firestore.");
    console.log("\n🎉 Admin Account Read:");
    console.log(`   Email: ${email}`);
    console.log(`   Password: ${password}`);
    process.exit(0);
}

createAdmin().catch(console.error);
