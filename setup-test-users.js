const admin = require('firebase-admin');

// Connect to Firebase Emulator
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';

// Initialize Firebase Admin SDK
admin.initializeApp({ projectId: 'demo-homigo' });

const auth = admin.auth();
const firestore = admin.firestore();

async function setupUsers() {
  console.log('🔥 Setting up test users in Firebase Emulator...\n');

  try {
    // Create Admin User
    console.log('[1/3] Creating admin user...');
    const adminUser = await auth.createUser({
      email: 'admin@homigo.com',
      password: 'Admin123!',
      uid: 'admin-001',
      displayName: 'Admin User',
      emailVerified: true,
    });
    await auth.setCustomUserClaims('admin-001', { admin: true });
    
    // Create admin profile in Firestore
    await firestore.collection('users').doc('admin-001').set({
      uid: 'admin-001',
      email: 'admin@homigo.com',
      displayName: 'Admin User',
      role: 'admin',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    
    console.log('✅ Admin user created');
    console.log('   Email: admin@homigo.com');
    console.log('   Password: Admin123!');
    console.log('   Custom Claim: { admin: true }\n');

    // Create Provider User
    console.log('[2/3] Creating provider user...');
    const providerUser = await auth.createUser({
      email: 'provider@homigo.com',
      password: 'Provider123!',
      uid: 'provider-001',
      displayName: "John's Cleaning Services",
      emailVerified: true,
    });
    await auth.setCustomUserClaims('provider-001', { 
      provider: true, 
      providerId: 'provider-001' 
    });
    
    // Create provider profile in Firestore
    await firestore.collection('providers').doc('provider-001').set({
      uid: 'provider-001',
      email: 'provider@homigo.com',
      displayName: "John's Cleaning Services",
      businessName: "John's Cleaning Services",
      phoneNumber: '+1234567890',
      status: 'active',
      rating: 4.8,
      totalReviews: 127,
      totalBookings: 243,
      services: ['house-cleaning', 'deep-cleaning', 'office-cleaning'],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    
    console.log('✅ Provider user created');
    console.log('   Email: provider@homigo.com');
    console.log('   Password: Provider123!');
    console.log('   Custom Claim: { provider: true, providerId: "provider-001" }\n');

    // Create Customer User
    console.log('[3/3] Creating customer user...');
    const customerUser = await auth.createUser({
      email: 'customer@homigo.com',
      password: 'Customer123!',
      uid: 'customer-001',
      displayName: 'Jane Doe',
      emailVerified: true,
    });
    
    // Create customer profile in Firestore
    await firestore.collection('users').doc('customer-001').set({
      uid: 'customer-001',
      email: 'customer@homigo.com',
      displayName: 'Jane Doe',
      phoneNumber: '+1987654321',
      role: 'customer',
      addresses: [
        {
          id: 'address-001',
          label: 'Home',
          line1: '123 Main Street',
          line2: 'Apt 4B',
          city: 'Mountain View',
          state: 'California',
          postalCode: '94043',
          country: 'United States',
          isDefault: true,
        }
      ],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    
    console.log('✅ Customer user created');
    console.log('   Email: customer@homigo.com');
    console.log('   Password: Customer123!');
    console.log('   No custom claims\n');

    // Create some sample services
    console.log('[Bonus] Creating sample services...');
    
    const services = [
      {
        id: 'service-001',
        name: 'House Cleaning',
        providerId: 'provider-001',
        providerName: "John's Cleaning Services",
        category: 'cleaning',
        description: 'Professional house cleaning service including all rooms, kitchen, and bathrooms',
        price: 89.99,
        duration: 120, // minutes
        rating: 4.8,
        totalReviews: 45,
        images: [],
        isActive: true,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      {
        id: 'service-002',
        name: 'Deep Cleaning',
        providerId: 'provider-001',
        providerName: "John's Cleaning Services",
        category: 'cleaning',
        description: 'Thorough deep cleaning including carpets, windows, and hard-to-reach areas',
        price: 149.99,
        duration: 240, // minutes
        rating: 4.9,
        totalReviews: 32,
        images: [],
        isActive: true,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      {
        id: 'service-003',
        name: 'Office Cleaning',
        providerId: 'provider-001',
        providerName: "John's Cleaning Services",
        category: 'cleaning',
        description: 'Professional office cleaning for commercial spaces',
        price: 199.99,
        duration: 180, // minutes
        rating: 4.7,
        totalReviews: 28,
        images: [],
        isActive: true,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      },
    ];
    
    for (const service of services) {
      await firestore.collection('services').doc(service.id).set(service);
      console.log(`   ✓ Created service: ${service.name}`);
    }
    
    console.log('\n🎉 Setup complete! All test users and sample data created.\n');
    console.log('📋 Test Credentials Summary:');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('Admin Panel (http://localhost:3000)');
    console.log('  Email:    admin@homigo.com');
    console.log('  Password: Admin123!');
    console.log('');
    console.log('Provider App (Flutter)');
    console.log('  Email:    provider@homigo.com');
    console.log('  Password: Provider123!');
    console.log('');
    console.log('Customer App (Flutter)');
    console.log('  Email:    customer@homigo.com');
    console.log('  Password: Customer123!');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('\n🔥 Open Firebase Emulator UI: http://localhost:4000');
    console.log('   Go to Authentication tab to view all users');
    console.log('   Go to Firestore tab to view all data\n');

  } catch (error) {
    if (error.code === 'auth/email-already-exists') {
      console.log('\n⚠️  Users already exist in emulator.');
      console.log('   To reset, restart the Firebase Emulator.\n');
    } else {
      console.error('❌ Error creating users:', error);
    }
  }

  process.exit(0);
}

// Run the setup
setupUsers();
