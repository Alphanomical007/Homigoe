
import admin from 'firebase-admin';
import * as path from 'path';
import * as fs from 'fs';
import { initializeApp } from 'firebase/app';
import { getAuth, createUserWithEmailAndPassword, signInWithEmailAndPassword } from 'firebase/auth';
import * as dotenv from 'dotenv';
import { Timestamp } from 'firebase-admin/firestore';

// --- INIT ---
const envPath = path.resolve(process.cwd(), '.env.local');
if (fs.existsSync(envPath)) dotenv.config({ path: envPath });

const serviceAccountPath = path.resolve(process.cwd(), 'service-account.json');
try {
    if (!admin.apps.length) {
        const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
        admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
            projectId: 'homigoe-2025'
        });
    }
} catch (e) { console.error(e); process.exit(1); }

const firebaseConfig = {
    apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
    authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN,
    projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
};
const clientApp = initializeApp(firebaseConfig, 'SEED_VAST_QUALITY');
const clientAuth = getAuth(clientApp);
const db = admin.firestore();

// --- VAST SERVICE CATALOG ---
const SERVICE_CATALOG = [
    {
        id: 'cleaning', name: 'Cleaning & Pest Control', icon: 'cleaning_services',
        img: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800',
        services: [
            { name: "Deep Home Cleaning (2 BHK)", price: 2499, dur: 240, desc: "Complete deep cleaning of floor, washroom, fans, and windows." },
            { name: "Overhead Tank Cleaning (500L)", price: 499, dur: 60, desc: "Mechanized draining, scrubbing, and UV sanitization." },
            { name: "Sofa Cleaning (3 Seater)", price: 899, dur: 90, desc: "Shampooing and vacuuming for dust and stain removal." },
            { name: "Bathroom Deep Clean", price: 399, dur: 45, desc: "Scale removal, tile scrubbing, and sanitization." },
            { name: "Kitchen Deep Clean", price: 999, dur: 120, desc: "Oil and grease removal from tiles, cabinets, and stove." },
            { name: "Cockroach Control (2 BHK)", price: 799, dur: 60, desc: "Gel and spray treatment with 3-month warranty." },
            { name: "Termite Control (Per Sqft)", price: 15, dur: 300, desc: "Drilling and chemical filling for long-term protection." }
        ]
    },
    {
        id: 'ac_appliance', name: 'AC & Appliance Repair', icon: 'ac_unit',
        img: 'https://images.unsplash.com/photo-1581094794320-c91bed7828d5?w=800',
        services: [
            { name: "AC Power Jet Service (Split)", price: 599, dur: 60, desc: "Deep cleaning of cooling coil, filters, and drain pipe." },
            { name: "AC Gas Refill (Split)", price: 2399, dur: 45, desc: "R32/R410A gas refill with leak check." },
            { name: "Washing Machine Checkup", price: 199, dur: 30, desc: "Diagnosis of noise, drain, or spin issues." },
            { name: "Refrigerator Gas Refill", price: 1499, dur: 90, desc: "Comprehensive gas charging for cooling issues." },
            { name: "Microwave Repair", price: 349, dur: 45, desc: "Fixing heating coil, panel, or turntable issues." },
            { name: "RO Filter Change", price: 999, dur: 60, desc: "Replacement of sediment and carbon filters." }
        ]
    },
    {
        id: 'electrician', name: 'Electrician', icon: 'electrical_services',
        img: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=800',
        services: [
            { name: "Fan Installation", price: 249, dur: 45, desc: "Assembly and mounting of ceiling fan." },
            { name: "Switch/Socket Replacement", price: 99, dur: 20, desc: "Safety check and replacement of faulty switches." },
            { name: "MCB Fuse Replacement", price: 299, dur: 30, desc: "Fixing frequent tripping issues." },
            { name: "Chandelier Installation", price: 599, dur: 90, desc: "Secure mounting and wiring of decorative lights." },
            { name: "Inverter Setup", price: 499, dur: 60, desc: "Battery connection and load testing." }
        ]
    },
    {
        id: 'plumber', name: 'Plumber', icon: 'plumbing',
        img: 'https://images.unsplash.com/photo-1585704032915-c3400ca199e7?w=800',
        services: [
            { name: "Tap Washer Replacement", price: 149, dur: 20, desc: "Fixing dripping taps." },
            { name: "Blockage Removal", price: 399, dur: 60, desc: "Clearing clogged drains and sinks." },
            { name: "Shower Head Installation", price: 299, dur: 30, desc: "Mounting new shower head and testing flow." },
            { name: "Toilet Flush Repair", price: 449, dur: 45, desc: "Fixing slow fill or leak issues." },
            { name: "Water Pump Installation", price: 799, dur: 90, desc: "Connecting inlet/outlet and electricals." }
        ]
    },
    {
        id: 'carpenter', name: 'Carpenter', icon: 'handyman',
        img: 'https://images.unsplash.com/photo-1610557892470-55d9e80c0bce?w=800',
        services: [
            { name: "Door Lock Repair", price: 349, dur: 45, desc: "Fixing jammed or broken locks." },
            { name: "Furniture Assembly (Bed)", price: 699, dur: 120, desc: "Assembling Queen/King size bed from box." },
            { name: "Curtain Rod Installation", price: 199, dur: 30, desc: "Per window drilling and fixing." },
            { name: "Drawer Repair", price: 249, dur: 40, desc: "Fixing alignment and slider tracks." }
        ]
    },
    {
        id: 'salon_f', name: 'Salon for Women', icon: 'face',
        img: 'https://images.unsplash.com/photo-1560750588-73207b1ef5b8?w=800',
        services: [
            { name: "Fruit Facial", price: 799, dur: 60, desc: "Refreshing facial for glowing skin." },
            { name: "Full Arms + Underarms Waxing", price: 299, dur: 30, desc: "Honey wax for smooth finish." },
            { name: "Pedicure", price: 499, dur: 45, desc: "Relaxing foot soak, scrub, and polish." },
            { name: "Root Touch Up", price: 999, dur: 60, desc: "Ammonia-free color application." }
        ]
    },
    { // Added for "Vastness"
        id: 'smart_home', name: 'Smart Home Automation', icon: 'smart_toy',
        img: 'https://images.unsplash.com/photo-1558002038-1091a1661116?w=800',
        services: [
            { name: "Echo Dot / Google Nest Setup", price: 399, dur: 45, desc: "WiFi config and voice profile setup." },
            { name: "Smart Bulb Configuration", price: 199, dur: 30, desc: "Grouping and app automation." },
            { name: "CCTV Camera Install (Wifi)", price: 499, dur: 60, desc: "Mounting and app pairing." }
        ]
    }
];

