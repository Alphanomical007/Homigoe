const TAX_RATE = 0.18;

const providerLocations = {
    provider_001: {
        latitude: 22.5868,
        longitude: 88.4173,
        address: 'Amino Bhavan, DN 46, Sector V, Bidhannagar, Kolkata 700091',
    },
    provider_002: {
        latitude: 22.5012,
        longitude: 88.3201,
        address: '42 Diamond Harbour Road, Behala, Kolkata 700034',
    },
    provider_003: {
        latitude: 22.5723,
        longitude: 88.3639,
        address: 'Martin Burn House, Dalhousie Square, Kolkata 700001',
    },
    provider_004: {
        latitude: 22.5336,
        longitude: 88.3476,
        address: '12/1 Mayfair Road, Ballygunge, Kolkata 700019',
    },
    provider_005: {
        latitude: 22.6044,
        longitude: 88.413,
        address: 'Eco Station, Street 45, New Town, Kolkata 700156',
    },
    provider_006: {
        latitude: 22.5779,
        longitude: 88.4305,
        address: 'EP Block, Sector V, Salt Lake, Kolkata 700091',
    },
    provider_007: {
        latitude: 22.539,
        longitude: 88.3636,
        address: 'Quest Mall, Syed Amir Ali Avenue, Kolkata 700017',
    },
    provider_008: {
        latitude: 22.5416,
        longitude: 88.4017,
        address: 'Topsia Industrial Estate, Kolkata 700039',
    },
    provider_009: {
        latitude: 22.5798,
        longitude: 88.4315,
        address: 'Infinity Benchmark, Sector V, Kolkata 700091',
    },
    provider_010: {
        latitude: 22.5025,
        longitude: 88.3615,
        address: 'South City Business Park, Prince Anwar Shah Road, Kolkata 700068',
    },
    provider_011: {
        latitude: 22.4959,
        longitude: 88.3658,
        address: 'Prince Anwar Shah Road, Tollygunge, Kolkata 700033',
    },
    provider_012: {
        latitude: 22.5934,
        longitude: 88.4796,
        address: 'Rajarhat Logistics Hub, Kolkata 700135',
    },
};

const customers = [
    {
        id: 'customer_001',
        name: 'Amit Sen',
        email: 'amit.sen@example.in',
        phone: '+919830012345',
        address: {
            street: 'Block DD, 42 Canal Street',
            city: 'Kolkata',
            state: 'WB',
            zipCode: '700091',
            country: 'IN',
        },
        location: { latitude: 22.5867, longitude: 88.4173 },
    },
    {
        id: 'customer_002',
        name: 'Priya Banerjee',
        email: 'priya.banerjee@example.in',
        phone: '+919874598765',
        address: {
            street: '15 Ballygunge Place',
            city: 'Kolkata',
            state: 'WB',
            zipCode: '700019',
            country: 'IN',
        },
        location: { latitude: 22.5232, longitude: 88.3654 },
    },
    {
        id: 'customer_003',
        name: 'Rahul Ghosh',
        email: 'rahul.ghosh@example.in',
        phone: '+919903065432',
        address: {
            street: '88/4 Action Area I, New Town',
            city: 'Kolkata',
            state: 'WB',
            zipCode: '700156',
            country: 'IN',
        },
        location: { latitude: 22.5814, longitude: 88.4679 },
    },
    {
        id: 'customer_004',
        name: 'Sneha Mukherjee',
        email: 'sneha.mukherjee@example.in',
        phone: '+919830024680',
        address: {
            street: '9/1 Prince Anwar Shah Road',
            city: 'Kolkata',
            state: 'WB',
            zipCode: '700033',
            country: 'IN',
        },
        location: { latitude: 22.4998, longitude: 88.3503 },
    },
    {
        id: 'customer_005',
        name: 'Arjun Dutta',
        email: 'arjun.dutta@example.in',
        phone: '+919874098765',
        address: {
            street: '28 Diamond Harbour Road',
            city: 'Kolkata',
            state: 'WB',
            zipCode: '700034',
            country: 'IN',
        },
        location: { latitude: 22.5084, longitude: 88.3261 },
    },
];

