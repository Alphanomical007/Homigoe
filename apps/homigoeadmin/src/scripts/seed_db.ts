import admin from 'firebase-admin';
import { Timestamp } from 'firebase-admin/firestore';

import { initAdminOrThrow } from './_init_admin';

// --- SEED MODE (defaults to safe demo) ---
// SEED_MODE=demo (default): seeds a small, presentation-ready dataset.
// SEED_MODE=full: enables bulk synthetic users/providers.
// SEED_CLEAR_AUTH=1: additionally clears seeded Auth users (opt-in only).
// SEED_CLEAR_DATA=0: skips Firestore data clearing.
const SEED_MODE = (process.env.SEED_MODE ?? 'demo').toLowerCase();
const IS_FULL_SEED = SEED_MODE === 'full';
const SHOULD_CLEAR_AUTH = process.env.SEED_CLEAR_AUTH === '1';
const SHOULD_CLEAR_DATA = process.env.SEED_CLEAR_DATA !== '0';

const seedUidFromEmail = (email: string) => {
    // Stable UID for demo accounts; must be <= 128 chars.
    // Keep enough entropy to avoid collisions for our small demo set.
    const normalized = email.toLowerCase().trim();
    const safe = normalized.replace(/[^a-z0-9]/g, '_');
    return `seed_${safe}`.slice(0, 96);
};

const { db, auth, projectId } = initAdminOrThrow();
console.log(`✅ Admin Initialized (projectId: ${projectId})`);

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
    { name: "Aniket Saha", email: "aniket@homigoe.com", city: "Kolkata", area: "Salt Lake, Sector V", phone: "+919876543210", bio: "Tech enthusiast and home automation lover. Testing all features." },
    // Demo-ready additional customers (keep this list short)
    { name: "Priya Menon", email: "priya@homigoe.com", city: "Kolkata", area: "Ballygunge", phone: "+919900011112", bio: "Fashion designer." }
];

// --- GENERATE EXTRA KOLKATA CUSTOMERS ---
if (IS_FULL_SEED) {
    for (let i = 1; i <= 10; i++) {
        CUSTOMERS.push({
            name: `Kolkata User ${i}`,
            email: `user.kol.${i}@homigoe.com`,
            city: "Kolkata",
            area: `Sector ${i}`,
            phone: `+9190000000${i.toString().padStart(2, '0')}`,
            bio: "Kolkata resident testing services."
        });
    }
}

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

type ProviderSeed = {
    name: string;
    host: string;
    email: string;
    categories: string[];
    city: string;
    exp: number;
    rating: number;
    description: string;
    documents: Record<string, string>;
    bio?: string;
    status?: string;
};

type SeedService = {
    id: string;
    name: string;
    categoryId: string;
    categoryName: string;
    basePrice: number;
    [key: string]: unknown;
};

type SeedProviderDoc = {
    uid: string;
    businessName: string;
    categories: string[];
    [key: string]: unknown;
};

type SeedCustomerDoc = {
    uid: string;
    email: string;
    displayName: string;
    city: string;
    savedAddresses: Array<{ addressLine1: string; [key: string]: unknown }>;
    [key: string]: unknown;
};

type FirebaseAuthErrorLike = { code?: unknown };

const getErrorCode = (err: unknown): string | undefined => {
    if (!err || typeof err !== 'object') return undefined;
    const code = (err as FirebaseAuthErrorLike).code;
    return typeof code === 'string' ? code : undefined;
};

// Updated PROVIDERS with multiple categories support
const PROVIDERS: ProviderSeed[] = [
    {
        name: "ProClean Services", host: "Protush Provider", email: "protush@homigoe.com",
        categories: ["cleaning"],
        city: "Kolkata", exp: 7, rating: 4.8,
        description: "Expert in home deep cleaning and pest control services with 7 years of experience utilizing eco-friendly chemicals.",
        documents: { "Business Proof": "https://via.placeholder.com/150", "ID Card": "https://via.placeholder.com/150" },
        bio: "Dedicated to providing a spotless and pest-free environment for my clients."
    },
    {
        name: "Rajesh Electricals", host: "Rajesh Kumar", email: "rajesh@homigoe.com",
        categories: ["electrician"],
        city: "Kolkata", exp: 12, rating: 4.8,
        description: "Certified electrician specializing in smart home installations and complex wiring repairs.",
        documents: { "License": "https://via.placeholder.com/150" },
        bio: "Lighting up homes safely and efficiently for over a decade."
    },
    {
        name: "Sunita Cleaning Pro", host: "Sunita Devi", email: "sunita@homigoe.com",
        categories: ["cleaning"],
        city: "Kolkata", exp: 5, rating: 4.9,
        description: "Top-rated cleaning professional known for attention to detail and reliable service.",
        documents: { "ID Proof": "https://via.placeholder.com/150" },
        bio: "I take pride in my work and leave every home sparkling clean."
    },
    {
        name: "Vikram Plumbers", host: "Vikram Singh", email: "vikram@homigoe.com",
        categories: ["plumber"],
        city: "Kolkata", exp: 15, rating: 4.6,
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
        categories: ["appliance"],
        city: "Kolkata", exp: 6, rating: 4.5,
        description: "Specialist in AC and refrigerator repairs.",
        documents: { "Course Cert": "https://via.placeholder.com/150" },
        bio: "Keeping you cool and your food fresh."
    },
    {
        name: "TechFix IoT", host: "Karthik R", email: "karthik@homigoe.com",
        categories: ["electrician"],
        city: "Kolkata", exp: 3, rating: 5.0,
        description: "Modern IoT solutions for smart living.",
        documents: { "Degree": "https://via.placeholder.com/150" },
        bio: "Tech-savvy electrician for the modern home."
    },
    {
        name: "Colors & Hues", host: "Amit Kumar", email: "amit.pending@homigoe.com",
        categories: ["painting"],
        city: "Kolkata", exp: 2, rating: 0, status: 'Pending Approval',
        bio: "New painter in town looking for work.",
        description: "Aspiring painter with a keen eye for color.",
        documents: {
            "Identity Proof": "https://via.placeholder.com/150",
            "Business License": "https://via.placeholder.com/150"
        }
    }
];

