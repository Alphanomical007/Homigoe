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
} catch (e) {
    // If we're already initialized or similar error, just warn. 
    // Or if running via `firebase functions:shell` it might already be init.
    console.warn("Init Check:", e);
}

const firebaseConfig = {
    apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
    authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN,
    projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
};
const clientApp = initializeApp(firebaseConfig, 'SEED_VAST_QUALITY');
const clientAuth = getAuth(clientApp);
const db = admin.firestore();

// --- VAST SERVICE CATALOG ---
// --- RICH SERVICE CATALOG WITH SUB-CATEGORIES ---
const SERVICE_CATALOG = [
    {
        id: 'cleaning',
        name: 'Cleaning & Pest Control',
        icon: 'cleaning_services',
        img: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
        subGroups: [
            {
                name: "Home Cleaning",
                services: [
                    { name: "Deep Home Cleaning (2 BHK)", price: 2999, dur: 240, desc: "A thorough top-to-bottom cleaning of your home, including deep cleaning of bathrooms, kitchen, floor scrubbing, and dusting of all surfaces. We use industry-grade machines and eco-friendly chemicals.", img: "https://images.unsplash.com/photo-1584622050111-993a426fbf0a?w=800&q=80" },
                    { name: "Deep Home Cleaning (3 BHK)", price: 3999, dur: 300, desc: "Comprehensive deep cleaning for larger 3 BHK homes. Includes balcony cleaning, utility area detailing, and mechanized floor scrubbing for a spotless finish.", img: "https://images.unsplash.com/photo-1527513972458-86d91f77854f?w=800&q=80" },
                    { name: "Kitchen Deep Cleaning", price: 1099, dur: 120, desc: "Degreasing and stain removal from chimney, hob, exhaust fans, and cabinets/trolleys. We make your kitchen oil-free and sanitized.", img: "https://images.unsplash.com/photo-1556911220-bff31c812dba?w=800&q=80" },
                    { name: "Bathroom Deep Cleaning", price: 599, dur: 60, desc: "Descaling of taps and showers, acid wash for tiles, closet sanitization, and mirror polishing to make your bathroom sparkle.", img: "https://images.unsplash.com/photo-1584622050111-993a426fbf0a?w=800&q=80" }
                ]
            },
            {
                name: "Pest Control",
                services: [
                    { name: "Cockroach Control (2 BHK)", price: 899, dur: 45, desc: "Advanced gel-baiting and spray treatment to eliminate cockroaches and ants at source. Safe for pets and kids.", img: "https://images.unsplash.com/photo-1636137683935-77983636f33d?q=80&w=800" },
                    { name: "Termite Treatment (Per Sqft)", price: 12, dur: 180, desc: "Long-term protection against termites using 'Drill-Fill-Seal' technique. 5-year warranty included.", img: "https://plus.unsplash.com/premium_photo-1661962360242-736025178385?w=800&q=80" }
                ]
            },
            {
                name: "Fabric & Upholstery",
                services: [
                    { name: "Sofa Cleaning (3 Seater)", price: 999, dur: 90, desc: "Dry foam shampooing and vacuuming to remove dust, allergens, and stains from your sofa upholstery.", img: "https://images.unsplash.com/photo-1540574163026-643ea20ade25?w=800&q=80" }
                ]
            }
        ]
    },
    {
        id: 'appliance',
        name: 'Appliance Repair',
        icon: 'ac_unit',
        img: 'https://images.unsplash.com/photo-1581094794320-c91bed7828d5?w=800&q=80',
        subGroups: [
            {
                name: "AC Services",
                services: [
                    { name: "AC Power Jet Service (Split)", price: 699, dur: 60, desc: "High-pressure jet cleaning of indoor cooling coils and outdoor condenser unit for improved cooling efficiency.", img: "https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800&q=80" },
                    { name: "AC Gas Refill (Split)", price: 2499, dur: 60, desc: "Complete gas top-up (R32/R410A) including leak identification and fixing minor leaks.", img: "https://images.unsplash.com/photo-1621905252472-94301a742fa8?w=800&q=80" }
                ]
            },
            {
                name: "Kitchen Appliances",
                services: [
                    { name: "Refrigerator Checkup", price: 249, dur: 45, desc: "Expert diagnosis for cooling issues, noise, or water leakage in your refrigerator.", img: "https://images.unsplash.com/photo-1571175443880-49e1d58b794a?w=800&q=80" },
                    { name: "Microwave Repair", price: 399, dur: 60, desc: "Repair of heating element, keypad, or turntable issues for all major brands.", img: "https://images.unsplash.com/photo-1590757276412-1f74fa267b2d?w=800&q=80" },
                    { name: "RO Water Purifier Service", price: 699, dur: 60, desc: "Filter replacement, membrane cleaning, and TDS check for safe drinking water.", img: "https://images.unsplash.com/photo-1585785002476-c2dfdfc61093?w=800&q=80" }
                ]
            },
            {
                name: "Washing Machine",
                services: [
                    { name: "Washing Machine Repair", price: 499, dur: 60, desc: "Diagnostic and repair for front load and top load washing machines.", img: "https://images.unsplash.com/photo-1626806775351-538af710a40b?w=800&q=80" }
                ]
            }
        ]
    },
    {
        id: 'electrician',
        name: 'Electrician',
        icon: 'electrical_services',
        img: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=800&q=80',
        subGroups: [
            {
                name: "Installation & Setup",
                services: [
                    { name: "Fan Installation", price: 249, dur: 30, desc: "Assembly and secure ceiling mounting of fans with vibration check.", img: "https://images.unsplash.com/photo-1615873968403-89e068629265?w=800&q=80" },
                    { name: "TV Wall Mounting", price: 499, dur: 60, desc: "Secure wall mounting for LED/LCD TVs up to 55 inches using heavy-duty brackets.", img: "https://images.unsplash.com/photo-1593784991095-a20506948430?w=800&q=80" }
                ]
            },
            {
                name: "Repairs",
                services: [
                    { name: "Switchboard Repair", price: 149, dur: 30, desc: "Diagnosing and fixing faulty switches, sockets, or regulators.", img: "https://images.unsplash.com/photo-1558235222-6b9f298818f2?w=800&q=80" },
                    { name: "MCB / Fuse Replacement", price: 299, dur: 30, desc: "Replacement of burnt or faulty MCBs to restore power safely.", img: "https://images.unsplash.com/photo-1563853177-38038c1a63c9?w=800&q=80" }
                ]
            }
        ]
    },
    {
        id: 'plumber',
        name: 'Plumber',
        icon: 'plumbing',
        img: 'https://images.unsplash.com/photo-1585704032915-c3400ca199e7?w=800&q=80',
        subGroups: [
            {
                name: "Bath Fittings",
                services: [
                    { name: "Tap Repair / Replacement", price: 199, dur: 30, desc: "Fixing dripping taps or installing new faucets with leak-proof sealing.", img: "https://images.unsplash.com/photo-1584622050111-993a426fbf0a?w=800&q=80" },
                    { name: "Shower Installation", price: 349, dur: 45, desc: "Installation of wall or overhead showers with flow testing.", img: "https://images.unsplash.com/photo-1520120197779-798c8c5c7d0e?w=800&q=80" }
                ]
            },
            {
                name: "Drainage & Pipes",
                services: [
                    { name: "Blockage Removal", price: 499, dur: 60, desc: "Clearing clogged washbasins, sinks, or bathroom drains using professional tools.", img: "https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=800&q=80" }
                ]
            }
        ]
    },
    {
        id: 'carpentry',
        name: 'Carpentry',
        icon: 'carpenter',
        img: 'https://images.unsplash.com/photo-1610555356070-d0efb6505f81?w=800&q=80',
        subGroups: [
            {
                name: "Repair & Fixes",
                services: [
                    { name: "Door Lock Repair", price: 349, dur: 45, desc: "Repairing stuck locks or aligning door bolts for smooth operation.", img: "https://images.unsplash.com/photo-1516960249265-5d46101ec2b2?w=800&q=80" },
                    { name: "Furniture Repair", price: 599, dur: 60, desc: "Fixing wobbly legs, loose joints, or broken hinges on wooden furniture.", img: "https://images.unsplash.com/photo-1595166669917-744318356c9a?w=800&q=80" }
                ]
            },
            {
                name: "New Installation",
                services: [
                    { name: "Door Installation", price: 999, dur: 120, desc: "Installation of new wooden doors with proper alignment and fitting of basic hardware.", img: "https://images.unsplash.com/photo-1533090161767-e6ffed986c88?w=800&q=80" }
                ]
            }
        ]
    },
    {
        id: 'painting',
        name: 'Painting & Waterproofing',
        icon: 'format_paint',
        img: 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?w=800&q=80',
        subGroups: [
            {
                name: "House Painting",
                services: [
                    { name: "Room Painting (Per Room)", price: 3499, dur: 480, desc: "Fresh coat of tractor emulsion paint for a 10x10 room (2 coats). Wall putty touchups included.", img: "https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=800&q=80" },
                    { name: "Wall Texture (Per Wall)", price: 1999, dur: 240, desc: "Designer texture application for a feature wall to enhance aesthetics.", img: "https://images.unsplash.com/photo-1560185007-c5ca9d2c014d?w=800&q=80" }
                ]
            },
            {
                name: "Waterproofing",
                services: [
                    { name: "Bathroom Waterproofing", price: 2999, dur: 360, desc: "Dr. Fixit coating for bathroom floors to prevent seepage and leakage.", img: "https://images.unsplash.com/photo-1632759846663-74b8398b79f8?w=800&q=80" }
                ]
            }
        ]
    }
];