const providers = [
    {
        id: 'provider_001',
        profileId: 'provider_profile_001',
        name: 'Shuddhi Cleaners Kolkata',
        location: providerLocations.provider_001,
    },
    {
        id: 'provider_002',
        profileId: 'provider_profile_002',
        name: 'JalSathi Plumbing & Water Care',
        location: providerLocations.provider_002,
    },
    {
        id: 'provider_003',
        profileId: 'provider_profile_003',
        name: 'Eastern Electric Works',
        location: providerLocations.provider_003,
    },
    {
        id: 'provider_004',
        profileId: 'provider_profile_004',
        name: 'Heritage Painters Collective',
        location: providerLocations.provider_004,
    },
    {
        id: 'provider_005',
        profileId: 'provider_profile_005',
        name: 'MetroFix Appliance Care',
        location: providerLocations.provider_005,
    },
    {
        id: 'provider_006',
        profileId: 'provider_profile_006',
        name: 'Craftsmen Guild Kolkata',
        location: providerLocations.provider_006,
    },
    {
        id: 'provider_007',
        profileId: 'provider_profile_007',
        name: 'UrbanGlam Salon Collective',
        location: providerLocations.provider_007,
    },
    {
        id: 'provider_008',
        profileId: 'provider_profile_008',
        name: 'SwiftKart Runners',
        location: providerLocations.provider_008,
    },
    {
        id: 'provider_009',
        profileId: 'provider_profile_009',
        name: 'TaskGenius Concierge',
        location: providerLocations.provider_009,
    },
    {
        id: 'provider_010',
        profileId: 'provider_profile_010',
        name: 'ShieldSure Pest Experts',
        location: providerLocations.provider_010,
    },
    {
        id: 'provider_011',
        profileId: 'provider_profile_011',
        name: 'Celebrio Mehendi Artistry',
        location: providerLocations.provider_011,
    },
    {
        id: 'provider_012',
        profileId: 'provider_profile_012',
        name: 'SpinCycle Laundry Co.',
        location: providerLocations.provider_012,
    },
];

const providersByProfileId = new Map(providers.map((provider) => [provider.profileId, provider]));