// --- REAL DATA LISTS ---
const INDIAN_NAMES = [
    "Rahul Roy", "Suresh Gupta", "Amit Banerjee", "Priya Das", "Vikram Singh", "Anjali Mehta",
    "Rohan Sharma", "Sneha Kapoor", "Vivek Patil", "Kavita Reddy", "Arjun Nair", "Meera Joshi",
    "Rajesh Kumar", "Sunita Devi", "Karthik R", "Mohd. Salman", "Amit Das", "Vikram Plumbers", // Existing ones
    "Sanjay Dutt", "Manoj Bajpayee", "Nawazuddin Siddiqui", "Irrfan Khan", "Tabu Hashmi",
    "Deepika Padukone", "Ranveer Singh", "Alia Bhatt", "Ranbir Kapoor", "Shah Rukh Khan",
    "Aamir Khan", "Salman Khan", "Akshay Kumar", "Ajay Devgn", "Hrithik Roshan",
    "Kareena Kapoor", "Katrina Kaif", "Anushka Sharma", "Priyanka Chopra", "Varun Dhawan",
    "Siddharth Malhotra", "Shraddha Kapoor", "Tiger Shroff", "Disha Patani", "Kriti Sanon",
    "Ayushmann Khurrana", "Rajkummar Rao", "Vicky Kaushal", "Kartik Aaryan", "Sara Ali Khan"
];

const BUSINESS_SUFFIXES = [
    "Services", "Solutions", "Enterprises", "Works", "Repairs", "Home Care", "Pro", "Experts", "Agency", "Hub"
];

function getRandomRealName() {
    return INDIAN_NAMES[Math.floor(Math.random() * INDIAN_NAMES.length)];
}

function generateBusinessName(name: string, category: string) {
    const suffix = BUSINESS_SUFFIXES[Math.floor(Math.random() * BUSINESS_SUFFIXES.length)];
    const lastName = name.split(' ').pop() || name;
    return `${lastName} ${category.charAt(0).toUpperCase() + category.slice(1)} ${suffix}`;
}

// --- GENERATE ROBUST KOLKATA PROVIDERS ---
const KOLKATA_CATALOG_IDS = SERVICE_CATALOG.map(c => c.id);
let nameIndex = 0;

KOLKATA_CATALOG_IDS.forEach((catId, idx) => {
    if (!IS_FULL_SEED) return;
    // Create 3 providers for EACH category in Kolkata (full seed only)
    for (let i = 1; i <= 3; i++) {
        const realName = INDIAN_NAMES[nameIndex++ % INDIAN_NAMES.length];
        const businessName = generateBusinessName(realName, catId);

        PROVIDERS.push({
            name: businessName,
            host: realName,
            email: `prov.${catId}.${i}@homigoe.com`, // Simplified email
            categories: [catId],
            city: "Kolkata",
            exp: 5 + i,
            rating: 4.5 + (0.1 * i),
            status: 'Active',
            description: `Professional ${catId} services provided by ${realName}. Verified expert in Kolkata.`,
            bio: `I am ${realName}, a dedicated ${catId} professional with over ${5 + i} years of experience serving households in Kolkata.`,
            documents: { "License": "https://via.placeholder.com/150" }
        });
    }
});

async function clearAuthUsers(options?: { emailAllowList?: string[]; deleteLegacyBulkUsers?: boolean }) {
    const emailAllowList = (options?.emailAllowList ?? []).map(e => e.toLowerCase());
    const deleteLegacyBulkUsers = options?.deleteLegacyBulkUsers ?? true;

    console.log("🧹 Clearing SEEDED Auth Users (opt-in)...");
    try {
        let listUsersResult;
        let count = 0;

        const shouldDeleteEmail = (email?: string | null) => {
            if (!email) return false;
            const lower = email.toLowerCase();
            if (emailAllowList.includes(lower)) return true;

            // Historical bulk-seed accounts cleanup (kept narrow on purpose)
            if (!deleteLegacyBulkUsers) return false;
            if (!lower.endsWith('@homigoe.com')) return false;
            if (lower.startsWith('user.kol.')) return true;
            if (lower.startsWith('prov.')) return true;
            return false;
        };

        do {
            listUsersResult = await admin.auth().listUsers(1000, listUsersResult ? listUsersResult.pageToken : undefined);
            const uids = listUsersResult.users
                .filter(u => shouldDeleteEmail(u.email))
                .map(u => u.uid);

            if (uids.length > 0) {
                await admin.auth().deleteUsers(uids);
                count += uids.length;
                console.log(`   - Deleted batch of ${uids.length} users...`);
            }
        } while (listUsersResult.pageToken);
        console.log(`   ✅ Total deleted seeded users from Auth: ${count}`);
    } catch (err) {
        console.warn("   ⚠️ Could not clear auth users (permissions?):", err);
    }
}

async function safeCreateUser(email: string, pass: string, preferredUid?: string) {
    try {
        const u = await admin.auth().getUserByEmail(email);
        console.log(`      ⚠️ User existed: ${email} -> ${u.uid}`);
        return u.uid;
    } catch (e: unknown) {
        if (getErrorCode(e) === 'auth/user-not-found') {
            try {
                const u = await admin.auth().createUser({
                    uid: preferredUid,
                    email: email,
                    password: pass,
                    emailVerified: true
                });
                console.log(`      ✅ Created user: ${email} -> ${u.uid}`);
                return u.uid;
            } catch (createErr: unknown) {
                console.error(`      ❌ Failed to create user ${email}:`, createErr);
                return null;
            }
        }
        console.error(`      ❌ Failed to get user ${email}:`, e);
        return null;
    }
}

