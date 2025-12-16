'use client';

import { useEffect, useState } from 'react';
import { initializeApp, getApps, getApp } from 'firebase/app';
import { getFirestore, collection, doc, writeBatch, Timestamp } from 'firebase/firestore';
import { getAuth, signInAnonymously } from 'firebase/auth';

// Configuration - REPLACE with your actual config if not using emulator
const firebaseConfig = {
    apiKey: "AIzaSyDk_Kfp55to1XrMAOsiEVr2s7F6XTAInAc",
    authDomain: "homigoe-2025.firebaseapp.com",
    projectId: "homigoe-2025",
    storageBucket: "homigoe-2025.firebasestorage.app",
    messagingSenderId: "937120573964",
    appId: "1:937120573964:web:9b27a17f5c20f2d6d49c29"
};

const app = getApps().length > 0 ? getApp() : initializeApp(firebaseConfig);
const db = getFirestore(app);
const auth = getAuth(app);

// --- DATA CONSTANTS ---

const CATEGORIES = [
    {
        "id": "cleaning",
        "name": "Home Cleaning",
        "description": "Professional home cleaning services with eco-friendly products and trained staff for sparkling clean homes",
        "imageUrl": "https://images.unsplash.com/photo-1581578731548-c64695cc6952?auto=format&fit=crop&w=1200&q=80",
        "icon": "🧹",
        "order": 1,
        "isActive": true,
        "headings": [
            { "id": "deep-cleaning", "name": "Deep Cleaning", "order": 1, "isActive": true },
            { "id": "regular-cleaning", "name": "Regular Housekeeping", "order": 2, "isActive": true },
            { "id": "sofa-carpet", "name": "Sofa & Carpet Cleaning", "order": 3, "isActive": true },
            { "id": "kitchen-deep", "name": "Kitchen Deep Clean", "order": 4, "isActive": true },
            { "id": "bathroom-deep", "name": "Bathroom Sanitization", "order": 5, "isActive": true }
        ]
    },
    {
        "id": "appliance-repair",
        "name": "Appliance Repair",
        "description": "Expert repair and maintenance services for all major home appliances by certified technicians",
        "imageUrl": "https://images.unsplash.com/photo-1581092921461-eab62e97a782?auto=format&fit=crop&w=1200&q=80",
        "icon": "🔧",
        "order": 2,
        "isActive": true,
        "headings": [
            { "id": "ac-repair", "name": "AC Service & Repair", "order": 1, "isActive": true },
            { "id": "washing-machine", "name": "Washing Machine Repair", "order": 2, "isActive": true },
            { "id": "refrigerator", "name": "Refrigerator Repair", "order": 3, "isActive": true },
            { "id": "microwave", "name": "Microwave Repair", "order": 4, "isActive": true }
        ]
    },
    {
        "id": "plumbing",
        "name": "Plumbing Services",
        "description": "Reliable plumbing solutions for leaks, fittings, installations, and drainage issues",
        "imageUrl": "https://images.unsplash.com/photo-1504328345606-18bbc8c9d7d1?auto=format&fit=crop&w=1200&q=80",
        "icon": "🚰",
        "order": 3,
        "isActive": true,
        "headings": [
            { "id": "repairs", "name": "Leaks & Repairs", "order": 1, "isActive": true },
            { "id": "installation", "name": "Installation & Fittings", "order": 2, "isActive": true },
            { "id": "drainage", "name": "Drainage & Blockages", "order": 3, "isActive": true }
        ]
    },
    {
        "id": "electrical",
        "name": "Electrical Services",
        "description": "Safe and professional electrical repairs, installations, and wiring services",
        "imageUrl": "https://images.unsplash.com/photo-1621905251918-48416bd8575a?auto=format&fit=crop&w=1200&q=80",
        "icon": "⚡",
        "order": 4,
        "isActive": true,
        "headings": [
            { "id": "wiring", "name": "Wiring & Rewiring", "order": 1, "isActive": true },
            { "id": "fans-lights", "name": "Fans & Lights", "order": 2, "isActive": true },
            { "id": "switches", "name": "Switches & Sockets", "order": 3, "isActive": true }
        ]
    },
    {
        "id": "painting",
        "name": "Painting & Waterproofing",
        "description": "Transform your home with professional painting and waterproofing solutions",
        "imageUrl": "https://images.unsplash.com/photo-1589939705384-5185137a7f0f?auto=format&fit=crop&w=1200&q=80",
        "icon": "🎨",
        "order": 5,
        "isActive": true,
        "headings": [
            { "id": "interior", "name": "Interior Painting", "order": 1, "isActive": true },
            { "id": "waterproofing", "name": "Waterproofing", "order": 2, "isActive": true }
        ]
    },
    {
        "id": "carpentry",
        "name": "Carpentry Services",
        "description": "Skilled carpenters for furniture repair, assembly, and custom woodwork",
        "imageUrl": "https://images.unsplash.com/photo-1611243003976-762555268728?auto=format&fit=crop&w=1200&q=80",
        "icon": "🪚",
        "order": 6,
        "isActive": true,
        "headings": [
            { "id": "furniture", "name": "Furniture Repair", "order": 1, "isActive": true },
            { "id": "assembly", "name": "Furniture Assembly", "order": 2, "isActive": true },
            { "id": "door-window", "name": "Door & Window", "order": 3, "isActive": true }
        ]
    },
    {
        "id": "pest-control",
        "name": "Pest Control",
        "description": "Effective pest control treatments for cockroaches, termites, bed bugs, and more",
        "imageUrl": "https://images.unsplash.com/photo-1621905251189-08b45d6a269e?auto=format&fit=crop&w=1200&q=80",
        "icon": "🐜",
        "order": 7,
        "isActive": true,
        "headings": [
            { "id": "general-pest", "name": "General Pest Control", "order": 1, "isActive": true },
            { "id": "termite", "name": "Termite Control", "order": 2, "isActive": true },
            { "id": "bed-bugs", "name": "Bed Bug Control", "order": 3, "isActive": true }
        ]
    }
];