const services = [
    {
        id: 'svc_kol_hs_01',
        providerProfileId: 'provider_profile_001',
        name: 'Express Home Cleaning',
        category: 'home-cleaning',
        basePrice: 1099,
        addOnOptions: [
            { name: 'Balcony glass polish', amount: 249 },
            { name: 'Mattress steam sanitisation', amount: 599 },
        ],
        defaultRequirements: 'Customer to provide running water, power backup, and elevator access where available.',
        defaultInstructions: 'Collect visitor pass from security and coordinate lift usage before unloading tools.',
    },
    {
        id: 'svc_kol_hs_03',
        providerProfileId: 'provider_profile_002',
        name: 'Emergency Plumber 90-Min SLA',
        category: 'plumbing',
        basePrice: 1499,
        addOnOptions: [
            { name: 'Temporary bypass piping', amount: 999 },
            { name: 'Water quality lab test', amount: 1399 },
        ],
        defaultRequirements: 'Isolate riser leaks and stabilise booster pumps on upper floors.',
        defaultInstructions: 'Collect access key card from concierge before work begins.',
    },
    {
        id: 'svc_kol_hs_04',
        providerProfileId: 'provider_profile_003',
        name: 'QuickFix Electrician On Call',
        category: 'electrical',
        basePrice: 999,
        addOnOptions: [
            { name: 'Smart switch setup', amount: 499 },
            { name: 'Ceiling fan installation', amount: 699 },
        ],
        defaultRequirements: 'Provide ladder access for ceiling fixtures and ensure MCB room is unlocked.',
        defaultInstructions: 'Share photos of the issue via app prior to visit for faster fix readiness.',
    },
    {
        id: 'svc_kol_hs_06',
        providerProfileId: 'provider_profile_004',
        name: 'Professional Painting Setup',
        category: 'painting',
        basePrice: 3999,
        addOnOptions: [
            { name: 'Scaffolding setup', amount: 2499 },
            { name: 'Waterproof primer coat', amount: 1099 },
        ],
        defaultRequirements: 'Confirm paint brand, wall area, and access to water and power for sanding tools.',
        defaultInstructions: 'Book lift for material movement and secure parking for paint van.',
    },
    {
        id: 'svc_kol_hs_02',
        providerProfileId: 'provider_profile_005',
        name: 'AC On-Demand Jetwash',
        category: 'ac-service',
        basePrice: 1199,
        addOnOptions: [
            { name: 'Outdoor unit foam wash', amount: 399 },
            { name: 'Gas top-up (per 100g)', amount: 349 },
        ],
        defaultRequirements: 'Ensure outdoor unit access, running water, and power supply near the installation.',
        defaultInstructions: 'Coordinate access with watchman, protect interiors with floor covers before starting.',
    },
    {
        id: 'svc_kol_hs_05',
        providerProfileId: 'provider_profile_006',
        name: 'On-Demand Carpenter & Fixtures',
        category: 'carpentry',
        basePrice: 1499,
        addOnOptions: [
            { name: 'Modular hinge replacement', amount: 299 },
            { name: 'Custom shelving (per running ft)', amount: 449 },
        ],
        defaultRequirements: 'Confirm lift access for heavy items and keep area cleared for saw work if required.',
        defaultInstructions: 'Share fixture photos and dimensions before booking to ensure correct tooling.',
    },
    {
        id: 'svc_kol_pc_01',
        providerProfileId: 'provider_profile_007',
        name: 'Premium Salon At Home',
        category: 'personal-care',
        basePrice: 1999,
        addOnOptions: [
            { name: 'Gel manicure upgrade', amount: 399 },
            { name: 'Gold facial mask', amount: 599 },
        ],
        defaultRequirements: 'Provide well-lit space near a plug point and seating for two stylists.',
        defaultInstructions: 'Ensure running water availability and inform security of stylist arrival.',
    },
    {
        id: 'svc_kol_hld_01',
        providerProfileId: 'provider_profile_008',
        name: 'Anything from Anywhere Runner',
        category: 'hyperlocal',
        basePrice: 149,
        addOnOptions: [
            { name: 'Extra stop surcharge', amount: 39 },
            { name: 'Heavy parcel handling', amount: 59 },
        ],
        defaultRequirements: 'Provide clear pickup and drop instructions with contact numbers for both locations.',
        defaultInstructions: 'Upload gate passes where required; enable tips for peak hour motivation.',
    },
    {
        id: 'svc_kol_get_01',
        providerProfileId: 'provider_profile_009',
        name: 'Post a Custom Task',
        category: 'concierge',
        basePrice: 499,
        addOnOptions: [
            { name: 'Verified specialist sourcing', amount: 299 },
            { name: 'Rush coordination', amount: 199 },
        ],
        defaultRequirements: 'Describe task scope, location, and any access permissions needed for the runner.',
        defaultInstructions: 'Attach supporting documents if specialised authorization is required.',
    },
    {
        id: 'svc_kol_hs_07',
        providerProfileId: 'provider_profile_010',
        name: 'Downtown Pest Shield',
        category: 'pest-control',
        basePrice: 1499,
        addOnOptions: [
            { name: 'Kitchen deep gel treatment', amount: 349 },
            { name: 'Termite drill-fill treatment', amount: 699 },
        ],
        defaultRequirements: 'Remove exposed food items, cover aquariums, and keep pets away during treatment.',
        defaultInstructions: 'Provide building pest log if available and coordinate elevator for chemical kits.',
    },
    {
        id: 'svc_kol_pc_03',
        providerProfileId: 'provider_profile_011',
        name: 'Mehendi Artist On-Call',
        category: 'events-beauty',
        basePrice: 2499,
        addOnOptions: [
            { name: 'Bridal premium design', amount: 1499 },
            { name: 'Glitter embellishments', amount: 399 },
        ],
        defaultRequirements: 'Provide comfortable seating and lighting; arrange small table for cones and towels.',
        defaultInstructions: 'Share design references via app chat a day in advance for stencil prep.',
    },
    {
        id: 'svc_kol_pc_07',
        providerProfileId: 'provider_profile_012',
        name: 'Laundry & Dry Cleaning Dash',
        category: 'laundry',
        basePrice: 349,
        addOnOptions: [
            { name: 'Premium steam press', amount: 59 },
            { name: 'Stain treatment per garment', amount: 79 },
        ],
        defaultRequirements: 'Provide pickup window and share apartment drop instructions; separate delicate items in labelled bags.',
        defaultInstructions: 'Enable cashless payment or keep exact change ready for COD orders.',
    },
].map((service) => {
    const provider = providersByProfileId.get(service.providerProfileId);
    return {
        ...service,
        providerId: provider ? provider.id : null,
        providerName: provider ? provider.name : null,
    };
});

const servicesById = new Map(services.map((service) => [service.id, service]));
const customersById = new Map(customers.map((customer) => [customer.id, customer]));
const providersById = new Map(providers.map((provider) => [provider.id, provider]));

const providerServiceMap = services.reduce((accumulator, service) => {
    if (!service.providerId) {
        return accumulator;
    }
    if (!accumulator[service.providerId]) {
        accumulator[service.providerId] = [];
    }
    accumulator[service.providerId].push(service.id);
    return accumulator;
}, {});