// --- REAL USERS ---
const CUSTOMERS = [
    { name: "Aniket Sharma", email: "aniket@homigeo.com", city: "Bangalore", area: "Indiranagar", phone: "+919900011111", bio: "Techie living in a smart home." },
    { name: "Priya Menon", email: "priya@homigeo.com", city: "Mumbai", area: "Bandra", phone: "+919900011112", bio: "Fashion designer." },
    { name: "Rahul Verma", email: "rahul@homigeo.com", city: "Delhi", area: "Saket", phone: "+919900011113", bio: "Runs a startup." },
    { name: "Sneha Roy", email: "sneha@homigeo.com", city: "Kolkata", area: "Salt Lake", phone: "+919900011114", bio: "Professor." },
    { name: "Amit Patel", email: "amit@homigeo.com", city: "Ahmedabad", area: "Vastrapur", phone: "+919900011115", bio: "Business owner." }
];

const PROVIDERS = [
    { name: "Rajesh Electricals", host: "Rajesh Kumar", email: "rajesh@homigeo.com", cat: "electrician", city: "Bangalore", exp: 12, rating: 4.8 },
    { name: "Sunita Cleaning Pro", host: "Sunita Devi", email: "sunita@homigeo.com", cat: "cleaning", city: "Mumbai", exp: 5, rating: 4.9 },
    { name: "Vikram Plumbers", host: "Vikram Singh", email: "vikram@homigeo.com", cat: "plumber", city: "Delhi", exp: 15, rating: 4.6 },
    { name: "WoodWorks by Das", host: "Amit Das", email: "amit_p@homigeo.com", cat: "carpenter", city: "Kolkata", exp: 8, rating: 4.7 },
    { name: "CoolBreeze AC", host: "Mohd. Salman", email: "salman@homigeo.com", cat: "ac_appliance", city: "Bangalore", exp: 6, rating: 4.5 },
    { name: "Glamour Zone", host: "Riya Sen", email: "riya@homigeo.com", cat: "salon_f", city: "Mumbai", exp: 4, rating: 4.9 },
    { name: "TechFix IoT", host: "Karthik R", email: "karthik@homigeo.com", cat: "smart_home", city: "Bangalore", exp: 3, rating: 5.0 }
];

async function safeCreateUser(email: string, pass: string) {
    try { const u = await createUserWithEmailAndPassword(clientAuth, email, pass); return u.user.uid; }
    catch { try { const l = await signInWithEmailAndPassword(clientAuth, email, pass); return l.user.uid; } catch { return null; } }
}