const SERVICES = [
    {
        "id": "service_cleaning_001",
        "categoryId": "cleaning",
        "headingId": "deep-cleaning",
        "name": "Full Home Deep Cleaning",
        "description": "Complete deep cleaning of your home including bathrooms, kitchen, and living areas.",
        "price": 2499,
        "duration": 240,
        "rating": 4.8,
        "reviewCount": 124,
        "imageUrl": "https://images.unsplash.com/photo-1581578731117-104f2a9d4549?auto=format&fit=crop&q=80",
        "isPopular": true,
        "features": ["Floor scrubbing and polishing", "Bathroom deep cleaning", "Kitchen oil stain removal", "Cobweb removal"]
    },
    {
        "id": "service_cleaning_002",
        "categoryId": "cleaning",
        "headingId": "kitchen-deep",
        "name": "Kitchen Deep Cleaning",
        "description": "Intensive cleaning of kitchen surfaces, cabinets, and appliances.",
        "price": 999,
        "duration": 120,
        "rating": 4.7,
        "reviewCount": 85,
        "imageUrl": "https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&q=80",
        "isPopular": true,
        "features": ["Chimney cleaning", "Cabinet interior cleaning", "Appliance exterior wiping", "Floor scrubbing"]
    },
    {
        "id": "service_cleaning_003",
        "categoryId": "cleaning",
        "headingId": "bathroom-deep",
        "name": "Bathroom Deep Cleaning",
        "description": "Thorough cleaning and sanitization of bathrooms.",
        "price": 599,
        "duration": 60,
        "rating": 4.6,
        "reviewCount": 210,
        "imageUrl": "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&q=80",
        "isPopular": false,
        "features": ["Tile scrubbing", "Toilet bowl sanitization", "Mirror and glass cleaning", "Tap polishing"]
    },
    {
        "id": "service_cleaning_004",
        "categoryId": "cleaning",
        "headingId": "sofa-carpet",
        "name": "Sofa Shampooing (3 Seater)",
        "description": "Professional shampooing to remove dust and stains from your sofa.",
        "price": 799,
        "duration": 90,
        "rating": 4.9,
        "reviewCount": 150,
        "imageUrl": "https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&q=80",
        "isPopular": true,
        "features": ["Vacuuming", "Shampoo application", "Stain removal", "Drying"]
    },
    {
        "id": "service_cleaning_005",
        "categoryId": "cleaning",
        "headingId": "regular-cleaning",
        "name": "Basic Home Cleaning",
        "description": "Standard dusting, sweeping, and mopping for a tidy home.",
        "price": 499,
        "duration": 90,
        "rating": 4.5,
        "reviewCount": 60,
        "imageUrl": "https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&fit=crop&q=80",
        "isPopular": false,
        "features": ["Dusting surfaces", "Floor sweeping", "Wet mopping", "Trash removal"]
    },
    {
        "id": "service_appliance_001",
        "categoryId": "appliance-repair",
        "headingId": "ac-repair",
        "name": "AC Service (Split)",
        "description": "Comprehensive servicing for split AC units to ensure cooling efficiency.",
        "price": 599,
        "duration": 60,
        "rating": 4.8,
        "reviewCount": 340,
        "imageUrl": "https://images.unsplash.com/photo-1621905251189-08b45d6a269e?auto=format&fit=crop&q=80",
        "isPopular": true,
        "features": ["Filter cleaning", "Coil cleaning", "Gas pressure check", "Drain pipe cleaning"]
    },
    // Adding more diverse services to look "Original"
    {
        "id": "service_painting_001",
        "categoryId": "painting",
        "headingId": "interior",
        "name": "Wall Painting (1 Room)",
        "description": "Repainting walls for a single room (approx 10x10 ft).",
        "price": 2999,
        "duration": 480,
        "rating": 4.7,
        "reviewCount": 88,
        "imageUrl": "https://images.unsplash.com/photo-1562663474-6cbb3eaa4d14?auto=format&fit=crop&q=80",
        "isPopular": true,
        "features": ["Wall scraping", "Putty touch-up", "Primer application", "Two coats of paint"]
    },
    {
        "id": "service_painting_002",
        "categoryId": "painting",
        "headingId": "waterproofing",
        "name": "Bathroom Waterproofing",
        "description": "Treating bathroom walls and floors to prevent seepage.",
        "price": 1499,
        "duration": 240,
        "rating": 4.6,
        "reviewCount": 35,
        "imageUrl": "https://images.unsplash.com/photo-1621905252507-b35492cc74b4?auto=format&fit=crop&q=80",
        "isPopular": false,
        "features": ["Grouting", "Chemical coating", "Crack filling"]
    },
    {
        "id": "service_electrical_001",
        "categoryId": "electrical",
        "headingId": "fans-lights",
        "name": "Ceiling Fan Installation",
        "description": "Installation and assembly of ceiling fans.",
        "price": 199,
        "duration": 30,
        "rating": 4.8,
        "reviewCount": 250,
        "imageUrl": "https://images.unsplash.com/photo-1513506003013-d5316588d6f8?auto=format&fit=crop&q=80",
        "isPopular": true,
        "features": ["Fan assembly", "Mounting on hook", "Wiring connection", "Regulator setup"]
    },
    {
        "id": "service_pest_001",
        "categoryId": "pest-control",
        "headingId": "general-pest",
        "name": "General Pest Control (2 BHK)",
        "description": "Treatment for ants, cockroaches, and other common pests.",
        "price": 899,
        "duration": 60,
        "rating": 4.7,
        "reviewCount": 160,
        "imageUrl": "https://images.unsplash.com/photo-1585704032915-c3400ca199e7?auto=format&fit=crop&q=80",
        "isPopular": true,
        "features": ["Gel baiting", "Spray treatment", "Kitchen cabinet treatment"]
    }
];