const defaultStatusDistribution = [
    { status: 'completed', count: 24, paymentStatus: 'paid', needsRating: true, needsCompletedAt: true },
    { status: 'in_progress', count: 16, paymentStatus: 'paid', needsRating: false, needsCompletedAt: false },
    { status: 'pending', count: 20, paymentStatus: 'pending', needsRating: false, needsCompletedAt: false },
    { status: 'confirmed', count: 10, paymentStatus: 'paid', needsRating: false, needsCompletedAt: false },
    { status: 'cancelled', count: 6, paymentStatus: 'refund_initiated', needsRating: false, needsCompletedAt: false },
];

const baseBookingDefinitions = [
    {
        id: 'order_kol_001',
        customerId: 'customer_001',
        serviceId: 'svc_kol_hs_01',
        providerId: 'provider_001',
        status: 'completed',
        paymentStatus: 'paid',
        scheduledDate: '2025-10-10T04:30:00Z',
        scheduledTimeSlot: '10:00-14:00',
        completedAt: '2025-10-10T09:55:00Z',
        createdAt: '2025-10-07T05:15:00Z',
        updatedAt: '2025-10-10T11:45:00Z',
        requirements: 'Focus on modular kitchen degreasing and balcony glass polishing.',
        requirementImages: [],
        specialInstructions: 'Security will provide visitor pass at gate.',
        rating: 5,
        review: {
            rating: 5,
            comment: 'Team finished ahead of time and left the kitchen spotless.',
            createdAt: '2025-10-10T11:45:00Z',
        },
        pricing: {
            basePrice: 1099,
            addOnAmount: 249,
            discount: 0,
        },
        location: {
            latitude: 22.5867,
            longitude: 88.4173,
            formattedAddress: 'Block DD, 42 Canal Street, Kolkata 700091',
        },
    },
    {
        id: 'order_kol_002',
        customerId: 'customer_002',
        serviceId: 'svc_kol_hs_02',
        providerId: 'provider_005',
        status: 'in_progress',
        paymentStatus: 'paid',
        scheduledDate: '2025-10-24T04:30:00Z',
        scheduledTimeSlot: '09:00-12:00',
        createdAt: '2025-10-20T09:40:00Z',
        updatedAt: '2025-10-24T05:10:00Z',
        requirements: 'Outdoor unit on balcony; bring ladder for top unit access.',
        requirementImages: ['https://picsum.photos/800/600?random=512'],
        specialInstructions: 'Parking available in driveway, please bring floor covers.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 1199,
            addOnAmount: 399,
            discount: 150,
        },
        location: {
            latitude: 22.5232,
            longitude: 88.3654,
            formattedAddress: '15 Ballygunge Place, Kolkata 700019',
        },
    },
    {
        id: 'order_kol_003',
        customerId: 'customer_003',
        serviceId: 'svc_kol_hs_03',
        providerId: 'provider_002',
        status: 'confirmed',
        paymentStatus: 'pending',
        scheduledDate: '2025-10-26T13:30:00Z',
        scheduledTimeSlot: '19:00-21:00',
        createdAt: '2025-10-24T16:55:00Z',
        updatedAt: '2025-10-25T07:20:00Z',
        requirements: 'Isolate booster pump leak on 18th floor utility shaft.',
        requirementImages: ['https://picsum.photos/800/600?random=513'],
        specialInstructions: 'Collect access key card from concierge desk.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 1499,
            addOnAmount: 999,
            discount: 0,
        },
        location: {
            latitude: 22.5814,
            longitude: 88.4679,
            formattedAddress: 'Tower 5, Greenfield Heights, Kolkata 700156',
        },
    },
    {
        id: 'order_kol_004',
        customerId: 'customer_004',
        serviceId: 'svc_kol_hs_04',
        providerId: 'provider_003',
        status: 'scheduled',
        paymentStatus: 'advance_paid',
        scheduledDate: '2025-10-28T04:00:00Z',
        scheduledTimeSlot: '10:00-16:00',
        createdAt: '2025-10-22T08:10:00Z',
        updatedAt: '2025-10-24T06:35:00Z',
        requirements: 'Resolve smart switch glitches and rebalance load across MCBs.',
        requirementImages: [],
        specialInstructions: 'Basement parking slot B12 reserved for van.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 999,
            addOnAmount: 499,
            discount: 0,
        },
        location: {
            latitude: 22.4998,
            longitude: 88.3503,
            formattedAddress: '9/1 Prince Anwar Shah Road, Kolkata 700033',
        },
    },
    {
        id: 'order_kol_005',
        customerId: 'customer_005',
        serviceId: 'svc_kol_hs_07',
        providerId: 'provider_010',
        status: 'cancelled',
        paymentStatus: 'refund_initiated',
        scheduledDate: '2025-10-19T06:00:00Z',
        scheduledTimeSlot: '12:00-14:00',
        createdAt: '2025-10-16T10:55:00Z',
        updatedAt: '2025-10-18T11:30:00Z',
        cancelledAt: '2025-10-18T11:30:00Z',
        cancellationReason: 'Rescheduled due to family travel',
        requirements: 'Kitchen-safe treatment requested with follow-up audit.',
        requirementImages: [],
        specialInstructions: 'Please coordinate with watchman before arrival.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 1499,
            addOnAmount: 349,
            discount: 0,
        },
        location: {
            latitude: 22.5084,
            longitude: 88.3261,
            formattedAddress: '28 Diamond Harbour Road, Kolkata 700034',
        },
    },
    {
        id: 'order_kol_006',
        customerId: 'customer_003',
        serviceId: 'svc_kol_hs_05',
        providerId: 'provider_006',
        status: 'pending',
        paymentStatus: 'pending',
        scheduledDate: '2025-11-05T05:30:00Z',
        scheduledTimeSlot: '11:00-14:00',
        createdAt: '2025-11-01T07:10:00Z',
        updatedAt: '2025-11-02T08:25:00Z',
        requirements: 'Install custom shelving in study and fix loose wardrobe hinges.',
        requirementImages: ['https://picsum.photos/800/600?random=514'],
        specialInstructions: 'Call ahead to coordinate lift availability; workspace cleared in advance.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 1499,
            addOnAmount: 449,
            discount: 0,
        },
        location: {
            latitude: 22.5814,
            longitude: 88.4679,
            formattedAddress: 'Tower 5, Greenfield Heights, Kolkata 700156',
        },
    },
    {
        id: 'order_kol_007',
        customerId: 'customer_004',
        serviceId: 'svc_kol_hs_06',
        providerId: 'provider_004',
        status: 'confirmed',
        paymentStatus: 'advance_paid',
        scheduledDate: '2025-11-12T04:30:00Z',
        scheduledTimeSlot: '10:00-16:00',
        createdAt: '2025-11-03T09:00:00Z',
        updatedAt: '2025-11-09T06:30:00Z',
        requirements: 'Repaint living room and balcony with washable emulsion and moisture barrier.',
        requirementImages: ['https://picsum.photos/800/600?random=515'],
        specialInstructions: 'Book lift slot for material movement; keep protective sheets ready at site.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 3999,
            addOnAmount: 2499,
            discount: 250,
        },
        location: {
            latitude: 22.4998,
            longitude: 88.3503,
            formattedAddress: '9/1 Prince Anwar Shah Road, Kolkata 700033',
        },
    },
    {
        id: 'order_kol_008',
        customerId: 'customer_002',
        serviceId: 'svc_kol_pc_01',
        providerId: 'provider_007',
        status: 'completed',
        paymentStatus: 'paid',
        scheduledDate: '2025-10-05T08:00:00Z',
        scheduledTimeSlot: '10:00-13:00',
        completedAt: '2025-10-05T12:30:00Z',
        createdAt: '2025-10-02T07:20:00Z',
        updatedAt: '2025-10-05T13:10:00Z',
        requirements: 'Include hair spa and manicure; ensure disposable kits carried.',
        requirementImages: ['https://picsum.photos/800/600?random=516'],
        specialInstructions: 'Inform security about two stylists arriving together.',
        rating: 5,
        review: {
            rating: 5,
            comment: 'Stylists were professional and maintained impeccable hygiene.',
            createdAt: '2025-10-05T13:10:00Z',
        },
        pricing: {
            basePrice: 1999,
            addOnAmount: 599,
            discount: 200,
        },
        location: {
            latitude: 22.5232,
            longitude: 88.3654,
            formattedAddress: '15 Ballygunge Place, Kolkata 700019',
        },
    },
    {
        id: 'order_kol_009',
        customerId: 'customer_005',
        serviceId: 'svc_kol_hld_01',
        providerId: 'provider_008',
        status: 'in_progress',
        paymentStatus: 'pending',
        scheduledDate: '2025-10-18T05:30:00Z',
        scheduledTimeSlot: '08:00-10:00',
        createdAt: '2025-10-18T04:45:00Z',
        updatedAt: '2025-10-18T06:00:00Z',
        requirements: 'Pickup medicines from nearby pharmacy and deliver to Park Street office reception.',
        requirementImages: [],
        specialInstructions: 'Share live location en route; cash-on-delivery amount ₹640.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 149,
            addOnAmount: 39,
            discount: 0,
        },
        location: {
            latitude: 22.5084,
            longitude: 88.3261,
            formattedAddress: '28 Diamond Harbour Road, Kolkata 700034',
        },
    },
    {
        id: 'order_kol_010',
        customerId: 'customer_001',
        serviceId: 'svc_kol_get_01',
        providerId: 'provider_009',
        status: 'pending',
        paymentStatus: 'pending',
        scheduledDate: '2025-11-02T05:00:00Z',
        scheduledTimeSlot: '12:00-16:00',
        createdAt: '2025-10-30T06:15:00Z',
        updatedAt: '2025-10-31T08:45:00Z',
        requirements: 'Arrange passport renewal appointment and collect supporting documents from resident.',
        requirementImages: [],
        specialInstructions: 'Upload completed forms for review before submitting to facilitation center.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 499,
            addOnAmount: 299,
            discount: 0,
        },
        location: {
            latitude: 22.5867,
            longitude: 88.4173,
            formattedAddress: 'Block DD, 42 Canal Street, Kolkata 700091',
        },
    },
    {
        id: 'order_kol_011',
        customerId: 'customer_004',
        serviceId: 'svc_kol_pc_03',
        providerId: 'provider_011',
        status: 'confirmed',
        paymentStatus: 'advance_paid',
        scheduledDate: '2025-11-15T04:30:00Z',
        scheduledTimeSlot: '13:00-17:00',
        createdAt: '2025-11-05T09:25:00Z',
        updatedAt: '2025-11-10T07:40:00Z',
        requirements: 'Bridal mehendi full hand with family package add-on.',
        requirementImages: ['https://picsum.photos/800/600?random=517'],
        specialInstructions: 'Set up near balcony for ventilation; provide two chairs and side table.',
        rating: null,
        review: null,
        pricing: {
            basePrice: 2499,
            addOnAmount: 1499,
            discount: 0,
        },
        location: {
            latitude: 22.4998,
            longitude: 88.3503,
            formattedAddress: '9/1 Prince Anwar Shah Road, Kolkata 700033',
        },
    },
    {
        id: 'order_kol_012',
        customerId: 'customer_002',
        serviceId: 'svc_kol_pc_07',
        providerId: 'provider_012',
        status: 'completed',
        paymentStatus: 'paid',
        scheduledDate: '2025-10-12T05:00:00Z',
        scheduledTimeSlot: '08:00-10:00',
        completedAt: '2025-10-14T04:45:00Z',
        createdAt: '2025-10-11T06:20:00Z',
        updatedAt: '2025-10-14T05:00:00Z',
        requirements: 'Include delicate garments separate with stain treatment on linen set.',
        requirementImages: [],
        specialInstructions: 'Pickup from concierge desk; drop-off after 7 PM preferred.',
        rating: 4,
        review: {
            rating: 4,
            comment: 'Clothes arrived crisp and well-packed; delivery updates were timely.',
            createdAt: '2025-10-14T05:00:00Z',
        },
        pricing: {
            basePrice: 349,
            addOnAmount: 79,
            discount: 0,
        },
        location: {
            latitude: 22.5232,
            longitude: 88.3654,
            formattedAddress: '15 Ballygunge Place, Kolkata 700019',
        },
    },
];