// --- PROMOTIONS ---
const PROMOTIONS = [
    {
        id: 'promo_christmas_sale',
        title: 'Christmas Mega Sale',
        subtitle: 'Up to 60% OFF on Deep Cleaning',
        imageUrl: 'https://images.unsplash.com/photo-1543589077-47d81606c1bf?w=800&q=80',
        backgroundColor: '#D32F2F', // Red
        actionUrl: 'cleaning',
        actionType: 'category',
        displayOrder: 1,
        isActive: true,
        isVideo: false
    },
    {
        id: 'promo_ac_service',
        title: 'Expert AC Service',
        subtitle: 'Get ready for summer early!',
        imageUrl: 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800&q=80',
        backgroundColor: '#1976D2', // Blue
        actionUrl: 'appliance',
        actionType: 'category',
        displayOrder: 2,
        isActive: true,
        isVideo: false
    },
    {
        id: 'promo_new_year',
        title: 'New Year Fresh Start',
        subtitle: 'Paint your home, paint your dreams.',
        imageUrl: 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=800&q=80',
        backgroundColor: '#FFA000', // Amber
        actionUrl: 'painting',
        actionType: 'category',
        displayOrder: 3,
        isActive: true,
        isVideo: false
    }
];

// --- REAL USERS ---
const CUSTOMERS = [
    { name: "Aniket Saha", email: "aniket@homigoe.com", city: "Bangalore", area: "Indiranagar", phone: "+919876543210", bio: "Tech enthusiast and home automation lover. Testing all features." },
    { name: "Aniket Sharma", email: "aniket@homigeo.com", city: "Bangalore", area: "Indiranagar", phone: "+919900011111", bio: "Techie living in a smart home." },
    { name: "Priya Menon", email: "priya@homigeo.com", city: "Mumbai", area: "Bandra", phone: "+919900011112", bio: "Fashion designer." },
    { name: "Rahul Verma", email: "rahul@homigeo.com", city: "Delhi", area: "Saket", phone: "+919900011113", bio: "Runs a startup." },
    { name: "Sneha Roy", email: "sneha@homigeo.com", city: "Kolkata", area: "Salt Lake", phone: "+919900011114", bio: "Professor." },
    { name: "Amit Patel", email: "amit@homigeo.com", city: "Ahmedabad", area: "Vastrapur", phone: "+919900011115", bio: "Business owner." }
];

