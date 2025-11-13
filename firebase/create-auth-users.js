#!/usr/bin/env node

/**
 * Create Firebase Auth Users and Set Admin Claims
 * 
 * This script:
 * 1. Creates Firebase Auth users from seed data
 * 2. Sets custom claims for admin users
 * 3. Works with Firebase Emulator
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// Initialize Firebase Admin SDK for emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({
    projectId: 'homigo-admin',
});

const auth = admin.auth();
const db = admin.firestore();

/**
 * Read seed data
 */
function readJsonFile(filename) {
    const filePath = path.join(__dirname, 'seed-data', filename);
    const data = fs.readFileSync(filePath, 'utf8');
    return JSON.parse(data);
}

/**
 * Create or update a Firebase Auth user
 */
const DEFAULT_PASSWORD = 'password123'; // Default password for emulator users

async function createAuthUser(userData) {

    try {
        // Check if user already exists
        let user;
        try {
            user = await auth.getUser(userData.uid);
            console.log(`  ℹ️  User already exists: ${userData.email}`);

            // Update existing user
            await auth.updateUser(userData.uid, {
                email: userData.email,
                displayName: userData.displayName,
                phoneNumber: userData.phoneNumber || undefined,
                emailVerified: true,
                password: DEFAULT_PASSWORD,
            });
            console.log(`  ✓ Updated: ${userData.email}`);
        } catch (error) {
            if (error.code === 'auth/user-not-found') {
                // Create new user
                user = await auth.createUser({
                    uid: userData.uid,
                    email: userData.email,
                    password: DEFAULT_PASSWORD,
                    displayName: userData.displayName,
                    phoneNumber: userData.phoneNumber || undefined,
                    emailVerified: true,
                });
                console.log(`  ✓ Created: ${userData.email} (password: ${DEFAULT_PASSWORD})`);
            } else {
                throw error;
            }
        }

        // Set custom claims for admin users
        if (userData.role === 'admin') {
            await auth.setCustomUserClaims(user.uid, {
                admin: true,
                role: 'admin',
                permissions: [
                    'read', 'write', 'delete',
                    'manage_users', 'manage_providers',
                    'manage_services', 'manage_orders'
                ]
            });
            console.log(`  👑 Set admin claims for: ${userData.email}`);
        } else {
            // Set regular user claims
            await auth.setCustomUserClaims(user.uid, {
                admin: false,
                role: userData.role || 'customer',
            });
        }

        return { success: true, user };
    } catch (error) {
        console.error(`  ❌ Error with ${userData.email}:`, error.message);
        return { success: false, error: error.message };
    }
}

/**
 * Main function
 */
async function main() {
    console.log('╔══════════════════════════════════════════════════════════╗');
    console.log('║  Firebase Auth Users Setup                               ║');
    console.log('╚══════════════════════════════════════════════════════════╝\n');

    try {
        // Read users from seed data
        const users = readJsonFile('users.json');
        console.log(`📦 Found ${users.length} users in seed data\n`);

        console.log('🔐 Creating Firebase Auth users...\n');

        let successCount = 0;
        let errorCount = 0;
        const adminUsers = [];

        for (const userData of users) {
            const result = await createAuthUser(userData);
            if (result.success) {
                successCount++;
                if (userData.role === 'admin') {
                    adminUsers.push({
                        uid: result.user.uid,
                        email: result.user.email,
                        displayName: result.user.displayName,
                    });
                }
            } else {
                errorCount++;
            }
        }

        console.log('\n' + '═'.repeat(60));
        console.log('\n✅ Firebase Auth setup complete!\n');
        console.log('📊 Summary:');
        console.log(`  • ${successCount} users created/updated`);
        console.log(`  • ${adminUsers.length} admin users with claims set`);
        console.log(`  • ${errorCount} errors`);

        if (adminUsers.length > 0) {
            console.log('\n👑 Admin Users:');
            adminUsers.forEach(admin => {
                console.log(`  • ${admin.email} (UID: ${admin.uid})`);
            });
        }

    const primaryAdminEmail = adminUsers[0]?.email || 'admin@homigo.in';

    console.log('\n🔑 Login Credentials (for emulator):');
    console.log(`  Email: ${primaryAdminEmail}`);
    console.log(`  Password: ${DEFAULT_PASSWORD}`);
        console.log('\n  Or any user email with password: password123');

        console.log('\n💡 Verify in emulator:');
        console.log('  • Auth UI: http://localhost:4000/auth');
    console.log('  • Check custom claims in user details');

    } catch (error) {
        console.error('\n❌ Error:', error.message);
        console.error(error);
        process.exit(1);
    } finally {
        process.exit(0);
    }
}

// Run
main();