function roundToTwo(value) {
    return Math.round(value * 100) / 100;
}

function calculatePricing({ basePrice, addOnAmount = 0, discount = 0 }) {
    const subtotal = basePrice + addOnAmount;
    const tax = roundToTwo(subtotal * TAX_RATE);
    const total = roundToTwo(subtotal + tax - discount);
    return {
        basePrice,
        subtotal,
        tax,
        discount,
        total,
        currency: 'INR',
    };
}

function formatAddress(address) {
    if (!address) {
        return '';
    }
    const parts = [address.street, `${address.city} ${address.zipCode}`.trim()];
    return parts.filter(Boolean).join(', ');
}

function pickRandom(list, fallback = null) {
    if (!Array.isArray(list) || list.length === 0) {
        return fallback;
    }
    const index = Math.floor(Math.random() * list.length);
    return list[index];
}

function buildBaseBooking(definition) {
    const customer = customersById.get(definition.customerId);
    const service = servicesById.get(definition.serviceId);
    const provider = providersById.get(definition.providerId || (service && service.providerId));

    if (!customer || !service || !provider) {
        throw new Error(`Invalid base booking definition: ${definition.id}`);
    }

    const pricing = calculatePricing({
        basePrice: definition.pricing && typeof definition.pricing.basePrice === 'number' ? definition.pricing.basePrice : service.basePrice,
        addOnAmount: definition.pricing && typeof definition.pricing.addOnAmount === 'number' ? definition.pricing.addOnAmount : 0,
        discount: definition.pricing && typeof definition.pricing.discount === 'number' ? definition.pricing.discount : 0,
    });

    const location = definition.location || (customer.location
        ? {
              latitude: customer.location.latitude,
              longitude: customer.location.longitude,
              formattedAddress: formatAddress(customer.address),
          }
        : provider.location
        ? {
              latitude: provider.location.latitude,
              longitude: provider.location.longitude,
              formattedAddress: provider.location.address,
          }
        : null);

    const booking = {
        id: definition.id,
        customerId: customer.id,
        customerName: customer.name,
        customerEmail: customer.email,
        customerPhone: customer.phone,
        providerId: provider.id,
        providerName: provider.name,
        serviceId: service.id,
        serviceName: service.name,
        serviceCategory: service.category,
        status: definition.status,
        paymentStatus: definition.paymentStatus,
        scheduledDate: definition.scheduledDate,
        scheduledTimeSlot: definition.scheduledTimeSlot,
        completedAt: definition.completedAt || null,
        cancelledAt: definition.cancelledAt || null,
        cancellationReason: definition.cancellationReason || null,
        address: customer.address,
        location,
        pricing,
        requirements: definition.requirements || service.defaultRequirements,
        requirementImages: definition.requirementImages || [],
        specialInstructions: definition.specialInstructions || service.defaultInstructions,
        rating: typeof definition.rating === 'number' ? definition.rating : null,
        review: definition.review || null,
        createdAt: definition.createdAt,
        updatedAt: definition.updatedAt,
        totalPrice: pricing.total,
    };

    return booking;
}