const VALIDATED_USERS = [
    // Customers
    {
        "uid": "customer_001",
        "email": "amit.sen@example.in",
        "displayName": "Amit Sen",
        "phoneNumber": "+919830012345",
        "role": "customer",
        "profile": { "firstName": "Amit", "lastName": "Sen", "address": { "street": "Block DD, 42 Canal Street", "city": "Kolkata", "state": "WB", "zipCode": "700091" } }
    },
    {
        "uid": "customer_002",
        "email": "priya.banerjee@example.in",
        "displayName": "Priya Banerjee",
        "phoneNumber": "+919874598765",
        "role": "customer",
        "profile": { "firstName": "Priya", "lastName": "Banerjee", "address": { "street": "15 Ballygunge Place", "city": "Kolkata", "state": "WB", "zipCode": "700019" } }
    },
    // Providers Users
    {
        "uid": "provider_001",
        "email": "hello@shuddhicleaners.in",
        "displayName": "Shuddhi Cleaners",
        "phoneNumber": "+919433002233",
        "role": "provider",
        "profile": { "firstName": "Ritwik", "lastName": "Chakraborty" }
    },
    {
        "uid": "provider_002",
        "email": "contact@jalsathiplumbing.in",
        "displayName": "JalSathi Plumbing Co",
        "phoneNumber": "+919433001122",
        "role": "provider", // Should be provider
        "profile": { "firstName": "Sujoy", "lastName": "Basu" }
    },
    {
        "uid": "provider_003",
        "email": "support@easternelectric.in",
        "displayName": "Eastern Electric Care",
        "phoneNumber": "+919433334455",
        "role": "provider",
        "profile": { "firstName": "Ananya", "lastName": "Sarkar" }
    },
    {
        "uid": "provider_004",
        "email": "team@heritagepainters.in",
        "displayName": "Heritage Painters Collective",
        "phoneNumber": "+919830067890",
        "role": "provider",
        "profile": { "firstName": "Sanjay", "lastName": "Roy" }
    },
    {
        "uid": "provider_005",
        "email": "service@metrofix.in",
        "displayName": "MetroFix Services",
        "phoneNumber": "+919874098123",
        "role": "provider",
        "profile": { "firstName": "Mehul", "lastName": "Sharma" }
    }
];

