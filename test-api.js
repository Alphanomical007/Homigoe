#!/usr/bin/env node

/**
 * Test API Endpoints
 * This script tests the /api/users and /api/providers endpoints
 * to verify data is being returned correctly
 */

const admin = require('firebase-admin');
const http = require('http');

// Setup Firebase Admin
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

admin.initializeApp({
    projectId: 'homigoe-admin',
});

const auth = admin.auth();
const db = admin.firestore();

async function getAdminToken() {
    try {
        console.log('📝 Getting admin token...');
        const user = await auth.getUser('admin');
        const token = await auth.createCustomToken('admin');
        console.log('✅ Admin token obtained');
        return token;
    } catch (error) {
        console.error('❌ Error getting admin token:', error.message);
        throw error;
    }
}

async function checkFirestoreData() {
    try {
        console.log('\n📊 Checking Firestore Data...\n');

        // Check users collection
        const usersSnapshot = await db.collection('users').limit(5).get();
        console.log(`📋 Users Collection: ${usersSnapshot.size} documents found`);
        if (usersSnapshot.size > 0) {
            usersSnapshot.docs.forEach((doc, i) => {
                const data = doc.data();
                console.log(`   [${i + 1}] ID: ${doc.id}`);
                console.log(`       Name: ${data.name || data.displayName || 'N/A'}`);
                console.log(`       Email: ${data.email || 'N/A'}`);
                console.log(`       Data Keys: ${Object.keys(data).join(', ')}`);
            });
        }

        // Check providers collection
        const providersSnapshot = await db.collection('providers').limit(5).get();
        console.log(`\n📋 Providers Collection: ${providersSnapshot.size} documents found`);
        if (providersSnapshot.size > 0) {
            providersSnapshot.docs.forEach((doc, i) => {
                const data = doc.data();
                console.log(`   [${i + 1}] ID: ${doc.id}`);
                console.log(`       Name: ${data.businessName || data.name || 'N/A'}`);
                console.log(`       Email: ${data.email || (data.contactInfo && data.contactInfo.email) || 'N/A'}`);
                console.log(`       Data Keys: ${Object.keys(data).join(', ')}`);
            });
        }

        console.log('\n');
    } catch (error) {
        console.error('❌ Error checking Firestore data:', error.message);
    }
}

async function testApiEndpoint(endpoint, token) {
    return new Promise((resolve, reject) => {
        const options = {
            hostname: 'localhost',
            port: 3000,
            path: endpoint,
            method: 'GET',
            headers: {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json',
            },
        };

        console.log(`🔍 Testing ${endpoint}...`);

        const req = http.request(options, (res) => {
            let data = '';

            res.on('data', (chunk) => {
                data += chunk;
            });

            res.on('end', () => {
                try {
                    const parsed = JSON.parse(data);
                    console.log(`✅ Status: ${res.statusCode}`);
                    console.log(`   Total Records: ${parsed.total || 'N/A'}`);
                    console.log(`   Returned: ${(parsed.data && parsed.data.length) || 0}`);
                    if (parsed.data && parsed.data.length > 0) {
                        console.log(`   First Record:`, JSON.stringify(parsed.data[0], null, 2));
                    }
                    console.log(`   Metadata:`, JSON.stringify(parsed._metadata || {}, null, 2));
                    resolve({ status: res.statusCode, data: parsed });
                } catch (e) {
                    console.log(`⚠️  Could not parse response:`, data.substring(0, 200));
                    resolve({ status: res.statusCode, data });
                }
            });
        });

        req.on('error', (e) => {
            console.error(`❌ Request failed:`, e.message);
            reject(e);
        });

        req.end();
    });
}

async function main() {
    try {
        console.log('🚀 Starting API Test...\n');

        // Check Firestore data first
        await checkFirestoreData();

        // Get admin token
        const token = await getAdminToken();

        // Test API endpoints
        console.log('🌐 Testing API Endpoints...\n');

        await testApiEndpoint('/api/users?page=0&pageSize=10', token);
        console.log('\n' + '='.repeat(60) + '\n');

        await testApiEndpoint('/api/providers?page=0&pageSize=10', token);

        console.log('\n✅ API Test Complete');
        process.exit(0);
    } catch (error) {
        console.error('\n❌ Test failed:', error);
        process.exit(1);
    }
}

main();