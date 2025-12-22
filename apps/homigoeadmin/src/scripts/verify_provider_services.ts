
import { Timestamp } from 'firebase-admin/firestore';

import { initAdminOrThrow } from './_init_admin';

const { db, projectId } = initAdminOrThrow();
console.log(`✅ Admin Initialized (projectId: ${projectId})`);

async function verifyProviderServices() {
    console.log("🔍 Verifying Provider Services...");

    // Check 'users' collection for providers
    console.log("Checking 'users' collection for role='provider'...");
    const usersSnapshot = await db.collection('users').where('role', '==', 'provider').get();

    console.log(`Found ${usersSnapshot.size} providers in 'users'.`);

    if (usersSnapshot.empty) {
        console.log("⚠️ No providers found in 'users' collection.");
    } else {
        usersSnapshot.docs.forEach((doc, index) => {
            const data = doc.data();
            console.log(`\n[${index + 1}] Provider: ${data.displayName || data.name} (${doc.id})`);

            const services = data.services;
            const serviceCatalog = data.serviceCatalog;

            console.log(`   - services (List<String>): ${services ? JSON.stringify(services) : 'UNDEFINED'}`);
            console.log(`   - serviceCatalog (List<Map>): ${serviceCatalog ? `Array[${serviceCatalog.length}]` : 'UNDEFINED'}`);

            if (serviceCatalog && serviceCatalog.length > 0) {
                console.log(`   - First Item: ${JSON.stringify(serviceCatalog[0]).substring(0, 100)}...`);
            } else {
                console.log("   ⚠️ serviceCatalog is EMPTY or undefined.");
            }
        });
    }

    console.log("\n---------------------------------------------------\n");

    // Check legacy 'providers' collection just in case
    console.log("Checking 'providers' collection...");
    const provSnapshot = await db.collection('providers').get();
    console.log(`Found ${provSnapshot.size} docs in 'providers'.`);
    if (!provSnapshot.empty) {
        provSnapshot.docs.slice(0, 3).forEach((doc, index) => {
            const data = doc.data();
            console.log(`\n[Legacy Prov ${index + 1}] ${data.displayName || data.name}`);
            console.log(`   - serviceCatalog: ${data.serviceCatalog ? `Array[${data.serviceCatalog.length}]` : 'UNDEFINED'}`);
        });
    }
}

verifyProviderServices().then(() => {
    console.log("\n✅ Verification Complete.");
    process.exit(0);
}).catch(e => {
    console.error("❌ Error:", e);
    process.exit(1);
});