const baseBookings = baseBookingDefinitions.map(buildBaseBooking);

function generateKolkataBookings({
    startIndex = 1,
    statusDistribution = defaultStatusDistribution,
    providerLocationsOverride = providerLocations,
} = {}) {
    const bookings = [];
    const instructionPool = [
        'Call customer 10 minutes before arrival.',
        'Collect society gate pass from security desk.',
        'Use service elevator; main lobby restricted.',
        'Carry shoe covers for polished wooden flooring.',
        'Confirm parking slot with concierge before arrival.',
    ];
    const cancellationReasons = [
        'Customer requested reschedule due to travel plan change.',
        'Service postponed because of heavy rain alert.',
        'Customer unwell and requested to defer appointment.',
        'Society maintenance window conflicted with booking.',
    ];
    const reviewComments = [
        'Crew was punctual and extremely thorough.',
        'Technicians explained every step and maintained hygiene.',
        'Smooth experience, would recommend to neighbours.',
        'Service quality matched expectations, great work!',
        'App experience was seamless and support was responsive.',
    ];
    const requirementImages = [
        'https://picsum.photos/800/600?random=521',
        'https://picsum.photos/800/600?random=522',
        'https://picsum.photos/800/600?random=523',
        'https://picsum.photos/800/600?random=524',
    ];
    const timeSlots = ['08:30-11:30', '09:00-12:00', '10:00-14:00', '12:00-16:00', '14:00-18:00', '16:00-19:00'];

    const now = new Date();
    let bookingIndex = startIndex;

    for (const distribution of statusDistribution) {
        for (let i = 0; i < distribution.count; i += 1) {
            const customer = customers[(bookingIndex - 1) % customers.length];
            const service = services[(bookingIndex - 1) % services.length];
            const provider = providersById.get(service.providerId);

            if (!customer || !service || !provider) {
                bookingIndex += 1;
                continue;
            }

            const providerLocation = providerLocationsOverride[provider.id] || provider.location;

            const scheduledDate = new Date(now);
            const createdAt = new Date(now);
            let completedAt = null;
            let cancelledAt = null;

            switch (distribution.status) {
                case 'completed': {
                    const daysAgo = Math.floor(Math.random() * 21) + 5;
                    scheduledDate.setDate(scheduledDate.getDate() - daysAgo);
                    createdAt.setDate(scheduledDate.getDate() - 2);
                    completedAt = new Date(scheduledDate.getTime() + 3 * 60 * 60 * 1000);
                    break;
                }
                case 'in_progress': {
                    scheduledDate.setDate(scheduledDate.getDate() - 1);
                    createdAt.setDate(scheduledDate.getDate() - 1);
                    break;
                }
                case 'confirmed': {
                    const daysAhead = Math.floor(Math.random() * 5) + 2;
                    scheduledDate.setDate(scheduledDate.getDate() + daysAhead);
                    createdAt.setDate(now.getDate() - 1);
                    break;
                }
                case 'pending': {
                    const daysAhead = Math.floor(Math.random() * 7) + 7;
                    scheduledDate.setDate(scheduledDate.getDate() + daysAhead);
                    createdAt.setHours(createdAt.getHours() - 4);
                    break;
                }
                case 'cancelled': {
                    const daysAgo = Math.floor(Math.random() * 10) + 2;
                    scheduledDate.setDate(scheduledDate.getDate() - daysAgo);
                    createdAt.setDate(scheduledDate.getDate() - 2);
                    cancelledAt = new Date(scheduledDate.getTime() - 2 * 60 * 60 * 1000);
                    break;
                }
                default: {
                    scheduledDate.setDate(scheduledDate.getDate() + 3);
                    createdAt.setDate(now.getDate() - 1);
                }
            }

            const slot = pickRandom(timeSlots, '10:00-14:00');
            const addOn = Math.random() > 0.55 ? pickRandom(service.addOnOptions) : null;
            const addOnAmount = addOn ? addOn.amount : 0;
            const discount = distribution.status === 'pending' && Math.random() > 0.7 ? 200 : 0;
            const pricing = calculatePricing({ basePrice: service.basePrice, addOnAmount, discount });
            const jitterLat = (Math.random() - 0.5) * 0.01;
            const jitterLng = (Math.random() - 0.5) * 0.01;

            const location = {
                latitude: (customer.location && customer.location.latitude) || (providerLocation && providerLocation.latitude) || 22.5726,
                longitude: (customer.location && customer.location.longitude) || (providerLocation && providerLocation.longitude) || 88.3639,
                formattedAddress: formatAddress(customer.address) || (providerLocation && providerLocation.address) || 'Kolkata, WB',
            };
            location.latitude = roundToTwo(location.latitude + jitterLat * 0.1);
            location.longitude = roundToTwo(location.longitude + jitterLng * 0.1);

            const rating = distribution.needsRating ? Math.floor(Math.random() * 2) + 4 : null;
            const review = rating && completedAt
                ? {
                      rating,
                      comment: pickRandom(reviewComments, 'Service delivered as promised.'),
                      createdAt: new Date(completedAt.getTime() + 2 * 60 * 60 * 1000).toISOString(),
                  }
                : null;

            const extraInstruction = pickRandom(instructionPool);
            const specialInstructions = [service.defaultInstructions, extraInstruction]
                .filter(Boolean)
                .join(' ')
                .trim();

            const booking = {
                id: `booking_kol_${String(bookingIndex).padStart(3, '0')}`,
                customerId: customer.id,
                customerName: customer.name,
                customerEmail: customer.email,
                customerPhone: customer.phone,
                providerId: provider.id,
                providerName: provider.name,
                serviceId: service.id,
                serviceName: service.name,
                serviceCategory: service.category,
                status: distribution.status,
                paymentStatus: distribution.paymentStatus,
                scheduledDate: scheduledDate.toISOString(),
                scheduledTimeSlot: slot,
                completedAt: completedAt ? completedAt.toISOString() : null,
                cancelledAt: cancelledAt ? cancelledAt.toISOString() : null,
                cancellationReason: cancelledAt ? pickRandom(cancellationReasons) : null,
                address: customer.address,
                location,
                pricing,
                requirements: `${service.defaultRequirements} (${customer.address.city})`,
                requirementImages: Math.random() > 0.6 ? [pickRandom(requirementImages)] : [],
                specialInstructions,
                rating,
                review,
                createdAt: createdAt.toISOString(),
                updatedAt: (completedAt || cancelledAt || createdAt).toISOString(),
                totalPrice: pricing.total,
            };

            bookings.push(booking);
            bookingIndex += 1;
        }
    }

    return bookings;
}

module.exports = {
    TAX_RATE,
    providerLocations,
    customers,
    providers,
    services,
    providerServiceMap,
    defaultStatusDistribution,
    baseBookings,
    generateKolkataBookings,
};
