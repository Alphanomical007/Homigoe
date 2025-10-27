const fs = require('fs');
const path = require('path');

// Generate 10 disputes from the bookings
const createDispute = (id, bookingId, bookingData) => {
    const statusOptions = ['Pending', 'In Review', 'Resolved', 'Refund Issued'];
    const statuses = statusOptions[Math.floor(Math.random() * statusOptions.length)];

    const reasons = [
        'Service quality issues',
        'Provider did not show up',
        'Incomplete service',
        'Billing discrepancy',
        'Customer dissatisfaction',
        'Damage during service',
        'Time delay'
    ];

    return {
        id,
        bookingId,
        customerId: bookingData.customerId,
        customerName: bookingData.customerName,
        providerId: bookingData.providerId,
        providerName: bookingData.providerName,
        serviceId: bookingData.serviceId,
        serviceName: bookingData.serviceName,
        amount: bookingData.pricing.total,
        reason: reasons[Math.floor(Math.random() * reasons.length)],
        description: `Dispute for booking ${bookingId}`,
        status: statuses,
        resolution: statuses === 'Resolved' || statuses === 'Refund Issued' ?
            `${bookingData.pricing.total} refunded to customer` :
            null,
        refundAmount: (statuses === 'Resolved' || statuses === 'Refund Issued') ?
            bookingData.pricing.total :
            0,
        createdAt: new Date(bookingData.createdAt).toISOString(),
        updatedAt: new Date().toISOString(),
        comments: []
    };
};

// Read bookings
const bookingsPath = path.join(__dirname, 'seed-data', 'bookings-consolidated.json');
const bookingsData = JSON.parse(fs.readFileSync(bookingsPath, 'utf8'));

// Create disputes from random bookings
const disputes = [];
const selectedBookingIds = [];

// Select 10 random bookings for disputes
for (let i = 0; i < 10; i++) {
    const randomIndex = Math.floor(Math.random() * bookingsData.length);
    const booking = bookingsData[randomIndex];

    if (!selectedBookingIds.includes(booking.id)) {
        selectedBookingIds.push(booking.id);
        const disputeId = `DIS${String(i + 1).padStart(3, '0')}`;
        disputes.push(createDispute(disputeId, booking.id, booking));
    }
}

// Write to file
const outputPath = path.join(__dirname, 'seed-data', 'disputes-consolidated.json');
fs.writeFileSync(outputPath, JSON.stringify(disputes, null, 2));

console.log(`Generated ${disputes.length} disputes`);
console.log(`Written to: ${outputPath}`);

// Summary
console.log('\nDispute Summary:');
disputes.forEach(d => {
    console.log(`${d.id}: Booking ${d.bookingId} (${d.customerName} vs ${d.providerName}) - Status: ${d.status}`);
});