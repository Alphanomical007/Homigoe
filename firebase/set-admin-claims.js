/**
 * Set Admin Claims for Firebase Auth Emulator Users
 * This script sets custom claims for admin users in the Firebase Auth emulator
 */

const admin = require('firebase-admin');
const { getAuth } = require('firebase-admin/auth');

// Initialize Firebase Admin SDK for emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({
    projectId: 'homigoe-admin',
});

const auth = getAuth();

async function setAdminClaims() {
    console.log('🔧 Setting admin claims for Firebase Auth users...\n');

    // Read admin users from seed data
    const fs = require('fs');
    const path = require('path');

    const usersData = JSON.parse(
        fs.readFileSync(path.join(__dirname, 'seed-data', 'users.json'), 'utf8')
    );

    // Filter admin users
    const adminUsers = usersData.filter(user => user.role === 'admin');
    console.log(`Found ${adminUsers.length} admin users in seed data\n`);

    let successCount = 0;
    let errorCount = 0;

    for (const userData of adminUsers) {
        try {
            // Get user by UID
            const user = await auth.getUser(userData.uid);

            // Set custom claims
            await auth.setCustomUserClaims(user.uid, {
                admin: true,
                role: 'admin',
                permissions: ['read', 'write', 'delete', 'manage_users', 'manage_providers', 'manage_services', 'manage_orders']
            });

            console.log(`✅ Set admin claims for: ${userData.email} (UID: ${user.uid})`);
            successCount++;
        } catch (error) {
            if (error.code === 'auth/user-not-found') {
                console.log(`⚠️  User not found: ${userData.email} - Run create-auth-users.js first`);
            } else {
                console.error(`❌ Error setting claims for ${userData.email}:`, error.message);
            }
            errorCount++;
        }
    }

    console.log('\n' + '='.repeat(60));
    console.log(`✅ Successfully set admin claims for ${successCount} users`);
    if (errorCount > 0) {
        console.log(`⚠️  ${errorCount} users not found - run create-auth-users.js first`);
    }
    console.log('='.repeat(60));

    console.log('\n📋 Next Steps:');
    console.log('1. Make sure the Firebase emulator is running');
    console.log('2. Sign in to the admin panel with: admin@homigo.com / password123');
    console.log('3. The user will now have full admin access');
    console.log('4. View users in Auth emulator: http://localhost:4000/auth');
}

// Run the script
setAdminClaims()
    .then(() => {
        console.log('\n✅ Admin claims setup complete!');
        process.exit(0);
    })
    .catch((error) => {
        console.error('\n❌ Fatal error:', error);
        process.exit(1);
    });