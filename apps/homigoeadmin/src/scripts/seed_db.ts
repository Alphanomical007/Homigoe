import admin from 'firebase-admin';
import { Timestamp } from 'firebase-admin/firestore';
import { initAdminOrThrow } from './_init_admin';
import {
    SERVICE_CATALOG,
    PROMOTIONS,
    CUSTOMERS,
    CITY_COORDS,
    PROVIDERS,
    INDIAN_NAMES,
    BUSINESS_SUFFIXES,
} from '../data/seed_data';

// --- SEED MODE ---
// SEED_MODE=demo (default): seeds a small, presentation-ready dataset.
// SEED_MODE=full: enables bulk synthetic users/providers.
// SEED_MODE=protush: seeds ONLY the Protush provider (and necessary dependencies) for focused testing.
// SEED_CLEAR_AUTH=1: additionally clears seeded Auth users (opt-in).
// SEED_CLEAR_DATA=0: skips Firestore data clearing.
const SEED_MODE = (process.env.SEED_MODE ?? 'demo').toLowerCase();
const IS_FULL_SEED = SEED_MODE === 'full';
const IS_PROTUSH_ONLY = SEED_MODE === 'protush';
const IS_DEMO = SEED_MODE === 'demo';

// Default to clearing Auth in Demo mode to ensure a clean slate (unless explicitly disabled)
const SHOULD_CLEAR_AUTH = process.env.SEED_CLEAR_AUTH === '1' || (IS_DEMO && process.env.SEED_CLEAR_AUTH !== '0');
const SHOULD_CLEAR_DATA = process.env.SEED_CLEAR_DATA !== '0';

console.log(`🔧 CONFIG: Mode=${SEED_MODE} | ClearData=${SHOULD_CLEAR_DATA} | ClearAuth=${SHOULD_CLEAR_AUTH}`);

const seedUidFromEmail = (email: string) => {
    const normalized = email.toLowerCase().trim();
    const safe = normalized.replace(/[^a-z0-9]/g, '_');
    return `seed_${safe}`.slice(0, 96);
};

const { db, projectId } = initAdminOrThrow();
console.log(`✅ Admin Initialized (projectId: ${projectId})`);

const CANONICAL_CATEGORY_IDS = new Set<string>(
    SERVICE_CATALOG.map((category) => category.id),
);

const CATEGORY_ALIASES: Record<string, string> = {
    'appliance-repair': 'appliance',
    appliance_repair: 'appliance',
    ac_repair: 'appliance',
    electrical: 'electrician',
    plumbing: 'plumber',
    home_cleaning: 'cleaning',
    salon_at_home: 'beauty',
    beauty_salon: 'beauty',
    dry_cleaning: 'laundry',
    packers_movers: 'moving',
    car_wash: 'auto-care',
    food: 'food-delivery',
    takeaway: 'food-delivery',
    insta_grocery: 'grocery',
    pharmacy: 'medicine',
    hotel_booking: 'travel',
    taxi: 'mobility',
    movie_tickets: 'entertainment',
};

function normalizeCategoryId(value: string): string {
    const normalized = value.trim().toLowerCase().replace(/\s+/g, '_');
    if (CANONICAL_CATEGORY_IDS.has(normalized)) {
        return normalized;
    }
    const alias = CATEGORY_ALIASES[normalized];
    return alias && CANONICAL_CATEGORY_IDS.has(alias) ? alias : normalized;
}

function normalizeCategoryIds(values: string[]): string[] {
    return [...new Set(values.map(normalizeCategoryId).filter((id) => CANONICAL_CATEGORY_IDS.has(id)))];
}

// --- TYPES ---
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
    savedAddresses: Array<{ addressLine1: string;[key: string]: unknown }>;
    [key: string]: unknown;
};

type FirebaseAuthErrorLike = { code?: unknown };
const getErrorCode = (err: unknown): string | undefined => {
    if (!err || typeof err !== 'object') return undefined;
    const code = (err as FirebaseAuthErrorLike).code;
    return typeof code === 'string' ? code : undefined;
};

function generateBusinessName(name: string, category: string) {
    const suffix = BUSINESS_SUFFIXES[Math.floor(Math.random() * BUSINESS_SUFFIXES.length)];
    const lastName = name.split(' ').pop() || name;
    return `${lastName} ${category.charAt(0).toUpperCase() + category.slice(1)} ${suffix}`;
}

const sleep = (ms: number) => new Promise(r => setTimeout(r, ms));