const PROVIDERS_DATA = [
    {
        "id": "provider_profile_001",
        "userId": "provider_001",
        "businessName": "Shuddhi Cleaners Kolkata",
        "description": "Specialised housekeeping crew for premium apartments and gated communities across Kolkata.",
        "serviceCategories": ["deep-cleaning", "sanitisation", "housekeeping"],
        "serviceType": "Residential Cleaning",
        "experience": "7 years",
        "hourlyRate": 350,
        "serviceArea": "Kolkata, New Town, Salt Lake",
        "businessHours": "Mon-Sat: 8:00 AM - 8:00 PM",
        "contactInfo": {
            "email": "hello@shuddhicleaners.in",
            "phone": "+919433002233",
            "website": "https://shuddhicleaners.in",
            "address": { "street": "DLF IT Park, New Town", "city": "Kolkata", "state": "WB", "zipCode": "700156", "country": "IN" }
        },
        "address": "DLF IT Park, New Town, Kolkata, WB 700156",
        "isVerified": true,
        "verificationDocuments": [
            { "id": "doc_001_1", "type": "license", "name": "Trade License 2023", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2023-01-15" },
            { "id": "doc_001_2", "type": "certificate", "name": "KMC Sanitation Clearance", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2023-02-10" }
        ],
        "rating": 4.9,
        "reviewCount": 212,
        "completedJobs": 680,
        "status": "Active",
        "yearsInBusiness": 7
    },
    {
        "id": "provider_profile_002",
        "userId": "provider_002",
        "businessName": "JalSathi Plumbing & Water Care",
        "description": "Emergency plumbing response team specialising in high-rise maintenance and water quality fixes.",
        "serviceCategories": ["plumbing", "water-purifier", "bathroom-renovation"],
        "serviceType": "Plumbing & Water Systems",
        "experience": "9 years",
        "hourlyRate": 450,
        "serviceArea": "South Kolkata, Behala, Jadavpur",
        "businessHours": "24/7 Emergency Service",
        "contactInfo": {
            "email": "support@jalsathi.in",
            "phone": "+919163440122",
            "website": "https://jalsathi.in",
            "address": { "street": "42 Diamond Harbour Road, Behala", "city": "Kolkata", "state": "WB", "zipCode": "700034", "country": "IN" }
        },
        "address": "42 Diamond Harbour Road, Behala, Kolkata, WB 700034",
        "isVerified": true,
        "verificationDocuments": [
            { "id": "doc_002_1", "type": "id", "name": "GST Registration", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2022-05-20" },
            { "id": "doc_002_2", "type": "license", "name": "Plumbing Board License", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2022-06-01" }
        ],
        "rating": 4.7,
        "reviewCount": 168,
        "completedJobs": 540,
        "status": "Active",
        "yearsInBusiness": 9
    },
    {
        "id": "provider_profile_003",
        "userId": "provider_003",
        "businessName": "Eastern Electric Works",
        "description": "Certified electricians delivering smart lighting, load balancing and automation retrofits for Kolkata homes.",
        "serviceCategories": ["electrical", "automation", "smart-home"],
        "serviceType": "Electrical & Automation",
        "experience": "8 years",
        "hourlyRate": 400,
        "serviceArea": "Central Kolkata, Dalhousie, Park Street",
        "businessHours": "Mon-Sat: 9:00 AM - 7:00 PM",
        "contactInfo": {
            "email": "projects@easternelectric.in",
            "phone": "+919730288441",
            "website": "https://easternelectric.in",
            "address": { "street": "Martin Burn House, Dalhousie Square", "city": "Kolkata", "state": "WB", "zipCode": "700001", "country": "IN" }
        },
        "address": "Martin Burn House, Dalhousie Square, Kolkata, WB 700001",
        "isVerified": true,
        "verificationDocuments": [
            { "id": "doc_003_1", "type": "license", "name": "CEA License", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2023-03-15" },
            { "id": "doc_003_2", "type": "certificate", "name": "Supervisor Certificate", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2023-01-10" }
        ],
        "rating": 4.8,
        "reviewCount": 194,
        "completedJobs": 610,
        "status": "Active",
        "yearsInBusiness": 8
    },
    {
        "id": "provider_profile_004",
        "userId": "provider_004",
        "businessName": "Heritage Painters Collective",
        "description": "Boutique painting studio preserving Kolkata heritage homes with eco-friendly finishes and artisanal craftsmanship.",
        "serviceCategories": ["painting", "wall-treatment", "restoration"],
        "serviceType": "Painting & Restoration",
        "experience": "6 years",
        "hourlyRate": 550,
        "serviceArea": "Ballygunge, Alipore, South Kolkata",
        "businessHours": "Mon-Fri: 10:00 AM - 6:00 PM",
        "contactInfo": {
            "email": "studio@heritagepainters.in",
            "phone": "+919674110022",
            "website": "https://heritagepainters.in",
            "address": { "street": "12/1 Mayfair Road, Ballygunge", "city": "Kolkata", "state": "WB", "zipCode": "700019", "country": "IN" }
        },
        "address": "12/1 Mayfair Road, Ballygunge, Kolkata, WB 700019",
        "isVerified": true,
        "verificationDocuments": [
            { "id": "doc_004_1", "type": "id", "name": "GST Document", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2023-08-05" },
            { "id": "doc_004_2", "type": "certificate", "name": "Lead-Free Compliance", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2023-09-12" }
        ],
        "rating": 4.6,
        "reviewCount": 143,
        "completedJobs": 320,
        "status": "Pending Approval",
        "yearsInBusiness": 6
    },
    {
        "id": "provider_profile_005",
        "userId": "provider_005",
        "businessName": "MetroFix Appliance Care",
        "description": "Rapid-response appliance service with F-Gas certified technicians for modern Kolkata homes and cafes.",
        "serviceCategories": ["ac-service", "appliance-repair", "maintenance"],
        "serviceType": "Appliance Repair",
        "experience": "5 years",
        "hourlyRate": 300,
        "serviceArea": "New Town, Rajarhat, Sector V",
        "businessHours": "Mon-Sun: 9:00 AM - 9:00 PM",
        "contactInfo": {
            "email": "care@metrofix.in",
            "phone": "+919163775500",
            "website": "https://metrofix.in",
            "address": { "street": "Eco Station, Street 45, New Town", "city": "Kolkata", "state": "WB", "zipCode": "700156", "country": "IN" }
        },
        "address": "Eco Station, Street 45, New Town, Kolkata, WB 700156",
        "isVerified": true,
        "verificationDocuments": [
            { "id": "doc_005_1", "type": "license", "name": "F-Gas Certification", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2023-04-22" },
            { "id": "doc_005_2", "type": "id", "name": "ESIC Registration", "url": "https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf", "uploadedAt": "2023-02-28" }
        ],
        "rating": 4.7,
        "reviewCount": 158,
        "completedJobs": 455,
        "status": "Active",
        "yearsInBusiness": 5
    }
];


// Random generators for vastness
const MUMBAI_AREAS = [
    { area: 'Bandra West', zip: '400050', state: 'Maharashtra', city: 'Mumbai' },
    { area: 'Andheri East', zip: '400069', state: 'Maharashtra', city: 'Mumbai' },
    { area: 'Juhu', zip: '400049', state: 'Maharashtra', city: 'Mumbai' },
    { area: 'Powai', zip: '400076', state: 'Maharashtra', city: 'Mumbai' },
    { area: 'Colaba', zip: '400005', state: 'Maharashtra', city: 'Mumbai' }
];

const randomInt = (min: number, max: number) => Math.floor(Math.random() * (max - min + 1)) + min;
const randomFloat = (min: number, max: number) => Math.random() * (max - min) + min;

// Coordinates for Mumbai and Kolkata to generate realistic points
const CITIES = {
    Mumbai: { lat: 19.0760, lng: 72.8777 },
    Kolkata: { lat: 22.5726, lng: 88.3639 }
};

const getRandomLocation = (city: 'Mumbai' | 'Kolkata') => {
    const center = CITIES[city];
    return {
        latitude: center.lat + randomFloat(-0.05, 0.05),
        longitude: center.lng + randomFloat(-0.05, 0.05),
        formattedAddress: `${city}, India`
    };
};

export default function SeedPage() {
    const [status, setStatus] = useState('Idle');
    const [progress, setProgress] = useState(0);

    const runSeed = async () => {
        setStatus('Starting detailed & vast seed...');

        try {
            await signInAnonymously(auth);
            console.log('Signed in anonymously.');
        } catch (e) {
            console.error('Failed to sign in anonymously:', e);
            setStatus('Failed to sign in: ' + e);
            return;
        }

        let batch = writeBatch(db);
        let opCount = 0;
        const COMMIT_THRESHOLD = 450;

        const commitBatch = async () => {
            if (opCount > 0) {
                await batch.commit();
                console.log(`Committed ${opCount} operations.`);
                batch = writeBatch(db);
                opCount = 0;
            }
        };

        try {
            // 1. Categories & Headings
            setStatus('Seeding Categories...');
            for (const cat of CATEGORIES) {
                batch.set(doc(db, 'serviceCategories', cat.id), {
                    name: cat.name,
                    description: cat.description,
                    imageUrl: cat.imageUrl,
                    icon: cat.icon,
                    order: cat.order,
                    isActive: cat.isActive,
                    createdAt: Timestamp.now(),
                    updatedAt: Timestamp.now()
                });
                opCount++;
                for (const heading of cat.headings) {
                    batch.set(doc(db, 'serviceCategories', cat.id, 'headings', heading.id), {
                        name: heading.name,
                        order: heading.order,
                        isActive: heading.isActive,
                        createdAt: Timestamp.now()
                    });
                    opCount++;
                }
                if (opCount >= COMMIT_THRESHOLD) await commitBatch();
            }

            // 2. Services
            setStatus('Seeding Services...');
            for (const service of SERVICES) {
                batch.set(doc(db, 'services', service.id), {
                    name: service.name,
                    serviceName: service.name,
                    description: service.description,
                    price: service.price,
                    basePrice: service.price,
                    duration: service.duration,
                    rating: service.rating,
                    reviewCount: service.reviewCount,
                    imageUrl: service.imageUrl,
                    isPopular: service.isPopular,
                    features: service.features,
                    categoryId: service.categoryId,
                    headingId: service.headingId,
                    isActive: true,
                    createdAt: Timestamp.now(),
                    updatedAt: Timestamp.now(),
                    location: 'Mumbai & Kolkata'
                });
                opCount++;
                if (opCount >= COMMIT_THRESHOLD) await commitBatch();
            }

            // 3. Authenticated Users
            setStatus('Seeding Authenticated Users...');
            for (const user of VALIDATED_USERS) {
                const userData = {
                    name: user.displayName,
                    email: user.email,
                    phone: user.phoneNumber,
                    role: user.role,
                    isActive: true,
                    createdAt: Timestamp.now(),
                    photoURL: `https://i.pravatar.cc/150?u=${user.uid}`,
                    address: user.profile?.address || { city: 'Kolkata', country: 'IN' },
                    stats: { totalBookings: randomInt(5, 50), totalSpent: randomInt(5000, 50000) },
                    location: getRandomLocation('Kolkata')
                };
                batch.set(doc(db, 'users', user.uid), userData);
                opCount++;
            }

            // 4. Provider Profiles
            setStatus('Seeding Provider Profiles...');
            for (const provider of PROVIDERS_DATA) {
                batch.set(doc(db, 'providers', provider.userId), {
                    id: provider.userId,
                    businessName: provider.businessName,
                    description: provider.description,
                    serviceCategories: provider.serviceCategories,
                    contactInfo: provider.contactInfo,
                    address: provider.address,
                    serviceArea: provider.serviceArea,
                    hourlyRate: provider.hourlyRate,
                    businessHours: provider.businessHours,
                    serviceType: provider.serviceType,
                    experience: provider.experience,
                    isVerified: provider.isVerified,
                    verificationDocuments: provider.verificationDocuments.map(d => ({
                        ...d,
                        uploadedAt: Timestamp.fromDate(new Date(d.uploadedAt))
                    })),
                    location: getRandomLocation('Kolkata'),
                    rating: provider.rating,
                    reviewCount: provider.reviewCount,
                    completedJobs: provider.completedJobs,
                    yearsInBusiness: provider.yearsInBusiness,
                    status: provider.status,
                    joinDate: Timestamp.now(),
                    createdAt: Timestamp.now(),
                    updatedAt: Timestamp.now()
                });
                opCount++;
            }

            // 5. Random Users (Vastness)
            setStatus('Seeding Random Users...');
            for (let i = 0; i < 120; i++) {
                const userId = `user-gen-${i}`;
                const loc = MUMBAI_AREAS[i % MUMBAI_AREAS.length];
                const userData = {
                    name: `User ${i} Generated`,
                    email: `user${i}@generated.com`,
                    phone: `+9190000${randomInt(10000, 99999)}`,
                    role: 'customer',
                    isActive: true,
                    createdAt: Timestamp.now(),
                    photoURL: `https://i.pravatar.cc/150?u=${userId}`,
                    address: {
                        street: `Street ${i}`,
                        city: 'Mumbai',
                        area: loc.area,
                        zipCode: loc.zip,
                        state: loc.state,
                        country: 'India'
                    },
                    stats: { totalBookings: randomInt(0, 5), totalSpent: randomInt(0, 5000) },
                    location: getRandomLocation(loc.city === 'Mumbai' ? 'Mumbai' : 'Kolkata')
                };
                batch.set(doc(db, 'users', userId), userData);
                opCount++;
                if (opCount >= COMMIT_THRESHOLD) await commitBatch();
            }

            // 6. Admin Profile
            setStatus('Seeding Admin Profile...');
            batch.set(doc(db, 'adminProfiles', 'default'), {
                displayName: 'Aniket Superongo',
                title: 'System Administrator',
                email: 'admin@homigoe.com',
                location: 'Mumbai, India',
                bio: 'Super Admin with full access.',
                photoUrl: 'https://i.pravatar.cc/300?u=admin-superongo',
                createdAt: Timestamp.now(),
                preferences: {
                    digestSchedule: 'daily',
                    language: 'en',
                    timezone: 'IST',
                    notifications: {
                        email: true,
                        push: true,
                        sms: false,
                        slack: false
                    }
                },
                links: {
                    website: 'https://homigoe.com',
                    linkedin: 'linkedin.com/in/aniketsuperongo',
                    twitter: '@homigoe'
                }
            });
            opCount++;

            await commitBatch();
            setStatus('Seeding Complete! You can verify the data now.');
            console.log('Seeding complete!');
        } catch (err: any) {
            console.error(err);
            setStatus('Error: ' + err.message);
        }
    };

    return (
        <div className="p-10">
            <h1 className="text-2xl font-bold mb-4">Database Seeder</h1>
            <p className="mb-4">Click the button below to seed the database with improved data.</p>
            <button
                onClick={runSeed}
                className="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700"
            >
                Run Seeder
            </button>
            <div className="mt-4 p-4 border rounded bg-gray-50">
                <p>Status: <span className="font-semibold">{status}</span></p>
            </div>
        </div>
    );
}
