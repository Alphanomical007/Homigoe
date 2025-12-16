const admin = require('firebase-admin');

// Initialize with default credentials (assumes user has run 'gcloud auth application-default login' or similar)
// If this fails, we might need a service account key.
admin.initializeApp({
    projectId: 'homigoe-2025',
});

async function grantAdmin() {
    const email = 'admin@homigoe.com';
    console.log(`Looking up user: ${email}...`);

    try {
        const user = await admin.auth().getUserByEmail(email);
        console.log(`Found user ${user.uid}. Setting admin claim...`);

        await admin.auth().setCustomUserClaims(user.uid, {
            admin: true,
            role: 'admin',
            permissions: ['read', 'write', 'delete', 'manage_users', 'manage_providers', 'manage_services', 'manage_orders']
        });

        console.log('✅ SUCCESS: Admin claim set for ' + email);
        console.log('👉 Please LOG OUT and LOG BACK IN on the dashboard to refresh your token.');
    } catch (error) {
        console.error('❌ ERROR:', error.message);
        if (error.code === 'auth/user-not-found') {
            console.error('The user does not exist in the production project. Please sign up or create the user first.');
        } else if (error.message.includes('credential')) {
            console.error('Could not authenticate. Please run: gcloud auth application-default login');
        }
        process.exit(1);
    }
}

grantAdmin();