const CITY_COORDS: Record<string, { lat: number, lng: number }> = {
    "Bangalore": { lat: 12.9716, lng: 77.5946 },
    "Mumbai": { lat: 19.0760, lng: 72.8777 },
    "Delhi": { lat: 28.7041, lng: 77.1025 },
    "Kolkata": { lat: 22.5726, lng: 88.3639 },
    "Ahmedabad": { lat: 23.0225, lng: 72.5714 }
};

const BOOKING_NOTES = [
    "Please call before arriving.",
    "Gate is locked, use intercom.",
    "Beware of dog.",
    "Service lift available in block B.",
    "Bring extra cleaning supplies if possible.",
    "Need invoice with GST number.",
    "Doorbell is not working, please knock.",
    "Please come at the exact time.",
    "Leave package at security if I am not home.",
    "Emergency repair, please hurry."
];

// Updated PROVIDERS with multiple categories support
const PROVIDERS = [
    {
        name: "Protush Provider", host: "Protush", email: "protush@homigoe.com",
        categories: ["cleaning", "pest_control"],
        city: "Bangalore", exp: 7, rating: 4.8,
        description: "Expert in home deep cleaning and pest control services with 7 years of experience utilizing eco-friendly chemicals.",
        documents: { "Business Proof": "https://via.placeholder.com/150", "ID Card": "https://via.placeholder.com/150" },
        bio: "Dedicated to providing a spotless and pest-free environment for my clients."
    },
    {
        name: "Rajesh Electricals", host: "Rajesh Kumar", email: "rajesh@homigoe.com",
        categories: ["electrician", "smart_home"],
        city: "Bangalore", exp: 12, rating: 4.8,
        description: "Certified electrician specializing in smart home installations and complex wiring repairs.",
        documents: { "License": "https://via.placeholder.com/150" },
        bio: "Lighting up homes safely and efficiently for over a decade."
    },
    {
        name: "Sunita Cleaning Pro", host: "Sunita Devi", email: "sunita@homigoe.com",
        categories: ["cleaning"],
        city: "Mumbai", exp: 5, rating: 4.9,
        description: "Top-rated cleaning professional known for attention to detail and reliable service.",
        documents: { "ID Proof": "https://via.placeholder.com/150" },
        bio: "I take pride in my work and leave every home sparkling clean."
    },
    {
        name: "Vikram Plumbers", host: "Vikram Singh", email: "vikram@homigoe.com",
        categories: ["plumber"],
        city: "Delhi", exp: 15, rating: 4.6,
        description: "Master plumber for all your leakage and fitting needs.",
        documents: { "Trade Certificate": "https://via.placeholder.com/150" },
        bio: "Solving plumbing nuances with years of practical experience."
    },
    {
        name: "WoodWorks by Das", host: "Amit Das", email: "amit_p@homigoe.com",
        categories: ["carpentry"],
        city: "Kolkata", exp: 8, rating: 4.7,
        description: "Custom carpentry and furniture repair services.",
        documents: { "Skill Card": "https://via.placeholder.com/150" },
        bio: "Turning wood into works of art for your home."
    },
    {
        name: "CoolBreeze AC", host: "Mohd. Salman", email: "salman@homigoe.com",
        categories: ["appliance", "ac_appliance"],
        city: "Bangalore", exp: 6, rating: 4.5,
        description: "Specialist in AC and refrigerator repairs.",
        documents: { "Course Cert": "https://via.placeholder.com/150" },
        bio: "Keeping you cool and your food fresh."
    },
    {
        name: "TechFix IoT", host: "Karthik R", email: "karthik@homigoe.com",
        categories: ["smart_home", "electrician"],
        city: "Bangalore", exp: 3, rating: 5.0,
        description: "Modern IoT solutions for smart living.",
        documents: { "Degree": "https://via.placeholder.com/150" },
        bio: "Tech-savvy electrician for the modern home."
    },
    {
        name: "Amit Pending", host: "Amit Kumar", email: "amit.pending@homigoe.com",
        categories: ["painting"],
        city: "Bangalore", exp: 2, rating: 0, status: 'Pending Approval',
        bio: "New painter in town looking for work.",
        description: "Aspiring painter with a keen eye for color.",
        documents: {
            "Identity Proof": "https://via.placeholder.com/150",
            "Business License": "https://via.placeholder.com/150"
        }
    }
];