async function seedVastQuality() {
    console.log("🌌 Starting VAST & QUALITY Seeding...");
    let batch = db.batch();

    // 1. Categories & Services (The "Vast" part)
    console.log("   📦 Seeding Catalog...");
    const allServices: any[] = [];

    for (const cat of SERVICE_CATALOG) {
        batch.set(db.collection('serviceCategories').doc(cat.id), {
            id: cat.id, name: cat.name, icon: cat.icon, imageUrl: cat.img,
            isActive: true, description: `Expert ${cat.name} solutions.`
        });

        for (const svc of cat.services) {
            const sId = `svc_${cat.id}_${svc.name.replace(/[^a-zA-Z0-9]/g, '').slice(0, 15)}`;
            const sData = {
                id: sId, name: svc.name, categoryId: cat.id, categoryName: cat.name,
                basePrice: svc.price, basePriceCents: svc.price * 100, currency: 'INR',
                durationMinutes: svc.dur, description: svc.desc,
                isActive: true, rating: 4.5 + Math.random() * 0.4,
                imageUrl: cat.img, totalBookings: Math.floor(Math.random() * 500)
            };
            batch.set(db.collection('services').doc(sId), sData);
            allServices.push(sData);
        }
    }
    await batch.commit(); batch = db.batch();

    // 2. Providers (The Experts)
    console.log("   👷 Seeding Providers...");
    const provDocs: any[] = [];
    for (const p of PROVIDERS) {
        const uid = await safeCreateUser(p.email, 'password123');
        if (!uid) continue;

        // Assign catalog
        const myCatServices = allServices.filter(s => s.categoryId === p.cat);

        const pData = {
            uid, email: p.email, displayName: p.host, businessName: p.name,
            role: 'provider', photoURL: `https://ui-avatars.com/api/?name=${p.host.replace(' ', '+')}&background=random`,
            isVerified: true, isOnline: true, status: 'approved',
            categories: [p.cat],
            serviceCatalog: myCatServices,
            rating: p.rating, reviewCount: Math.floor(Math.random() * 200),
            experienceYears: p.exp, bio: `Professional ${p.cat} expert.`,
            city: p.city, createdAt: Timestamp.now()
        };
        batch.set(db.collection('users').doc(uid), pData);
        batch.set(db.collection('providers').doc(uid), pData);
        provDocs.push(pData);
    }
    await batch.commit(); batch = db.batch();

    // 3. Customers (The Users)
    console.log("   👤 Seeding Customers...");
    const custDocs: any[] = [];
    for (const c of CUSTOMERS) {
        const uid = await safeCreateUser(c.email, 'password123');
        if (!uid) continue;

        const cData = {
            uid, email: c.email, displayName: c.name, role: 'customer',
            phoneNumber: c.phone, photoURL: `https://ui-avatars.com/api/?name=${c.name.replace(' ', '+')}&background=random`,
            isActive: true, createdAt: Timestamp.now(), bio: c.bio,
            savedAddresses: [{ id: 'home', title: 'Home', addressLine1: `123, ${c.area}`, city: c.city, isDefault: true }],
            walletBalance: 2000
        };
        batch.set(db.collection('users').doc(uid), cData);
        batch.set(db.collection('wallets').doc(uid), { id: uid, balance: 2000 });
        custDocs.push(cData);
    }
    await batch.commit(); batch = db.batch();

    // 4. Bookings
    console.log("   📅 Seeding Booking History...");
    for (const c of custDocs) {
        // 5 Bookings each
        for (let i = 0; i < 5; i++) {
            // Pick a random service
            const svc = allServices[Math.floor(Math.random() * allServices.length)];
            // Find provider for this category
            const prov = provDocs.find(p => p.categories.includes(svc.categoryId));
            if (!prov) continue; // Skip if no provider covers this random service (unlikely as we covered all cats)

            const bId = `bk_${c.uid.slice(0, 4)}_${i}`;
            const status = i === 0 ? 'pending' : (i === 1 ? 'confirmed' : 'completed');
            const date = new Date(); date.setDate(date.getDate() - (i * 3));

            const bData = {
                id: bId,
                customerId: c.uid, customerName: c.displayName,
                providerId: prov.uid, providerName: prov.businessName,
                serviceId: svc.id, serviceName: svc.name,
                categoryId: svc.categoryId, categoryName: svc.categoryName,
                status: status,
                pricing: { total: svc.basePrice, subtotal: svc.basePrice, tax: 0, currency: 'INR' },
                price: svc.basePrice,
                scheduledAt: Timestamp.fromDate(date),
                createdAt: Timestamp.fromDate(date),
                address: c.savedAddresses[0].addressLine1,
                paymentStatus: status === 'completed' ? 'paid' : 'pending'
            };
            batch.set(db.collection('bookings').doc(bId), bData);

            // Timeline
            batch.set(db.collection('bookings').doc(bId).collection('timeline').doc(), {
                status: 'created', timestamp: bData.createdAt, description: "Booking Created"
            });
            if (status === 'completed') {
                batch.set(db.collection('bookings').doc(bId).collection('timeline').doc(), {
                    status: 'completed', timestamp: Timestamp.now(), description: "Completed"
                });
            }
        }
    }
    await batch.commit();

    console.log("✅ VAST QUALITY SEED COMPLETE.");
    process.exit(0);
}

seedVastQuality().catch(e => { console.error("FATAL SEED ERROR:", e); process.exit(1); });
