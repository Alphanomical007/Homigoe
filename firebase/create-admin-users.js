/*
 Create admin users in Firebase Auth Emulator and set admin claims.
 This script will create accounts (with a password) for the given admin emails
 if they do not already exist, then set custom claims { admin: true, role: 'admin' }.

 Run: node create-admin-users.js
*/

const admin = require('firebase-admin');
const { getAuth } = require('firebase-admin/auth');

// Point to emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({ projectId: 'demo-homigo' });
const auth = getAuth();

const adminUsers = [
    { email: 'mallyajit@homigoe.com', password: 'admin123', displayName: 'Mally' },
    { email: 'superadmin@homigo.com', password: 'admin123', displayName: 'Super Admin' },
    { email: 'john.admin@homigo.com', password: 'admin123', displayName: 'John Admin' }
];

async function ensureAdminUsers() {
    console.log('🔧 Creating/checking admin users and setting claims...');
    let created = 0;
    let updated = 0;
    for (const u of adminUsers) {
        try {
            let userRecord;
            try {
                userRecord = await auth.getUserByEmail(u.email);
                console.log(`👤 User exists: ${u.email} (uid=${userRecord.uid})`);
            } catch (err) {
                if (err.code === 'auth/user-not-found' || err.code === 'auth/user-not-found') {
                    // create user
                    userRecord = await auth.createUser({
                        email: u.email,
                        emailVerified: false,
                        password: u.password,
                        displayName: u.displayName
                    });
                    console.log(`➕ Created user: ${u.email} (uid=${userRecord.uid})`);
                    created++;
                } else {
                    throw err;
                }
            }

            // set custom claims
            await auth.setCustomUserClaims(userRecord.uid, {
                admin: true,
                role: 'admin',
                permissions: ['read', 'write', 'delete', 'manage_users', 'manage_providers', 'manage_services', 'manage_orders']
            });
            console.log(`✅ Set admin claims for ${u.email}`);
            updated++;
        } catch (err) {
            console.error(`❌ Failed for ${u.email}:`, err && err.message ? err.message : err);
        }
    }

    console.log('\nSummary:');
    console.log(`  Created: ${created}`);
    console.log(`  Claims set/updated: ${updated}`);
}

ensureAdminUsers().then(() => {
    console.log('\nDone. You can now sign into the admin UI with one of these accounts.');
    process.exit(0);
}).catch(err => {
    console.error('Fatal error:', err);
    process.exit(1);
});