async function safeCreateUser(email: string, pass: string) {
    try { const u = await createUserWithEmailAndPassword(clientAuth, email, pass); return u.user.uid; }
    catch { try { const l = await signInWithEmailAndPassword(clientAuth, email, pass); return l.user.uid; } catch { return null; } }
}

async function clearData() {
    console.log("🧹 Clearing old data...");
    const collections = ['services', 'categories', 'serviceCategories', 'bookings', 'wallets', 'providers', 'users', 'promotions', 'config'];

    for (const col of collections) {
        const snapshot = await db.collection(col).get();
        if (snapshot.size === 0) continue;

        const batch = db.batch();
        snapshot.docs.forEach(doc => batch.delete(doc.ref));
        await batch.commit();
        console.log(`   - Cleared ${col}`);

        // Also clear subcollections for categories if any (recursive delete is better but manual for now)
        if (col === 'categories') {
            for (const doc of snapshot.docs) {
                const subcats = await doc.ref.collection('subcategories').get();
                if (subcats.size > 0) {
                    const hBatch = db.batch();
                    subcats.docs.forEach(h => hBatch.delete(h.ref));
                    await hBatch.commit();
                }
            }
        }

    }
}

async function seedVastQuality() {
    await clearData();
    console.log("🌌 Starting VAST & RICH QUALITY Seeding...");
    let batch = db.batch();

    // 1. Categories & Services (The "Vast" part)
    console.log("   📦 Seeding Catalog...");
    const allServices: any[] = [];

    for (const cat of SERVICE_CATALOG) {
        const subCats = cat.subGroups.map(sg => sg.name);
        batch.set(db.collection('categories').doc(cat.id), {
            id: cat.id, name: cat.name, icon: cat.icon, imageUrl: cat.img,
            isActive: true, description: `Expert ${cat.name} solutions.`,
            subCategories: subCats
        }, { merge: true });

        // 2. Headings (Sub-categories) & Linked Services
        for (let i = 0; i < cat.subGroups.length; i++) {
            const sub = cat.subGroups[i];
            const headingId = sub.name.toLowerCase().replace(/\s+/g, '_');

            // Create Heading Doc in sub-collection
            batch.set(db.collection('categories').doc(cat.id).collection('subcategories').doc(headingId), {
                id: headingId,
                name: sub.name,
                order: i,
                isActive: true,
                description: `Professional ${sub.name} services`,
                imageUrl: cat.img,
                highlights: ["Trusted Pros", "Best Prices"]
            }, { merge: true });

            // Create Services linked to this Heading
            for (const svc of sub.services) {
                const sId = `svc_${cat.id}_${svc.name.replace(/[^a-zA-Z0-9]/g, '').slice(0, 15)}`.toLowerCase();

                // Add rich description and details
                const fullDesc = svc.desc.length > 50 ? svc.desc : `${svc.desc} Includes professional tools, safety validation, and satisfaction guarantee. Best in class service for ${sub.name}.`;

                // Create Variants
                const basePrice = svc.price;
                const variants = [
                    { id: 'v1', name: 'Standard', price: basePrice, durationMinutes: svc.dur, isDefault: true, sortOrder: 0 },
                    { id: 'v2', name: 'Premium', price: Math.round(basePrice * 1.5), durationMinutes: Math.round(svc.dur * 1.25), description: "Includes premium materials & extended warranty", isDefault: false, sortOrder: 1 }
                ];

                const sData = {
                    id: sId,
                    name: svc.name, // Required for booking seeding logic
                    serviceName: svc.name,
                    detailedDescription: fullDesc, // key for client app
                    description: svc.desc, // fallback
                    basePriceCents: svc.price * 100, // Client expects cents
                    basePrice: svc.price,
                    priceModel: 'fixed',
                    currency: 'INR',
                    categoryId: cat.id,
                    headingId: headingId, // Link to sub-category
                    categoryName: cat.name,
                    isActive: true,
                    averageRating: 4.5 + Math.random() * 0.4,
                    totalBookings: Math.floor(Math.random() * 200) + 50,
                    estimatedDurationMinutes: svc.dur,
                    icon: cat.icon,
                    imageUrl: svc.img || cat.img, // Use specific service image or fallback
                    searchTokens: svc.name.toLowerCase().split(' '),
                    ratingBands: ["4.0+", "4.5+"],
                    badges: ["Popular", "Safe"],
                    includes: ["Consultation", "Service", "Cleanup"],
                    tags: ["popular", cat.id, sub.name.toLowerCase()],
                    variants: variants // Added Variants
                };

                // Push to global services collection
                batch.set(db.collection('services').doc(sId), sData, { merge: true });
                allServices.push({ ...sData, categoryId: cat.id });
            }
        }
    }
    await batch.commit(); batch = db.batch();

    // 2. Providers (The Experts)
    console.log("   👷 Seeding Providers...");
    const provDocs: any[] = [];
    for (const p of PROVIDERS) {
        const uid = await safeCreateUser(p.email, 'password123');
        if (!uid) continue;

        // Assign catalog based on multiple categories
        const myCatServices = allServices.filter(s => p.categories.includes(s.categoryId));

        // Use the first category as the primary one for logic that needs single cat, or just store the array
        const primaryCat = p.categories[0];

        const pData = {
            uid, email: p.email, displayName: p.host, businessName: p.name,
            role: 'provider', photoURL: `https://ui-avatars.com/api/?name=${p.host.replace(' ', '+')}&background=random`,
            isVerified: p.status !== 'Pending Approval', isOnline: true, status: p.status || 'Active',
            categories: p.categories, // Storing array
            serviceCatalog: myCatServices,
            rating: p.rating, reviewCount: Math.floor(Math.random() * 200),
            experienceYears: p.exp, bio: `Professional ${p.categories.join(' & ')} expert.`,
            city: p.city, createdAt: Timestamp.now(),
            latitude: CITY_COORDS[p.city]?.lat || 12.9716,
            longitude: CITY_COORDS[p.city]?.lng || 77.5946,
            address: {
                addressLine1: `123, Somewhere in ${p.city}`,

            }
        };
        batch.set(db.collection('users').doc(uid), pData, { merge: true });
        batch.set(db.collection('providers').doc(uid), pData, { merge: true });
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
        batch.set(db.collection('users').doc(uid), cData, { merge: true });
        batch.set(db.collection('wallets').doc(uid), { id: uid, balance: 2000 }, { merge: true });
        custDocs.push(cData);
    }
    await batch.commit(); batch = db.batch();

    // 4. Bookings
    console.log("   📅 Seeding Booking History...");
    if (allServices.length === 0) {
        console.error("❌ CRITICAL: No services found in allServices! Catalog seeding failed or empty.");
    } else {
        console.log(`   ℹ️ allServices count: ${allServices.length}`);
    }

    for (const c of custDocs) {
        // 5 Bookings each
        for (let i = 0; i < 5; i++) {
            try {
                // Pick a random service
                const svc = allServices[Math.floor(Math.random() * allServices.length)];
                if (!svc) {
                    console.warn("   ⚠️ Warning: Random service selection returned undefined.");
                    continue;
                }
                // Find provider for this category
                const prov = provDocs.find(p => p.categories.includes(svc.categoryId));
                if (!prov) continue; // No provider for this service category

                const bId = `bk_${c.uid.slice(0, 4)}_${i}`;
                const status = i === 0 ? 'pending' : (i === 1 ? 'confirmed' : 'completed');
                const date = new Date(); date.setDate(date.getDate() - (i * 3));

                const isCompleted = status === 'completed';
                const basePrice = svc.basePrice;
                const tax = Math.round(basePrice * 0.18);
                const total = basePrice + tax;

                // Random location jitter
                const cityCenter = CITY_COORDS[c.city] || CITY_COORDS["Bangalore"];
                const location = {
                    latitude: cityCenter.lat + (Math.random() - 0.5) * 0.05,
                    longitude: cityCenter.lng + (Math.random() - 0.5) * 0.05
                };

                const note = BOOKING_NOTES[Math.floor(Math.random() * BOOKING_NOTES.length)];

                const bData = {
                    id: bId,
                    customerId: c.uid, customerName: c.displayName,
                    providerId: prov.uid, providerName: prov.businessName,
                    serviceId: svc.id, serviceName: svc.name,
                    categoryId: svc.categoryId, categoryName: svc.categoryName,
                    status: status,
                    pricing: { total, subtotal: basePrice, tax, currency: 'INR' },
                    price: total,
                    location,
                    description: note,
                    scheduledAt: Timestamp.fromDate(date),
                    createdAt: Timestamp.fromDate(date),
                    updatedAt: isCompleted ? Timestamp.now() : Timestamp.fromDate(date),
                    address: c.savedAddresses[0].addressLine1,
                    paymentStatus: isCompleted ? 'paid' : 'pending',
                    specialInstructions: note
                };
                batch.set(db.collection('bookings').doc(bId), bData, { merge: true });

                // Timeline
                batch.set(db.collection('bookings').doc(bId).collection('timeline').doc(), {
                    status: 'created', timestamp: bData.createdAt, description: "Booking Created"
                });
                if (status === 'completed') {
                    batch.set(db.collection('bookings').doc(bId).collection('timeline').doc(), {
                        status: 'completed', timestamp: Timestamp.now(), description: "Completed"
                    });
                }
            } catch (err) {
                console.error(`Error in booking loop for customer ${c.displayName}:`, err);
            }
        }
    }
    await batch.commit();
    batch = db.batch();

    // 5. Config (The Christmas Magic)
    console.log("   🎄 Seeding Christmas Config...");
    batch.set(db.collection('config').doc('global'), {
        themeMode: 'christmas',
        snowEnabled: true,
        maintenanceMode: false,
        minVersion: '1.0.0'
    }, { merge: true });

    // 6. Promotions
    console.log("   🏷️ Seeding Promotions...");
    for (const p of PROMOTIONS) {
        batch.set(db.collection('promotions').doc(p.id), { ...p, createdAt: Timestamp.now() }, { merge: true });
    }
    await batch.commit();

    console.log("✅ VAST & RICH QUALITY SEED COMPLETE.");
    process.exit(0);
}

seedVastQuality().catch(e => {
    console.error("FATAL SEED ERROR DETAILS:", JSON.stringify(e, Object.getOwnPropertyNames(e), 2));
    process.exit(1);
});
