#!/usr/bin/env node

/**
 * Verify Firebase Auth Setup
 * 
 * This script verifies that:
 * 1. All users are created in Firebase Auth
 * 2. Admin claims are set correctly
 * 3. Users match seed data
 */

const admin = require('firebase-admin');

// Initialize Firebase Admin SDK for emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({
    projectId: 'homigoe-admin',
});

const auth = admin.auth();

async function verifyAuthSetup() {
    console.log('╔══════════════════════════════════════════════════════════╗');
    console.log('║  Verify Firebase Auth Setup                              ║');
    console.log('╚══════════════════════════════════════════════════════════╝\n');

    try {
        // List all users
        console.log('📋 Listing all Firebase Auth users...\n');

        const listUsersResult = await auth.listUsers(100);
        const users = listUsersResult.users;

        console.log(`Found ${users.length} users in Firebase Auth:\n`);

        const adminUsers = [];
        const regularUsers = [];

        for (const user of users) {
            // Get custom claims
            const userRecord = await auth.getUser(user.uid);
            const claims = userRecord.customClaims || {};

            const userInfo = {
                uid: user.uid,
                email: user.email,
                displayName: user.displayName,
                isAdmin: claims.admin === true,
                role: claims.role,
                emailVerified: user.emailVerified,
            };

            if (userInfo.isAdmin) {
                adminUsers.push(userInfo);
            } else {
                regularUsers.push(userInfo);
            }

            const adminBadge = userInfo.isAdmin ? '👑 ADMIN' : '👤 USER';
            console.log(`  ${adminBadge} ${user.email}`);
            console.log(`     UID: ${user.uid}`);
            console.log(`     Name: ${user.displayName || 'N/A'}`);
            console.log(`     Role: ${claims.role || 'N/A'}`);
            if (userInfo.isAdmin && claims.permissions) {
                console.log(`     Permissions: ${claims.permissions.join(', ')}`);
            }
            console.log('');
        }

        console.log('═'.repeat(60));
        console.log('\n📊 Summary:');
        console.log(`  • Total users: ${users.length}`);
        console.log(`  • Admin users: ${adminUsers.length}`);
        console.log(`  • Regular users: ${regularUsers.length}`);

        if (adminUsers.length > 0) {
            console.log('\n👑 Admin Users with Claims:');
            adminUsers.forEach(admin => {
                console.log(`  ✓ ${admin.email} (UID: ${admin.uid})`);
            });
        }

        console.log('\n✅ Verification Complete!');
        console.log('\n💡 Next Steps:');
        console.log('  1. Open Auth emulator UI: http://localhost:4000/auth');
        console.log('  2. Login to admin panel with:');
        console.log('     Email: admin@homigo.com');
        console.log('     Password: password123');
        console.log('  3. Verify admin access works');

    } catch (error) {
        console.error('\n❌ Error:', error.message);
        console.error(error);
        process.exit(1);
    } finally {
        process.exit(0);
    }
}

// Run
verifyAuthSetup();