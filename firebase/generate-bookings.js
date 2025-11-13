const fs = require('fs');
const path = require('path');

const {
    baseBookings,
    generateKolkataBookings,
    defaultStatusDistribution,
} = require('./booking-seed-config');

const generatedBookings = generateKolkataBookings({
    startIndex: baseBookings.length + 1,
    statusDistribution: defaultStatusDistribution,
});

const consolidatedBookings = [...baseBookings, ...generatedBookings];

const consolidatedPath = path.join(__dirname, 'seed-data', 'bookings-consolidated.json');
fs.writeFileSync(consolidatedPath, JSON.stringify(consolidatedBookings, null, 2));

const basePath = path.join(__dirname, 'seed-data', 'bookings-proper.json');
fs.writeFileSync(basePath, JSON.stringify(baseBookings, null, 2));

console.log(`Generated ${generatedBookings.length} synthetic Kolkata bookings (total ${consolidatedBookings.length})`);
console.log(`Consolidated bookings written to: ${consolidatedPath}`);
console.log(`Base bookings written to: ${basePath}`);

console.log('\nSample bookings:');
consolidatedBookings.slice(0, 5).forEach((booking) => {
    console.log(`${booking.id}: ${booking.customerName} → ${booking.serviceName} (${booking.status})`);
});