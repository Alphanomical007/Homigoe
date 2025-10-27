const fs = require('fs');
const path = require('path');

// Base booking template
const createBooking = (id, customerId, customerName, customerEmail, customerPhone, providerId, providerName, serviceId, serviceName, serviceCategory, address, basePrice) => {
    const scheduledDate = new Date('2025-10-01T00:00:00Z');
    scheduledDate.setDate(scheduledDate.getDate() + Math.floor(id.slice(2) / 2)); // Spread across dates

    const timeSlots = ['08:00-11:00', '09:00-12:00', '10:00-13:00', '11:00-14:00', '14:00-17:00', '15:00-18:00'];
    const timeSlot = timeSlots[Math.floor(Math.random() * timeSlots.length)];

    const completionTime = new Date(scheduledDate);
    const endHour = parseInt(timeSlot.split('-')[1]);
    completionTime.setHours(completionTime.getHours() + endHour - 2);

    const rating = Math.floor(Math.random() * 2) + 4; // 4 or 5 stars

    const comments = [
        'Excellent service!',
        'Very professional',
        'Great work!',
        'Highly recommended',
        'Perfect service',
        'Good work',
        'Saved my day!',
        'Very satisfied',
        'Professional and quick',
        'Will book again'
    ];

    return {
        id,
        customerId,
        customerName,
        customerEmail,
        customerPhone,
        providerId,
        providerName,
        serviceId,
        serviceName,
        serviceCategory,
        status: 'completed',
        paymentStatus: 'paid',
        scheduledDate: scheduledDate.toISOString(),
        scheduledTimeSlot: timeSlot,
        completedAt: completionTime.toISOString(),
        address,
        pricing: {
            basePrice,
            subtotal: basePrice,
            tax: Math.round(basePrice * 0.08 * 100) / 100,
            discount: 0,
            total: Math.round(basePrice * 1.08 * 100) / 100,
            currency: 'USD'
        },
        requirements: `Service requirement for ${serviceName}`,
        specialInstructions: `Special instructions for ${serviceCategory}`,
        rating,
        review: {
            rating,
            comment: comments[Math.floor(Math.random() * comments.length)],
            createdAt: new Date(completionTime.getTime() + 3600000).toISOString() // 1 hour after completion
        },
        createdAt: new Date(scheduledDate.getTime() - 3600000).toISOString(), // 1 hour before scheduled
        updatedAt: completionTime.toISOString()
    };
};

// Customer data
const customers = [
    { id: 'C1', name: 'John Smith', email: 'john.smith@example.com', phone: '+1234567890', address: { street: '123 Main Street', city: 'New York', state: 'NY', zipCode: '10001', country: 'US' } },
    { id: 'C2', name: 'Sarah Johnson', email: 'sarah.johnson@example.com', phone: '+1234567891', address: { street: '456 Oak Avenue', city: 'Los Angeles', state: 'CA', zipCode: '90001', country: 'US' } },
    { id: 'C3', name: 'Mike Wilson', email: 'mike.wilson@example.com', phone: '+1234567892', address: { street: '789 Pine Road', city: 'Chicago', state: 'IL', zipCode: '60601', country: 'US' } }
];

// Provider data
const providers = [
    { id: 'P1', name: 'CleanPro Services' },
    { id: 'P2', name: 'Plumbing Plus' },
    { id: 'P3', name: 'Electrical Experts' },
    { id: 'P4', name: 'Painting Professionals' },
    { id: 'P5', name: 'HVAC Specialists' },
    { id: 'P6', name: 'General Maintenance' }
];

// Service data
const services = [
    { id: 'SVC01', name: 'Standard House Cleaning', category: 'cleaning', price: 120 },
    { id: 'SVC02', name: 'Emergency Plumbing Repair', category: 'plumbing', price: 200 },
    { id: 'SVC03', name: 'Electrical Maintenance', category: 'electrical', price: 180 },
    { id: 'SVC04', name: 'Interior Painting', category: 'painting', price: 250 },
    { id: 'SVC05', name: 'General Maintenance', category: 'maintenance', price: 150 }
];

// Provider-Service mappings
const providerServices = {
    'P1': ['SVC01'],
    'P2': ['SVC02'],
    'P3': ['SVC03'],
    'P4': ['SVC04'],
    'P5': ['SVC05'],
    'P6': ['SVC01', 'SVC02', 'SVC03']
};

// Generate 54 bookings
const bookings = [];
let bookingId = 1;

// Generate bookings: 54 total
// Strategy: cycle through customers and services to create varied bookings
for (let i = 0; i < 54; i++) {
    const customerIndex = i % 3; // Cycle through C1, C2, C3
    const customer = customers[customerIndex];

    const serviceIndex = Math.floor(i / 3) % 5; // Cycle through services
    const service = services[serviceIndex];

    // Find a provider that offers this service
    let provider = null;
    for (const [providerId, serviceIds] of Object.entries(providerServices)) {
        if (serviceIds.includes(service.id)) {
            provider = providers.find(p => p.id === providerId);
            break;
        }
    }

    if (!provider) {
        console.error(`No provider found for service ${service.id}`);
        continue;
    }

    const bookingIdStr = `BK${String(bookingId).padStart(3, '0')}`;

    const booking = createBooking(
        bookingIdStr,
        customer.id,
        customer.name,
        customer.email,
        customer.phone,
        provider.id,
        provider.name,
        service.id,
        service.name,
        service.category,
        customer.address,
        service.price
    );

    bookings.push(booking);
    bookingId++;
}

// Write to file
const outputPath = path.join(__dirname, 'seed-data', 'bookings-consolidated.json');
fs.writeFileSync(outputPath, JSON.stringify(bookings, null, 2));

console.log(`Generated ${bookings.length} bookings`);
console.log(`Written to: ${outputPath}`);

// Summary
console.log('\nBooking Summary:');
bookings.forEach(b => {
    console.log(`${b.id}: ${b.customerName} (${b.customerId}) -> ${b.providerName} (${b.providerId}) for ${b.serviceName} (${b.serviceId})`);
});