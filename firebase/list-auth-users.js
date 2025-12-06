#!/usr/bin/env node
const admin = require('firebase-admin');

process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8085';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({ projectId: 'homigoe' });
const auth = admin.auth();

async function listAuthUsers() {
    console.log('\n🔐 Firebase Auth Users in Emulator:\n');
    
    const listUsersResult = await auth.listUsers();
    
    console.log(`Total users: ${listUsersResult.users.length}\n`);
    
    const customerUsers = [];
    const providerUsers = [];
    const adminUsers = [];
    
    for (const user of listUsersResult.users) {
        const customClaims = user.customClaims || {};
        const role = customClaims.role || 'unknown';
        
        if (user.uid.startsWith('customer_')) {
            customerUsers.push(user);
        } else if (user.uid.startsWith('provider_')) {
            providerUsers.push(user);
        } else if (user.uid.startsWith('admin_')) {
            adminUsers.push(user);
        }
    }
    
    console.log('👥 CUSTOMERS:');
    customerUsers.forEach(user => {
        console.log(`   • ${user.email} (UID: ${user.uid})`);
    });
    
    console.log('\n🔧 PROVIDERS:');
    providerUsers.forEach(user => {
        console.log(`   • ${user.email} (UID: ${user.uid})`);
    });
    
    console.log('\n👑 ADMINS:');
    adminUsers.forEach(user => {
        const claims = user.customClaims || {};
        console.log(`   • ${user.email} (UID: ${user.uid}) - Claims: ${JSON.stringify(claims)}`);
    });
    
    console.log('\n🔑 Default Password: password123\n');
    process.exit(0);
}

listAuthUsers().catch(console.error);