async function clearAuthUsers() {
    console.log("🧹 Clearing ALL Auth Users (Fresh Start)...");
    try {
        let listUsersResult;
        let count = 0;

        // In Demo/Reset mode, we wipe everything to allow a fresh seed.
        do {
            listUsersResult = await admin.auth().listUsers(1000, listUsersResult ? listUsersResult.pageToken : undefined);
            const uids = listUsersResult.users.map(u => u.uid);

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
    // Auth Clearing
    if (SHOULD_CLEAR_AUTH) {
        await clearAuthUsers();
        console.log("⏳ Cooling down after Auth Clear...");
        await sleep(2000);
    } else {
        console.log("ℹ️ Auth clear skipped (SEED_CLEAR_AUTH=0)");
    }

    if (!SHOULD_CLEAR_DATA) {
        console.log("ℹ️ Firestore clear skipped (SEED_CLEAR_DATA=0)");
        return;
    }

    console.log("🧹 Clearing old Firestore data...");
    const collections = [
        'services', 'categories', 'serviceCategories', 'bookings', 'wallets',
        'providers', 'users', 'promotions', 'config',
        'provider_earnings', 'withdrawals', 'provider_payout_requests',
        'notifications', 'admin_notifications', 'jobs', 'reviews'
    ];

    for (const col of collections) {
        // Special handling for bookings deep clean to remove subcollections
        if (col === 'bookings' || col === 'categories') {
            const docRefs = await db.collection(col).listDocuments();
            for (const doc of docRefs) {
                await db.recursiveDelete(doc);
            }
            continue;
        }

        const snapshot = await db.collection(col).get();
        if (snapshot.size === 0) continue;
        const batch = db.batch();
        snapshot.docs.forEach(doc => batch.delete(doc.ref));
        await batch.commit();
        console.log(`   - Cleared ${col}`);
    }
}

// --- MAIN SEED FUNCTION ---
async function seedDB() {
    await clearData();
    console.log(`🌌 Starting Seeding (Mode: ${SEED_MODE})...`);
    let batch = db.batch();

    // 0. ADMIN ACCOUNT
    console.log("   🛡️ Seeding Admin...");
    const adminEmail = "admin@homigoe.com";
    const adminUID = await safeCreateUser(adminEmail, "password123", 'seed_admin');
    if (adminUID) {
        await db.collection('users').doc(adminUID).set({
            uid: adminUID, email: adminEmail, displayName: "Homigoe Admin", role: "admin",
            isActive: true, createdAt: Timestamp.now(), bio: "Super Admin",
            location: "Kolkata, India", city: "Kolkata"
        }, { merge: true });

        await db.collection('adminProfiles').doc('default').set({
            displayName: 'Homigoe Admin', email: adminEmail, title: 'System Administrator',
            location: 'Kolkata, India', preferences: { notifications: { email: true, push: true }, theme: 'system' }
        }, { merge: true });

        try {
            await admin.auth().setCustomUserClaims(adminUID, { admin: true, role: 'admin' });
        } catch (e) {
            console.error("   ⚠️ Failed to set admin claims:", e);
        }
    }

    // 1. SERVICES & CATEGORIES (Common)
    console.log("   📦 Seeding Catalog...");
    const allServices: SeedService[] = [];

    let catIndex = 0;
    for (const cat of SERVICE_CATALOG) {
        const subCats = cat.subGroups.map(sg => sg.name);
        batch.set(db.collection('categories').doc(cat.id), {
            id: cat.id, name: cat.name, icon: cat.icon, imageUrl: cat.img,
            isActive: true, description: `Expert ${cat.name} solutions.`,
            subCategories: subCats, order: catIndex++, highlights: ["Verified Pros", "Safety First"]
        }, { merge: true });

        // Add to legacy 'serviceCategories' col for backwards compat
        batch.set(db.collection('serviceCategories').doc(cat.id), {
            id: cat.id, name: cat.name, icon: cat.icon, active: true
        }, { merge: true });

        for (let i = 0; i < cat.subGroups.length; i++) {
            const sub = cat.subGroups[i];
            const headingId = sub.name.toLowerCase().replace(/\s+/g, '_');
            batch.set(db.collection('categories').doc(cat.id).collection('subcategories').doc(headingId), {
                id: headingId, name: sub.name, order: i, isActive: true,
                description: `Professional ${sub.name} services`, imageUrl: cat.img
            }, { merge: true });

            for (const svc of sub.services) {
                const sId = `svc_${cat.id}_${svc.name.replace(/[^a-zA-Z0-9]/g, '').slice(0, 15)}`.toLowerCase();
                const basePriceRupees = svc.price;
                const basePriceCents = Math.round(basePriceRupees * 100);

                const sData = {
                    id: sId,
                    name: svc.name, serviceName: svc.name, serviceNameLower: svc.name.toLowerCase(),
                    description: svc.desc, detailedDescription: svc.desc,
                    basePriceCents: basePriceCents, basePrice: basePriceCents, price: basePriceRupees,
                    currency: 'INR', priceModel: 'fixed',
                    category: cat.name, categoryId: cat.id, headingId: headingId, categoryName: cat.name,
                    isActive: true, order: i,
                    imageUrl: svc.img || cat.img,
                    variants: [
                        { id: 'v1', name: 'Standard', price: basePriceCents, durationMinutes: svc.dur, isDefault: true, sortOrder: 0 },
                        { id: 'v2', name: 'Premium', price: Math.round(basePriceCents * 1.5), durationMinutes: Math.round(svc.dur * 1.25), isDefault: false, sortOrder: 1 }
                    ]
                };

                batch.set(db.collection('services').doc(sId), sData, { merge: true });
                allServices.push({ ...sData, basePrice: basePriceRupees, categoryId: cat.id } as SeedService);
            }
        }
    }
    await batch.commit(); batch = db.batch();

    // 2. PROVIDERS
    console.log("   👷 Seeding Providers...");
    // Filter providers based on mode
    let providersToSeed = IS_FULL_SEED ? [...PROVIDERS] : PROVIDERS; // Demo uses all 8
    if (IS_PROTUSH_ONLY) {
        providersToSeed = PROVIDERS.filter(p => p.email === 'protush@homigoe.com');
    }

    if (IS_FULL_SEED) {
        // Add synthetic providers logic here if needed (omitted for brevity as it was in original)
        // Re-adding essential extra providers for Kolkata testing if FULL
        const KOLKATA_CATALOG_IDS = SERVICE_CATALOG.map(c => c.id);
        let nameIndex = 0;
        KOLKATA_CATALOG_IDS.forEach((catId) => {
            for (let i = 1; i <= 3; i++) {
                const realName = INDIAN_NAMES[nameIndex++ % INDIAN_NAMES.length];
                const businessName = generateBusinessName(realName, catId);
                providersToSeed.push({
                    name: businessName, host: realName, email: `prov.${catId}.${i}@homigoe.com`,
                    categories: [catId], city: "Kolkata", exp: 5 + i, rating: 4.5,
                    description: "Generated Provider", documents: {}, status: 'Active'
                });
            }
        });
    }

    const provDocs: SeedProviderDoc[] = [];

    for (const p of providersToSeed) {
        const uid = await safeCreateUser(p.email, 'password123', seedUidFromEmail(p.email));
        if (!uid) continue;

        const nowTs = Timestamp.now();
        const resolvedCategories = normalizeCategoryIds(p.categories);
        if (resolvedCategories.length === 0) {
            continue;
        }
        const myCatServices = allServices.filter(s => resolvedCategories.includes(s.categoryId));
        const primaryCat = resolvedCategories[0];

        const pData = {
            uid, email: p.email, displayName: p.host, businessName: p.name,
            role: 'provider', photoURL: `https://ui-avatars.com/api/?name=${p.host.replace(' ', '+')}&background=random`,
            isVerified: p.status !== 'Pending Approval', isOnline: true, status: p.status || 'Active',
            categories: resolvedCategories, primaryCategory: primaryCat,
            services: resolvedCategories,
            serviceCategory: primaryCat,
            providerDetails: { serviceCategories: resolvedCategories },
            rating: p.rating, reviewCount: 50, experienceYears: p.exp,
            bio: p.bio || "Professional Service Provider",
            city: p.city, createdAt: nowTs, updatedAt: nowTs,
            latitude: CITY_COORDS[p.city]?.lat || 12.9716, longitude: CITY_COORDS[p.city]?.lng || 77.5946,
            address: `123, Somewhere in ${p.city}`,
            serviceCatalog: myCatServices,
            servicesOffered: myCatServices.map(s => s.id),
            // Financials
            bankDetails: { bankName: "HDFC", accountNumber: "1234567890", ifsc: "HDFC0001234", accountHolder: p.host },
            stats: { jobsCompleted: 15, totalRevenue: 45000.0, rating: p.rating }
        };

        batch.set(db.collection('users').doc(uid), pData, { merge: true });
        batch.set(db.collection('providers').doc(uid), pData, { merge: true });
        provDocs.push(pData as SeedProviderDoc);

        // Seeding Earnings/Payouts
        const exampleMonthlyAmount = 15000;
        batch.set(db.collection('provider_earnings').doc(uid), {
            providerId: uid, totalEarnings: exampleMonthlyAmount * 4, thisMonthEarnings: exampleMonthlyAmount,
            pendingAmount: 2000, withdrawnAmount: 10000,
            lastUpdated: nowTs
        }, { merge: true });
    }
    await batch.commit(); batch = db.batch();


    // 3. CUSTOMERS & WALLETS
    console.log("   👤 Seeding Customers...");
    const customerList = IS_FULL_SEED ? [...CUSTOMERS] : [CUSTOMERS[0]]; // Only Aniket for Demo
    const custDocs: SeedCustomerDoc[] = [];

    for (const c of customerList) {
        const uid = await safeCreateUser(c.email, 'password123', seedUidFromEmail(c.email));
        if (!uid) continue;
        const cData = {
            uid, email: c.email, displayName: c.name, role: 'customer',
            photoURL: `https://ui-avatars.com/api/?name=${c.name.replace(' ', '+')}`,
            isActive: true, createdAt: Timestamp.now(), bio: c.bio,
            savedAddresses: [{ id: 'home', title: 'Home', addressLine1: `123, ${c.area}`, city: c.city, isDefault: true }],
            walletBalance: 2500, city: c.city
        };
        batch.set(db.collection('users').doc(uid), cData, { merge: true });
        custDocs.push(cData as SeedCustomerDoc);

        // Seed Wallet
        batch.set(db.collection('wallets').doc(uid), {
            userId: uid, balance: 2500, currency: 'INR', updatedAt: Timestamp.now()
        }, { merge: true });

        batch.set(db.collection('wallets').doc(uid).collection('transactions').doc('txn_1'), {
            id: 'txn_1', amount: 3000, type: 'credit', description: 'Wallet Top-up',
            timestamp: Timestamp.fromDate(new Date(Date.now() - 86400000 * 5)), status: 'success'
        });
        batch.set(db.collection('wallets').doc(uid).collection('transactions').doc('txn_2'), {
            id: 'txn_2', amount: 500, type: 'debit', description: 'Payment for Cleaning',
            timestamp: Timestamp.fromDate(new Date(Date.now() - 86400000 * 2)), status: 'success'
        });
    }
    await batch.commit(); batch = db.batch();

    // 4. BOOKINGS (RICH STATE)
    console.log("   📅 Seeding Rich Bookings & History...");
    if (custDocs.length > 0 && provDocs.length > 0) {
        const c = custDocs[0]; // Aniket (Customer)

        // Helper to find provider for a service
        const getProvForSvc = (svc: SeedService) => {
            const competent = provDocs.filter(p => p.categories.includes(svc.categoryId));
            return competent.length > 0 ? competent[Math.floor(Math.random() * competent.length)] : provDocs[0];
        };

        const makeBooking = (id: string, st: string, svc: SeedService, prov: SeedProviderDoc, daysOffset: number) => {
            const date = new Date();
            date.setDate(date.getDate() + daysOffset);
            // Randomize time between 9am and 6pm
            date.setHours(9 + Math.floor(Math.random() * 9), 0, 0, 0);

            return {
                id, customerId: c.uid, customerName: c.displayName,
                providerId: prov.uid, providerName: prov.businessName,
                serviceId: svc.id, serviceName: svc.name, categoryId: svc.categoryId,
                status: st, otp: '1234',
                price: svc.basePrice, pricing: { total: svc.basePrice, currency: 'INR' },
                location: CITY_COORDS[c.city], address: c.savedAddresses[0].addressLine1,
                createdAt: Timestamp.now(), scheduledAt: Timestamp.fromDate(date),
                timeline: [{ status: st, timestamp: Timestamp.now(), title: `Booking ${st}` }]
            };
        };

        // A. HISTORICAL BOOKINGS (Last 6 months)
        const HISTORY_COUNT = 25;
        const historyStatuses = ['completed', 'completed', 'completed', 'cancelled'];

        for (let i = 0; i < HISTORY_COUNT; i++) {
            const svc = allServices[Math.floor(Math.random() * allServices.length)];
            const prov = getProvForSvc(svc);
            const daysAgo = Math.floor(Math.random() * 180) + 1;
            const status = historyStatuses[Math.floor(Math.random() * historyStatuses.length)];
            const bkId = `bk_hist_${i}`;

            const booking = makeBooking(bkId, status, svc, prov, -daysAgo);
            batch.set(db.collection('bookings').doc(bkId), booking);

            if (status === 'completed') {
                // Add Review
                batch.set(db.collection('reviews').doc(`rev_hist_${i}`), {
                    bookingId: bkId, customerId: c.uid, providerId: prov.uid,
                    rating: 4 + Math.round(Math.random()),
                    comment: ["Great job!", "Very professional.", "On time and efficient.", "Satisfactory service."][Math.floor(Math.random() * 4)],
                    createdAt: booking.scheduledAt
                });

                // Add Wallet Transaction (Debit)
                batch.set(db.collection('wallets').doc(c.uid).collection('transactions').doc(`txn_hist_${i}`), {
                    id: `txn_hist_${i}`, amount: svc.basePrice, type: 'debit', description: `Payment for ${svc.name}`,
                    timestamp: booking.scheduledAt, status: 'success'
                });
            }
        }

        // B. ACTIVE / UPCOMING BOOKINGS (Next 14 days)
        const UPCOMING_COUNT = 5;
        for (let i = 0; i < UPCOMING_COUNT; i++) {
            const svc = allServices[Math.floor(Math.random() * allServices.length)];
            const prov = getProvForSvc(svc);
            const daysAhead = Math.floor(Math.random() * 14) + 1;
            const bkId = `bk_up_${i}`;

            // First one is always "active/in_progress" for demo purposes, others "confirmed"
            const status = i === 0 ? 'in_progress' : 'confirmed';

            batch.set(db.collection('bookings').doc(bkId), makeBooking(bkId, status, svc, prov, daysAhead));
        }

        // C. PENDING REQUESTS (For Providers to Accept)
        // Ensure 'Protush' gets a good chunk of requests for the Provider App Demo
        const protush = provDocs.find(p => p.email === 'protush@homigoe.com');
        if (protush) {
            const PENDING_COUNT = 8;
            const cleaningSvcs = allServices.filter(s => s.categoryId === 'cleaning');

            for (let i = 0; i < PENDING_COUNT; i++) {
                const svc = cleaningSvcs[Math.floor(Math.random() * cleaningSvcs.length)] || allServices[0];
                const daysAhead = Math.floor(Math.random() * 7) + 1;
                const bkId = `bk_req_${i}`;

                batch.set(db.collection('bookings').doc(bkId), makeBooking(bkId, 'pending', svc, protush, daysAhead));
            }
        }
    }
    await batch.commit(); batch = db.batch();

    // 5. NOTIFICATIONS (Enriched)
    console.log("   🔔 Seeding Rich Notifications...");
    if (custDocs.length > 0) {
        const c = custDocs[0];
        const NOTIF_COUNT = 15;
        const tasks = [
            "Your booking #BK123 is confirmed", "Rate your service with Protush",
            "Wallet topped up successfully", "New offer: 20% off on Cleaning",
            "Service scheduled for tomorrow", "Refund processed"
        ];

        for (let i = 0; i < NOTIF_COUNT; i++) {
            batch.set(db.collection('notifications').doc(`notif_gen_${i}`), {
                userId: c.uid,
                title: ["Booking Update", "Offer Alert", "Wallet Update", "System"][Math.floor(Math.random() * 4)],
                body: tasks[Math.floor(Math.random() * tasks.length)],
                type: "general",
                read: Math.random() > 0.3,
                createdAt: Timestamp.fromDate(new Date(Date.now() - Math.floor(Math.random() * 86400000 * 10)))
            });
        }
    }
    await batch.commit(); batch = db.batch();


    // 6. EXTRAS
    console.log("   🎄 Seeding Extras...");
    // 6. EXTRAS
    console.log("   🎄 Seeding Extras...");
    // Force Christmas theme for consistency
    const seasonalConfig = { themeMode: 'christmas', snowEnabled: true };
    batch.set(db.collection('config').doc('global'), { ...seasonalConfig, maintenanceMode: false, updatedAt: Timestamp.now() }, { merge: true });

    // Sync Admin Settings so the UI reflects the true state
    batch.set(db.collection('settings').doc('system'), {
        seasonal: seasonalConfig,
        company: { name: 'Homigoe', email: 'admin@homigoe.com', phone: '', address: '', businessHours: '' },
        platform: { serviceCommission: 15, minBookingAmount: 100, cancellationCharge: 10, maxServiceRadius: 25 },
        notifications: { email: true, sms: true, push: true, bookingAlerts: true },
        security: { twoFactorAuth: false, sessionTimeout: 30 },
        localization: { language: 'English', timeZone: 'IST', currency: 'INR', dateFormat: 'DD/MM/YYYY' }
    }, { merge: true });
    for (const p of PROMOTIONS) {
        batch.set(db.collection('promotions').doc(p.id), { ...p, createdAt: Timestamp.now() }, { merge: true });
    }
    await batch.commit();

    console.log("✅ SEED COMPLETE.");
}

seedDB().catch(e => {
    console.error("FATAL SEED ERROR:", e);
    process.exit(1);
});
