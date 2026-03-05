
export const SERVICE_CATALOG = [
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
    },
    {
        id: 'beauty',
        name: 'Beauty & Salon at Home',
        icon: 'content_cut',
        img: 'https://images.unsplash.com/photo-1522337660859-02fbefca4702?w=800&q=80',
        subGroups: [
            {
                name: 'Hair & Styling',
                services: [
                    { name: 'Women Haircut & Styling', price: 699, dur: 75, desc: 'Professional haircut and basic styling at home.', img: 'https://images.unsplash.com/photo-1562322140-8baeececf3df?w=800&q=80' },
                    { name: 'Hair Spa', price: 899, dur: 60, desc: 'Nourishing hair spa treatment for dry and damaged hair.', img: 'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?w=800&q=80' }
                ]
            },
            {
                name: 'Skin & Grooming',
                services: [
                    { name: 'Cleanup + Facial', price: 1099, dur: 75, desc: 'Deep cleansing, exfoliation and facial glow treatment.', img: 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=800&q=80' },
                    { name: 'Manicure & Pedicure', price: 799, dur: 60, desc: 'Nail shaping, cuticle care and relaxing hand-foot treatment.', img: 'https://images.unsplash.com/photo-1604902396830-aca29e19b067?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'laundry',
        name: 'Laundry & Dry Cleaning',
        icon: 'local_laundry_service',
        img: 'https://images.unsplash.com/photo-1626806787461-102c1bfaaea1?w=800&q=80',
        subGroups: [
            {
                name: 'Wash & Fold',
                services: [
                    { name: 'Regular Laundry (Per Kg)', price: 89, dur: 24, desc: 'Machine wash, dry and fold with pickup and drop service.', img: 'https://images.unsplash.com/photo-1610557892470-55d9e80c0bce?w=800&q=80' },
                    { name: 'Express Laundry (Per Kg)', price: 139, dur: 12, desc: 'Same-day quick laundry processing with priority handling.', img: 'https://images.unsplash.com/photo-1596473515390-6f9f6e5d3f58?w=800&q=80' }
                ]
            },
            {
                name: 'Dry Clean',
                services: [
                    { name: 'Suit / Blazer Dry Clean', price: 249, dur: 48, desc: 'Premium dry-clean process for formal wear and delicate fabrics.', img: 'https://images.unsplash.com/photo-1489274495757-95c7c837b101?w=800&q=80' },
                    { name: 'Curtain Dry Clean (Per Panel)', price: 149, dur: 48, desc: 'Deep dry-cleaning for curtains with stain-safe processing.', img: 'https://images.unsplash.com/photo-1523419409543-87dcb359f3f0?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'moving',
        name: 'Moving & Packing',
        icon: 'local_shipping',
        img: 'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=800&q=80',
        subGroups: [
            {
                name: 'Packers & Movers',
                services: [
                    { name: '1 BHK Home Shifting', price: 4999, dur: 360, desc: 'Packing, loading, transportation and unloading for 1 BHK homes.', img: 'https://images.unsplash.com/photo-1595079676339-1534801ad6cf?w=800&q=80' },
                    { name: '2 BHK Home Shifting', price: 7999, dur: 480, desc: 'End-to-end moving service for medium households.', img: 'https://images.unsplash.com/photo-1621905251918-48416bd8575a?w=800&q=80' }
                ]
            },
            {
                name: 'Helper Services',
                services: [
                    { name: 'Loading / Unloading Helper', price: 899, dur: 180, desc: 'Professional helpers for heavy lifting and arranging.', img: 'https://images.unsplash.com/photo-1494412519320-aa613dfb7738?w=800&q=80' },
                    { name: 'Furniture Disassembly & Assembly', price: 1499, dur: 240, desc: 'Safe disassembly and reassembly during relocation.', img: 'https://images.unsplash.com/photo-1582582494700-6f7f22b1b7e4?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'auto-care',
        name: 'Auto Care',
        icon: 'directions_car',
        img: 'https://images.unsplash.com/photo-1486006920555-c77dcf18193c?w=800&q=80',
        subGroups: [
            {
                name: 'Car Wash & Detailing',
                services: [
                    { name: 'Exterior Car Wash', price: 499, dur: 45, desc: 'Foam wash and exterior cleaning with tyre polish.', img: 'https://images.unsplash.com/photo-1520340356584-8f5d4d2f6f95?w=800&q=80' },
                    { name: 'Interior Deep Cleaning', price: 1499, dur: 120, desc: 'Vacuuming, dashboard polish, seat and mat deep cleaning.', img: 'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?w=800&q=80' }
                ]
            },
            {
                name: 'Bike Care',
                services: [
                    { name: 'Bike Wash & Polish', price: 299, dur: 35, desc: 'Pressure wash and polish service for bikes and scooters.', img: 'https://images.unsplash.com/photo-1558980664-10ea3f8bb8cf?w=800&q=80' },
                    { name: 'Doorstep Bike Service', price: 899, dur: 90, desc: 'General checkup and maintenance at your location.', img: 'https://images.unsplash.com/photo-1518655048521-f130df041f66?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'food-delivery',
        name: 'Food Delivery',
        icon: 'delivery_dining',
        img: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800&q=80',
        subGroups: [
            {
                name: 'Meals & Combos',
                services: [
                    { name: 'Lunch Combo Delivery', price: 249, dur: 45, desc: 'Quick lunch combo from partner restaurants.', img: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800&q=80' },
                    { name: 'Family Dinner Box', price: 699, dur: 60, desc: 'Family-size dinner package with multiple dishes.', img: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800&q=80' }
                ]
            },
            {
                name: 'Quick Bites',
                services: [
                    { name: 'Snacks & Beverages', price: 199, dur: 30, desc: 'Fast delivery for snacks, desserts and drinks.', img: 'https://images.unsplash.com/photo-1561758033-d89a9ad46330?w=800&q=80' },
                    { name: 'Late Night Supper', price: 299, dur: 40, desc: 'Late-night meal delivery from nearby outlets.', img: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'grocery',
        name: 'Grocery & Convenience',
        icon: 'local_grocery_store',
        img: 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800&q=80',
        subGroups: [
            {
                name: 'Daily Essentials',
                services: [
                    { name: 'Daily Grocery Basket', price: 799, dur: 60, desc: 'Pre-packed essentials including staples and dairy.', img: 'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=800&q=80' },
                    { name: 'Convenience Express', price: 399, dur: 30, desc: 'Rapid delivery of convenience and household items.', img: 'https://images.unsplash.com/photo-1607083206968-13611e3d76db?w=800&q=80' }
                ]
            },
            {
                name: 'Fresh Produce',
                services: [
                    { name: 'Fruits & Vegetables Pack', price: 499, dur: 45, desc: 'Fresh produce sourced from local stores and partners.', img: 'https://images.unsplash.com/photo-1610348725531-843dff563e2c?w=800&q=80' },
                    { name: 'Organic Essentials', price: 999, dur: 60, desc: 'Organic groceries and healthy pantry options.', img: 'https://images.unsplash.com/photo-1547592180-85f173990554?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'medicine',
        name: 'Medicine & Pharmacy',
        icon: 'local_pharmacy',
        img: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800&q=80',
        subGroups: [
            {
                name: 'OTC Medicine',
                services: [
                    { name: 'Common Medicines Delivery', price: 199, dur: 35, desc: 'Delivery of over-the-counter medicines and basics.', img: 'https://images.unsplash.com/photo-1588776814546-1ffcf47267a5?w=800&q=80' },
                    { name: 'Health Essentials Kit', price: 349, dur: 40, desc: 'Handpicked healthcare essentials for home.', img: 'https://images.unsplash.com/photo-1631549916768-4119b2e5f926?w=800&q=80' }
                ]
            },
            {
                name: 'Prescription Pickup',
                services: [
                    { name: 'Prescription Medicine Pickup', price: 149, dur: 45, desc: 'Pickup and drop service for your prescription medicines.', img: 'https://images.unsplash.com/photo-1471864190281-a93a3070b6de?w=800&q=80' },
                    { name: 'Elderly Care Medicine Delivery', price: 249, dur: 50, desc: 'Priority medicine delivery for senior citizens.', img: 'https://images.unsplash.com/photo-1584515933487-779824d29309?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'travel',
        name: 'Hotel & Travel',
        icon: 'hotel',
        img: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800&q=80',
        subGroups: [
            {
                name: 'Hotel Booking',
                services: [
                    { name: 'Budget Hotel Stay', price: 1999, dur: 1440, desc: 'Affordable hotel booking deals across popular areas.', img: 'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=800&q=80' },
                    { name: 'Premium Hotel Package', price: 4999, dur: 1440, desc: 'Premium rooms with breakfast and flexible check-in.', img: 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800&q=80' }
                ]
            },
            {
                name: 'Tickets & Tours',
                services: [
                    { name: 'Train Ticket Assistance', price: 99, dur: 30, desc: 'Fast booking support for train ticket reservations.', img: 'https://images.unsplash.com/photo-1474487548417-781cb71495f3?w=800&q=80' },
                    { name: 'Local Sightseeing Package', price: 1499, dur: 480, desc: 'Curated day tour package for local attractions.', img: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'mobility',
        name: 'Taxi & Ride',
        icon: 'local_taxi',
        img: 'https://images.unsplash.com/photo-1449965408869-eaa3f722e40d?w=800&q=80',
        subGroups: [
            {
                name: 'Taxi Rides',
                services: [
                    { name: 'City Taxi Booking', price: 249, dur: 45, desc: 'Standard taxi booking for city commute.', img: 'https://images.unsplash.com/photo-1517677208171-0bc6725a3e60?w=800&q=80' },
                    { name: 'Airport Drop', price: 799, dur: 90, desc: 'Scheduled airport transfer service.', img: 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=800&q=80' }
                ]
            },
            {
                name: 'Two-Wheeler Ride',
                services: [
                    { name: 'Bike Taxi', price: 129, dur: 30, desc: 'Quick bike ride for faster local travel.', img: 'https://images.unsplash.com/photo-1558980664-10ea3f8bb8cf?w=800&q=80' },
                    { name: 'E-bike Rental', price: 199, dur: 60, desc: 'Short-term electric bike rental for city trips.', img: 'https://images.unsplash.com/photo-1518655048521-f130df041f66?w=800&q=80' }
                ]
            }
        ]
    },
    {
        id: 'entertainment',
        name: 'Movies & Leisure',
        icon: 'movie',
        img: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=800&q=80',
        subGroups: [
            {
                name: 'Movie Tickets',
                services: [
                    { name: 'Cinema Ticket Booking', price: 299, dur: 15, desc: 'Book movie tickets with seat selection and offers.', img: 'https://images.unsplash.com/photo-1524985069026-dd778a71c7b4?w=800&q=80' },
                    { name: 'Premium Movie Experience', price: 599, dur: 15, desc: 'Premium cinema seat booking package.', img: 'https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=800&q=80' }
                ]
            },
            {
                name: 'Activities',
                services: [
                    { name: 'KTV Group Booking', price: 1999, dur: 180, desc: 'Group booking for karaoke and lounge activities.', img: 'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=800&q=80' },
                    { name: 'Game Zone Pass', price: 699, dur: 120, desc: 'Access pass for indoor gaming and arcade zones.', img: 'https://images.unsplash.com/photo-1511512578047-dfb367046420?w=800&q=80' }
                ]
            }
        ]
    }
];

export const PROMOTIONS = [
    {
        id: 'promo_christmas_sale',
        title: 'Christmas Mega Sale',
        subtitle: 'Up to 60% OFF on Deep Cleaning',
        imageUrl: 'https://images.unsplash.com/photo-1543589077-47d81606c1bf?w=800&q=80',
        backgroundColor: '#D32F2F', // Red
        actionUrl: 'cleaning',
        actionType: 'category',
        displayOrder: 1,
        isActive: false,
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

export const CUSTOMERS = [
    { name: "Aniket Saha", email: "aniket@homigoe.com", city: "Kolkata", area: "Salt Lake, Sector V", phone: "+919876543210", bio: "Tech enthusiast and home automation lover. Testing all features." },
    // Demo-ready additional customers (keep this list short)
    { name: "Priya Menon", email: "priya@homigoe.com", city: "Kolkata", area: "Ballygunge", phone: "+919900011112", bio: "Fashion designer." }
];

export const CITY_COORDS: Record<string, { lat: number, lng: number }> = {
    "Bangalore": { lat: 12.9716, lng: 77.5946 },
    "Mumbai": { lat: 19.0760, lng: 72.8777 },
    "Delhi": { lat: 28.7041, lng: 77.1025 },
    "Kolkata": { lat: 22.5726, lng: 88.3639 },
    "Ahmedabad": { lat: 23.0225, lng: 72.5714 }
};

export const BOOKING_NOTES = [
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

export type ProviderSeed = {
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

export const PROVIDERS: ProviderSeed[] = [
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

export const INDIAN_NAMES = [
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

export const BUSINESS_SUFFIXES = [
    "Services", "Solutions", "Enterprises", "Works", "Repairs", "Home Care", "Pro", "Experts", "Agency", "Hub"
];