async function clearData() {
    if (SHOULD_CLEAR_AUTH) {
        // Only delete demo + legacy bulk-seed users. This avoids wiping unrelated Auth accounts.
        const demoEmails = [
            'admin@homigoe.com',
            'aniket@homigoe.com',
            // Older demo customer accounts (from previous seeds)
            'aniket.sharma@homigoe.com',
            'rahul@homigoe.com',
            'sneha@homigoe.com',
            'amit@homigoe.com',
            'priya@homigoe.com',
            'protush@homigoe.com',
            'rajesh@homigoe.com',
            'vikram@homigoe.com',
            'salman@homigoe.com',
            'amit_p@homigoe.com',
            'amit.pending@homigoe.com'
        ];
        await clearAuthUsers({ emailAllowList: demoEmails, deleteLegacyBulkUsers: true });
        console.log("⏳ Cooling down after Auth Clear...");
        await sleep(5000); // Cool down
    } else {
        console.log("ℹ️ Auth clear skipped (set SEED_CLEAR_AUTH=1 to enable)");
    }

    if (!SHOULD_CLEAR_DATA) {
        console.log("ℹ️ Firestore clear skipped (SEED_CLEAR_DATA=0)");
        return;
    }

    console.log("🧹 Clearing old data...");
    const collections = [
        'services',
        'categories',
        'serviceCategories',
        'bookings',
        'wallets',
        'providers',
        'users',
        'promotions',
        'config',
        // Provider financial + notification ecosystems
        'provider_earnings',
        'withdrawals',
        'provider_payout_requests',
        'notifications',
        'admin_notifications',
        // Optional (used by earnings service calculations)
        'jobs',
        'reviews'
    ];

    for (const col of collections) {
        // Special handling for bookings to catch phantom documents
        if (col === 'bookings') {
            console.log("   - Deep cleaning bookings (including phantom docs)...");
            const docRefs = await db.collection('bookings').listDocuments();

            // Limit concurrency to avoid timeouts
            const chunkedRefs = [];
            for (let i = 0; i < docRefs.length; i += 50) {
                chunkedRefs.push(docRefs.slice(i, i + 50));
            }

            for (const chunk of chunkedRefs) {
                const chunkBatch = db.batch();
                for (const docRef of chunk) {
                    // 1. Delete subcollections (timeline)
                    const timeline = await docRef.collection('timeline').get();
                    if (timeline.size > 0) {
                        const tBatch = db.batch();
                        timeline.docs.forEach(t => tBatch.delete(t.ref));
                        await tBatch.commit();
                    }
                    // 2. Delete the doc itself
                    chunkBatch.delete(docRef);
                }
                await chunkBatch.commit();
            }
            continue;
        }

        const snapshot = await db.collection(col).get();
        if (snapshot.size === 0) continue;

        const batch = db.batch();
        snapshot.docs.forEach(doc => batch.delete(doc.ref));
        await batch.commit();
        console.log(`   - Cleared ${col}`);

        // Also clear subcollections for categories if any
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


const sleep = (ms: number) => new Promise(r => setTimeout(r, ms));

async function seedVastQuality() {
    await clearData();
    console.log(`🌌 Starting VAST & RICH QUALITY Seeding (mode: ${IS_FULL_SEED ? 'full' : 'demo'})...`);
    let batch = db.batch();

    let protushRichProfile: Record<string, unknown> | null = null;

    // 0. ADMIN ACCOUNT (PRIORITY 1)
    console.log("   🛡️ Seeding Admin & Critical Accounts FIRST...");
    const adminEmail = "admin@homigoe.com";
    const adminUID = await safeCreateUser(adminEmail, "password123", 'seed_admin');
    if (adminUID) {
        // Create Firestore Profile
        await db.collection('users').doc(adminUID).set({
            uid: adminUID,
            email: adminEmail,
            displayName: "Homigoe Admin",
            role: "admin",
            isActive: true,
            phoneNumber: "+919876543210",
            photoURL: "https://ui-avatars.com/api/?name=Admin+User&background=000&color=fff",
            bio: "Super Admin",
            location: "Kolkata, India",
            city: "Kolkata",
            createdAt: Timestamp.now()
        }, { merge: true });

        // Create Admin Profile for Dashboard
        await db.collection('adminProfiles').doc('default').set({
            displayName: 'Homigoe Admin',
            email: adminEmail,
            title: 'System Administrator',
            bio: 'Super Admin',
            location: 'Kolkata, India',
            preferences: { notifications: { email: true, push: true }, theme: 'system' }
        }, { merge: true });

        // Set Custom Claims via Admin SDK
        try {
            await admin.auth().setCustomUserClaims(adminUID, { admin: true, role: 'admin' });
            console.log("   ✅ Admin Claims Set.");
        } catch (e) {
            console.error("   ⚠️ Failed to set admin claims:", e);
        }
    }
    await sleep(2000);

    // 0.1 ANIKET ACCOUNT (PRIORITY 2)
    const aniketEmail = "aniket@homigoe.com";
    const aniketUID = await safeCreateUser(aniketEmail, "password123", 'seed_customer_aniket');
    if (aniketUID) {
        await db.collection('users').doc(aniketUID).set({
            uid: aniketUID, email: aniketEmail, displayName: "Aniket Saha", role: 'customer',
            phoneNumber: "+919876543210", photoURL: `https://ui-avatars.com/api/?name=Aniket+Saha&background=random`,
            isActive: true, createdAt: Timestamp.now(), bio: "Tech enthusiast and home automation lover. Testing all features.",
            savedAddresses: [{ id: 'home', title: 'Home', addressLine1: `123, Salt Lake, Sector V`, city: "Kolkata", isDefault: true }],
            walletBalance: 2000,
            city: "Kolkata"
        }, { merge: true });
        await db.collection('wallets').doc(aniketUID).set({ id: aniketUID, balance: 2000 }, { merge: true });
        console.log("   ✅ Aniket Customer Verified.");
    }
    await sleep(2000);

    // 0.2 PROTUSH ACCOUNT (PRIORITY 3 - PROVIDER)
    const protushEmail = "protush@homigoe.com";
    const protushUID = await safeCreateUser(protushEmail, "password123", 'seed_provider_protush');
    if (protushUID) {
        const pData = {
            uid: protushUID, email: protushEmail, displayName: "Protush Provider", businessName: "ProClean Services",
            role: 'provider', photoURL: `https://ui-avatars.com/api/?name=Protush+Provider&background=random`,
            isVerified: true, isOnline: true, status: 'Active',
            categories: ["cleaning"],
            // We will link catalog later when services are seeded, but set basics now
            rating: 4.8, reviewCount: 120, experienceYears: 7,
            bio: "Dedicated to providing a spotless and pest-free environment for my clients.",
            // MATCHING DART MODEL: ProviderProfile.dart
            city: "Kolkata", createdAt: Timestamp.now(), updatedAt: Timestamp.now(),
            latitude: 22.5726, longitude: 88.3639,
            address: "123, Park Street, Kolkata, West Bengal 700016",

            // Superset: Address Object for Admin
            addressDetails: {
                street: "123, Park Street",
                city: "Kolkata",
                state: "West Bengal",
                zip: "700016",
                country: "India"
            },

            // Banking (Root level fields in Dart)
            bankName: "SBI",
            bankAccountNumber: "9876543210",
            ifscCode: "SBIN0001234",
            bankAccountHolderName: "Protush Provider",

            // Superset: Banking Object for Admin
            bankDetails: {
                bankName: "SBI",
                accountNumber: "9876543210",
                ifsc: "SBIN0001234",
                accountHolder: "Protush Provider"
            },

            // Portfolio (Dart expects 'portfolio' or 'workSamples' list)
            portfolio: [
                "https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80",
                "https://images.unsplash.com/photo-1556911220-bff31c812dba?w=800&q=80"
            ],
            // Superset: Gallery for Admin (if different)
            gallery: [
                "https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80",
                "https://images.unsplash.com/photo-1556911220-bff31c812dba?w=800&q=80"
            ],

            // Stats (Root level fields in Dart)
            completedJobs: 350,
            cancelledJobs: 2,
            totalEarned: 450000.0,
            customerRetentionRate: 95,
            averageResponseTime: 90.0, // in minutes (1.5 hours)

            // Superset: Stats Object for Admin
            stats: {
                jobsCompleted: 350,
                jobsCancelled: 2,
                totalRevenue: 450000.0,
                rating: 4.8
            },

            // Availability (Day map)
            availability: {
                "monday": true,
                "tuesday": true,
                "wednesday": true,
                "thursday": true,
                "friday": true,
                "saturday": true,
                "sunday": false
            },

            // Docs
            verificationDocuments: "gov_id_123,police_ver_456",
            backgroundCheckCompleted: true,

            // Other fields
            workingRadius: "10", // km
            notificationsEnabled: true,
            language: "English, Bengali, Hindi",

            // Extra rich profile fields (non-empty)
            phoneNumber: "+919876543211",
            alternatePhoneNumber: "+919876543212",
            gender: "male",
            dateOfBirth: "1991-08-12",
            emergencyContact: {
                name: "Ria Provider",
                phone: "+919812345678",
                relation: "Spouse"
            },
            kycStatus: "verified",
            panNumber: "ABCDE1234F",
            gstNumber: "19ABCDE1234F1Z5",
            serviceAreas: ["Park Street", "Salt Lake", "New Town", "Ballygunge"],
            skills: [
                "Deep Cleaning",
                "Kitchen Degreasing",
                "Bathroom Descaling",
                "Cockroach Control",
                "Sofa Shampooing"
            ],
            certifications: ["Urban Hygiene Certified", "PestSafe Level-1"],
            preferredPayoutMethod: "bank_transfer",
            upiId: "protush.provider@okaxis",
            operatingHours: {
                start: "09:00",
                end: "19:30",
                timezone: "Asia/Kolkata"
            },
            languagesSpoken: ["English", "Bengali", "Hindi"]
        };
        await db.collection('users').doc(protushUID).set(pData, { merge: true });
        await db.collection('providers').doc(protushUID).set(pData, { merge: true });
        protushRichProfile = pData as Record<string, unknown>;
        console.log("   ✅ Protush Provider Verified (Rich Data).");
    }
    await sleep(2000);


    // 1. Categories & Services (The "Vast" part)
    console.log("   📦 Seeding Catalog...");
    const allServices: SeedService[] = [];
    let targetServiceId = ""; // To capture "Deep Home Cleaning (2 BHK)" ID for demo booking

    let catIndex = 0;
    for (const cat of SERVICE_CATALOG) {
        const subCats = cat.subGroups.map(sg => sg.name);
        batch.set(db.collection('categories').doc(cat.id), {
            id: cat.id, name: cat.name, icon: cat.icon, imageUrl: cat.img,
            isActive: true, description: `Expert ${cat.name} solutions.`,
            subCategories: subCats,
            order: catIndex++, // Critical: client app sorts by this
            highlights: ["Verified Pros", "Safety First"]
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

                // Pricing note:
                // - Firestore service docs: store `basePrice` in minor units (paise) to match Flutter `ServiceModel.basePrice` expectations.
                // - Seeder runtime list (`allServices`): keep `basePrice` in rupees for booking seed math.
                const basePriceRupees = svc.price;
                const basePriceCents = Math.round(basePriceRupees * 100);

                // Create Variants (also in minor units)
                const variants = [
                    { id: 'v1', name: 'Standard', price: basePriceCents, durationMinutes: svc.dur, isDefault: true, sortOrder: 0 },
                    { id: 'v2', name: 'Premium', price: Math.round(basePriceCents * 1.5), durationMinutes: Math.round(svc.dur * 1.25), description: "Includes premium materials & extended warranty", isDefault: false, sortOrder: 1 }
                ];

                const sData = {
                    id: sId,
                    name: svc.name, // Required for booking seeding logic
                    serviceName: svc.name,
                    serviceNameLower: svc.name.toLowerCase(),
                    detailedDescription: fullDesc, // key for client app
                    description: svc.desc, // fallback
                    basePriceCents: basePriceCents,
                    basePrice: basePriceCents,
                    // Admin UI prefers `price` if present; keep it in rupees for readability.
                    price: basePriceRupees,
                    priceModel: 'fixed',
                    currency: 'INR',
                    category: cat.name,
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
                    order: i,
                    variants: variants // Added Variants
                };

                // Push to global services collection
                batch.set(db.collection('services').doc(sId), sData, { merge: true });
                // Capture relevant Service ID for specific demo scenarios
                if (svc.name === "Deep Home Cleaning (2 BHK)") {
                    targetServiceId = sId;
                }

                // Store rupee pricing in the runtime list used by booking seed math.
                allServices.push({ ...sData, basePrice: basePriceRupees, categoryId: cat.id } as SeedService);
            }
        }
    }
    await batch.commit(); batch = db.batch();

    // 2. Providers (The Experts)
    console.log("   👷 Seeding Providers...");
    const provDocs: SeedProviderDoc[] = [];
    for (const p of PROVIDERS) {
        await sleep(2500); // Increased Rate limit protection
        const uid = await safeCreateUser(p.email, 'password123', seedUidFromEmail(p.email));
        if (!uid) continue;

        const nowTs = Timestamp.now();
        const isProtush = p.email.toLowerCase() === protushEmail.toLowerCase();

        const resolvedCategories = (isProtush ? ['cleaning'] : p.categories)
            .filter(Boolean)
            .map(String);
        const uniqueCategories = Array.from(new Set(resolvedCategories));

        // Assign catalog based on categories
        const myCatServices = allServices.filter(s => uniqueCategories.includes(s.categoryId));
        const primaryCat = uniqueCategories[0];

        const baseProviderData = isProtush && protushRichProfile
            ? { ...protushRichProfile, categories: uniqueCategories, updatedAt: nowTs }
            : {
                uid, email: p.email, displayName: p.host, businessName: p.name,
                role: 'provider', photoURL: `https://ui-avatars.com/api/?name=${p.host.replace(' ', '+')}&background=random`,
                isVerified: p.status !== 'Pending Approval', isOnline: true, status: p.status || 'Active',
                categories: uniqueCategories,
                rating: p.rating, reviewCount: Math.floor(Math.random() * 200),
                experienceYears: p.exp, bio: `Professional ${uniqueCategories.join(' & ')} expert.`,
                city: p.city, createdAt: nowTs, updatedAt: nowTs,
                latitude: CITY_COORDS[p.city]?.lat || 12.9716,
                longitude: CITY_COORDS[p.city]?.lng || 77.5946,
                address: `123, Somewhere in ${p.city}, West Bengal 700001`,

            // Superset: Address Object for Admin
            addressDetails: {
                street: "123, Somewhere in " + p.city,
                city: p.city,
                state: "West Bengal",
                zip: "700001",
                country: "India"
            },

            // Banking
            bankName: "HDFC Bank",
            bankAccountNumber: "1234567890",
            ifscCode: "HDFC0001234",
            bankAccountHolderName: p.host,

            // Superset: Banking Object for Admin
            bankDetails: {
                bankName: "HDFC Bank",
                accountNumber: "1234567890",
                ifsc: "HDFC0001234",
                accountHolder: p.host
            },

            // Portfolio
            portfolio: [
                "https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80",
                "https://images.unsplash.com/photo-1584622050111-993a426fbf0a?w=800&q=80",
                "https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800&q=80"
            ],
            // Superset: Gallery
            gallery: [
                "https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80",
                "https://images.unsplash.com/photo-1584622050111-993a426fbf0a?w=800&q=80"
            ],

            // Stats
            completedJobs: Math.floor(Math.random() * 500) + 50,
            cancelledJobs: Math.floor(Math.random() * 5),
            totalEarned: Math.floor(Math.random() * 100000) + 5000.0,
            customerRetentionRate: Math.floor(Math.random() * 20) + 80,
            averageResponseTime: 120.0,

            // Superset: Stats Object for Admin
            stats: {
                jobsCompleted: Math.floor(Math.random() * 500) + 50,
                jobsCancelled: Math.floor(Math.random() * 5),
                totalRevenue: Math.floor(Math.random() * 100000) + 5000.0,
                rating: p.rating
            },

            // Availability
            availability: {
                "monday": true, "tuesday": true, "wednesday": true, "thursday": true,
                "friday": true, "saturday": true, "sunday": false
            },

            // Docs
            verificationDocuments: "gov_id_generic,police_ver_generic",
            backgroundCheckCompleted: true,

            // Other
            workingRadius: "15",
            notificationsEnabled: true
        };

        const pData = {
            ...baseProviderData,
            primaryCategory: primaryCat,
            serviceCatalog: myCatServices,
            servicesOffered: myCatServices.map(s => s.id), // Added for Client App Discovery
            lastActiveAt: nowTs
        };
        batch.set(db.collection('users').doc(uid), pData, { merge: true });
        batch.set(db.collection('providers').doc(uid), pData, { merge: true });
        provDocs.push(pData as SeedProviderDoc);
    }
    await batch.commit(); batch = db.batch();

    // 2.5 Provider finance + notifications (avoid empty docs & improve demo readiness)
    console.log("   💸 Seeding Provider Finance & Notifications...");
    const adminBroadcastRef = db.collection('admin_notifications').doc('broadcast_providers_welcome');
    batch.set(adminBroadcastRef, {
        type: 'system_alert',
        title: 'Welcome to Homigoe Partner Club',
        body: 'New bonuses available this week. Keep your app online to receive jobs faster.',
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
        metadata: { target: ['providers'], deepLink: 'provider://dashboard' },
        channels: { inApp: true, push: true },
        isRead: true
    }, { merge: true });

    type ProviderRuntimeDoc = SeedProviderDoc & {
        displayName?: string;
        businessName?: string;
        serviceCatalog?: Array<{ id?: string; name?: string }>;
    };

    for (const p of provDocs) {
        const pRuntime = p as unknown as ProviderRuntimeDoc;
        const providerId = p.uid;
        const now = Timestamp.now();
        const providerName = pRuntime.displayName ?? pRuntime.businessName ?? 'Provider';

        // Payout Accounts (subcollection)
        const bankAccountRef = db.collection('users').doc(providerId).collection('payoutAccounts').doc('bank_default');
        batch.set(bankAccountRef, {
            type: 'bank',
            bankName: 'State Bank of India',
            accountHolderName: providerName,
            accountLast4: '4321',
            ifsc: 'SBIN0001234',
            upiId: null,
            isDefault: true,
            createdAt: now
        }, { merge: true });

        const upiAccountRef = db.collection('users').doc(providerId).collection('payoutAccounts').doc('upi_secondary');
        batch.set(upiAccountRef, {
            type: 'upi',
            bankName: null,
            accountHolderName: providerName,
            accountLast4: null,
            ifsc: null,
            upiId: `provider.${providerId.substring(0, 6)}@okaxis`,
            isDefault: false,
            createdAt: now
        }, { merge: true });

        // Provider Earnings (top-level doc)
        const exampleMonthlyAmount = 35000 + Math.floor(Math.random() * 15000);
        const exampleService = pRuntime.serviceCatalog?.[0] ?? null;
        batch.set(db.collection('provider_earnings').doc(providerId), {
            providerId,
            totalEarnings: exampleMonthlyAmount * 4,
            thisMonthEarnings: exampleMonthlyAmount,
            thisWeekEarnings: Math.round(exampleMonthlyAmount / 4),
            todayEarnings: Math.round(exampleMonthlyAmount / 30),
            pendingAmount: 4200.0,
            withdrawnAmount: 12000.0,
            totalJobs: 120,
            completedJobs: 112,
            cancelledJobs: 8,
            averageRating: 4.7,
            totalReviews: 98,
            lastUpdated: now,
            monthlyBreakdown: [
                {
                    year: new Date().getFullYear(),
                    month: new Date().getMonth() + 1,
                    amount: exampleMonthlyAmount,
                    jobsCompleted: 28,
                    averageEarningPerJob: Math.round(exampleMonthlyAmount / 28)
                }
            ],
            serviceBreakdown: [
                {
                    serviceId: exampleService?.id ?? 'seed_service',
                    serviceName: exampleService?.name ?? 'Seed Service',
                    totalEarnings: Math.round(exampleMonthlyAmount / 2),
                    jobsCompleted: 14,
                    averageRating: 4.8,
                    averageEarningPerJob: Math.round(exampleMonthlyAmount / 28)
                }
            ],
            paymentInfo: {
                bankAccountNumber: '987654321012',
                ifscCode: 'SBIN0001234',
                accountHolderName: providerName,
                upiId: `provider.${providerId.substring(0, 6)}@okaxis`,
                isVerified: true,
                lastWithdrawal: now,
                minimumWithdrawAmount: 100.0
            }
        }, { merge: true });

        // Withdrawal history (top-level collection)
        const withdrawalRef = db.collection('withdrawals').doc();
        batch.set(withdrawalRef, {
            id: withdrawalRef.id,
            providerId,
            amount: 1500.0,
            status: 'completed',
            requestDate: now,
            processedDate: now,
            transactionId: `TXN_${providerId.substring(0, 6)}_${Date.now()}`,
            notes: 'Weekly payout processed successfully',
            paymentMethod: 'bank'
        }, { merge: true });

        // Weekly payout request (top-level)
        const start = new Date();
        start.setDate(start.getDate() - 7);
        const end = new Date();
        const payoutReqRef = db.collection('provider_payout_requests').doc();
        batch.set(payoutReqRef, {
            providerId,
            amount: 2200.0,
            currency: 'INR',
            periodStart: Timestamp.fromDate(start),
            periodEnd: Timestamp.fromDate(end),
            status: 'pending',
            createdAt: now,
            processedAt: null,
            payoutReference: null,
            notes: 'Requested weekly payout via bank transfer',
            payoutAccountId: 'bank_default',
            payoutAccount: {
                id: 'bank_default',
                type: 'bank',
                bankName: 'State Bank of India',
                accountHolderName: providerName,
                accountLast4: '4321',
                ifsc: 'SBIN0001234',
                upiId: null
            },
            payoutMethod: 'bank_transfer'
        }, { merge: true });

        // Personal notifications (feed)
        const notif1Ref = db.collection('notifications').doc();
        batch.set(notif1Ref, {
            userId: providerId,
            type: 'payout_update',
            title: 'Payout account verified',
            body: 'Your default payout account is ready. You can request withdrawals anytime.',
            createdAt: now,
            updatedAt: now,
            isRead: false,
            readAt: null,
            metadata: { deepLink: 'provider://payouts', providerId },
            channels: { inApp: true, push: false }
        }, { merge: true });

        const notif2Ref = db.collection('notifications').doc();
        batch.set(notif2Ref, {
            userId: providerId,
            type: 'job_tips',
            title: 'Pro tip: arrive on time',
            body: 'Customers love punctuality. Keep your ETA accurate for better ratings.',
            createdAt: now,
            updatedAt: now,
            isRead: false,
            readAt: null,
            metadata: { deepLink: 'provider://dashboard', providerId },
            channels: { inApp: true, push: true }
        }, { merge: true });

        // Inbox summary (subcollection)
        const inboxSummaryRef = db.collection('users').doc(providerId).collection('notificationInbox').doc('summary');
        batch.set(inboxSummaryRef, {
            unreadCount: 2,
            updatedAt: now,
            lastNotification: { notificationId: notif2Ref.id, title: 'Pro tip: arrive on time', createdAt: now }
        }, { merge: true });
    }
    await batch.commit(); batch = db.batch();

    // 3. Customers (The Users)
    console.log("   👤 Seeding Customers...");
    const custDocs: SeedCustomerDoc[] = [];
    for (const c of CUSTOMERS) {
        await sleep(1000); // Rate limit protection
        const uid = await safeCreateUser(c.email, 'password123', seedUidFromEmail(c.email));
        if (!uid) continue;

        const cData = {
            uid, email: c.email, displayName: c.name, role: 'customer',
            phoneNumber: c.phone, photoURL: `https://ui-avatars.com/api/?name=${c.name.replace(' ', '+')}&background=random`,
            isActive: true, createdAt: Timestamp.now(), bio: c.bio,
            savedAddresses: [{ id: 'home', title: 'Home', addressLine1: `123, ${c.area}`, city: c.city, isDefault: true }],
            walletBalance: 2000,
            city: c.city
        };
        batch.set(db.collection('users').doc(uid), cData, { merge: true });
        batch.set(db.collection('wallets').doc(uid), { id: uid, balance: 2000 }, { merge: true });
        custDocs.push(cData as SeedCustomerDoc);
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
                    specialInstructions: note,

                    // CHAT SUPPORTS
                    lastMessage: "Hi, I will be arriving on time.",
                    lastMessageTime: Timestamp.fromDate(date),
                    unreadCount: Math.floor(Math.random() * 3) // Random unread for test
                };
                batch.set(db.collection('bookings').doc(bId), bData, { merge: true });

                // Seed Samples Messages
                const msgDate = new Date(date);
                msgDate.setMinutes(msgDate.getMinutes() + 5);
                batch.set(db.collection('bookings').doc(bId).collection('messages').doc(), {
                    chatId: bId,
                    senderId: prov.uid,
                    senderName: prov.businessName,
                    text: "Hi, I will be arriving on time.",
                    timestamp: Timestamp.fromDate(msgDate),
                    read: false
                });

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

    // 6.1 Provider Incentives + Rate Card (for Provider Dashboard widgets)
    console.log("   💸 Seeding Provider Incentives + Rate Card...");
    batch = db.batch();
    const now = Timestamp.now();

    // Global incentives (provider_incentives)
    const incentive1Ref = db.collection('provider_incentives').doc('seed_peak_bonus');
    batch.set(incentive1Ref, {
        title: 'Peak Hour Bonus',
        description: 'Complete more jobs during peak hours to earn extra.',
        rewardText: '+ ₹150',
        type: 'peak_bonus',
        isActive: true,
        sortOrder: 1,
        startAt: now,
        endAt: null,
        updatedAt: now,
    }, { merge: true });

    const incentive2Ref = db.collection('provider_incentives').doc('seed_rain_bonus');
    batch.set(incentive2Ref, {
        title: 'Rain Bonus',
        description: 'Stay online during rain to earn additional rewards.',
        rewardText: '₹50 / job',
        type: 'rain_bonus',
        isActive: true,
        sortOrder: 2,
        startAt: now,
        endAt: null,
        updatedAt: now,
    }, { merge: true });

    // Current rate card (provider_rate_cards/current)
    const rateCardRef = db.collection('provider_rate_cards').doc('current');
    batch.set(rateCardRef, {
        minimumFare: 49,
        includedKm: 2,
        perKmCharge: 12,
        waitFreeMinutes: 5,
        waitPerMinCharge: 2,
        customerCancelFee: 29,
        noShowFee: 49,
        surgeActive: true,
        surgeMultiplier: 1.2,
        surgeMessage: 'Demand is High',
        currency: 'INR',
        updatedAt: now,
    }, { merge: true });

    await batch.commit();


    // 7. SEED ACTIVE BOOKING FOR ANIKET (for UI Testing)
    console.log("   🎫 Seeding Active Booking...");
    if (aniketUID && protushUID) {
        batch = db.batch(); // New batch
        const bookingId = "booking_demo_active_123";

        const activeBookingData = {
            id: bookingId,
            userId: aniketUID,
            customerId: aniketUID,
            providerId: protushUID,
            serviceId: targetServiceId || 'svc_cleaning_home_2bhk', // Use captured ID or fallback
            serviceName: "Deep Home Cleaning (2 BHK)",
            serviceDescription: "Deep cleaning for a 2 BHK home.",
            status: "confirmed", // Use supported provider statuses for OTP start flow
            otp: "1234",
            totalAmount: 2999.0,
            price: 2999.0,
            pricing: {
                currency: "INR",
                subtotal: 2700.0,
                tax: 299.0,
                total: 2999.0
            },
            createdAt: Timestamp.now(),
            scheduledAt: Timestamp.now(),
            scheduledDate: Timestamp.now(),
            timeSlot: "Any time",
            address: "123, Salt Lake, Sector V, Kolkata",
            addressDetails: {
                addressLine1: "123, Salt Lake, Sector V",
                city: "Kolkata"
            },
            location: { latitude: 22.5726, longitude: 88.3639 },
            customerName: "Aniket Saha",
            customerPhone: "+919999999999",
            customerPhoto: "https://ui-avatars.com/api/?name=Aniket+Saha&background=random",
            providerName: "Protush Provider",
            providerPhoto: "https://ui-avatars.com/api/?name=Protush+Provider&background=random",
            timeline: [
                { status: 'booked', timestamp: Timestamp.now(), title: "Booking Confirmed" },
                { status: 'confirmed', timestamp: Timestamp.now(), title: "Provider Assigned" },
                { status: 'confirmed', timestamp: Timestamp.now(), title: "Ready to Start (OTP Required)" }
            ]
        };
        batch.set(db.collection('bookings').doc(bookingId), activeBookingData, { merge: true });

        // Create Job Alert for GlobalActivityPill
        const alertData = {
            id: bookingId,
            bookingId: bookingId,
            title: "Booking confirmed",
            message: "Protush is assigned. Share OTP to start.",
            type: "confirmed",
            createdAt: Timestamp.now(),
            isRead: false
        };
        batch.set(db.collection('users').doc(aniketUID).collection('active_alerts').doc(bookingId), alertData, { merge: true });

        // 8. SEED PENDING JOB REQUEST (For Provider Accept/Decline Test)
        console.log("   📩 Seeding Pending Job Request...");
        const pendingJobId = "booking_demo_pending_999";
        const pendingJobData = {
            id: pendingJobId,
            userId: aniketUID,
            customerId: aniketUID,
            providerId: protushUID, // Assigned to Protush
            serviceId: targetServiceId || 'svc_cleaning_home_2bhk',
            serviceName: "Deep Home Cleaning (2 BHK)",
            status: "pending", // Waiting for acceptance
            serviceDescription: "Deep cleaning for a 2 BHK home.",
            totalAmount: 2999.0,
            price: 2999.0,
            pricing: {
                currency: "INR",
                subtotal: 2700.0,
                tax: 299.0,
                total: 2999.0
            },
            createdAt: Timestamp.now(),
            scheduledAt: Timestamp.fromDate(new Date(Date.now() + 86400000)), // Tomorrow
            scheduledDate: Timestamp.fromDate(new Date(Date.now() + 86400000)),
            timeSlot: "Any time",
            address: "123, Salt Lake, Sector V, Kolkata",
            addressDetails: {
                addressLine1: "123, Salt Lake, Sector V",
                city: "Kolkata"
            },
            location: { latitude: 22.5726, longitude: 88.3639 },
            customerName: "Aniket Saha",
            customerPhone: "+919999999999",
            providerName: "Protush Provider",
            description: "Please bring extra sanitizers.",
            instructions: "Please bring extra sanitizers.",
            timeline: [
                { status: 'booked', timestamp: Timestamp.now(), title: "Booking Requested" }
            ]
        };
        batch.set(db.collection('bookings').doc(pendingJobId), pendingJobData, { merge: true });

        // 8.1 SEED IN-PROGRESS JOB (so Active tab is non-empty)
        const inProgressJobId = "booking_demo_in_progress_555";
        const inProgressJobData = {
            id: inProgressJobId,
            userId: aniketUID,
            customerId: aniketUID,
            providerId: protushUID,
            serviceId: targetServiceId || 'svc_cleaning_home_2bhk',
            serviceName: "Deep Home Cleaning (2 BHK)",
            serviceDescription: "Deep cleaning for a 2 BHK home.",
            status: "in_progress",
            totalAmount: 2999.0,
            price: 2999.0,
            pricing: {
                currency: "INR",
                subtotal: 2700.0,
                tax: 299.0,
                total: 2999.0
            },
            createdAt: Timestamp.now(),
            scheduledAt: Timestamp.now(),
            scheduledDate: Timestamp.now(),
            startedAt: Timestamp.now(),
            timeSlot: "Any time",
            address: "123, Salt Lake, Sector V, Kolkata",
            addressDetails: {
                addressLine1: "123, Salt Lake, Sector V",
                city: "Kolkata"
            },
            location: { latitude: 22.5726, longitude: 88.3639 },
            customerName: "Aniket Saha",
            customerPhone: "+919999999999",
            providerName: "Protush Provider",
            instructions: "Please bring extra sanitizers.",
            timeline: [
                { status: 'confirmed', timestamp: Timestamp.now(), title: "Provider Assigned" },
                { status: 'in_progress', timestamp: Timestamp.now(), title: "Job Started" }
            ]
        };
        batch.set(db.collection('bookings').doc(inProgressJobId), inProgressJobData, { merge: true });

        // Add a Past Order for History Tab
        const pastBookingId = "booking_past_456";
        const pastBookingData = {
            id: pastBookingId,
            userId: aniketUID,
            customerId: aniketUID,
            providerId: protushUID,
            serviceId: 'svc_appliance_ac_repair',
            serviceName: "AC Gas Refill",
            status: "completed",
            totalAmount: 2499.0,
            scheduledAt: Timestamp.fromDate(new Date("2023-12-01")),
            scheduledDate: Timestamp.fromDate(new Date("2023-12-01")),
            completedAt: Timestamp.fromDate(new Date("2023-12-01")),
            price: 2499.0,
            pricing: {
                currency: "INR",
                subtotal: 2300.0,
                tax: 199.0,
                total: 2499.0
            },
            address: "123, Salt Lake, Sector V, Kolkata",
            addressDetails: {
                addressLine1: "123, Salt Lake, Sector V",
                city: "Kolkata"
            },
            location: { latitude: 22.5726, longitude: 88.3639 },
            customerName: "Aniket Saha",
            customerPhone: "+919999999999",
            providerName: "Protush Provider",
            timeline: [
                { status: 'completed', timestamp: Timestamp.fromDate(new Date("2023-12-01")), title: "Job Completed" }
            ]
        };
        batch.set(db.collection('bookings').doc(pastBookingId), pastBookingData, { merge: true });

        await batch.commit();
        console.log("   🚨 Active Booking & Alert Seeded for Aniket.");
    }

    console.log("✅ VAST & RICH QUALITY SEED COMPLETE.");
    process.exit(0);
}

seedVastQuality().catch(e => {
    console.error("FATAL SEED ERROR DETAILS:", JSON.stringify(e, Object.getOwnPropertyNames(e), 2));
    process.exit(1);
});
