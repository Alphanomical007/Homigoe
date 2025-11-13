"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.sendBookingNotification = void 0;
const functions = __importStar(require("firebase-functions"));
const admin = __importStar(require("firebase-admin"));
const firestore_1 = require("firebase-admin/firestore");
/**
 * Sends notifications when booking status changes
 * Triggered by Firestore write on bookings collection
 */
exports.sendBookingNotification = functions
    .region('asia-south1')
    .firestore.document('bookings/{bookingId}')
    .onWrite(async (change, context) => {
    const bookingId = context.params.bookingId;
    // Check if this is a new booking or an update
    const isNew = !change.before.exists;
    const bookingData = change.after.data();
    if (!bookingData) {
        return; // Booking was deleted
    }
    const { customerId, providerId, status, serviceId } = bookingData;
    try {
        // Get service details
        const serviceDoc = await admin.firestore().collection('services').doc(serviceId).get();
        const serviceName = serviceDoc.data()?.name || 'Service';
        if (isNew) {
            // New booking created - notify provider
            await createNotification({
                userId: providerId,
                title: 'New Booking Request',
                body: `You have a new booking request for ${serviceName}`,
                type: 'booking',
                data: {
                    bookingId,
                    action: 'new_booking',
                },
            });
            // Confirm to customer
            await createNotification({
                userId: customerId,
                title: 'Booking Submitted',
                body: `Your booking for ${serviceName} has been submitted`,
                type: 'booking',
                data: {
                    bookingId,
                    action: 'booking_created',
                },
            });
        }
        else {
            // Booking updated - check status change
            const oldStatus = change.before.data()?.status;
            if (status !== oldStatus) {
                await handleStatusChange(bookingId, status, oldStatus, customerId, providerId, serviceName);
            }
        }
    }
    catch (error) {
        functions.logger.error('Error sending booking notification:', error);
    }
});
async function handleStatusChange(bookingId, newStatus, oldStatus, customerId, providerId, serviceName) {
    switch (newStatus) {
        case 'confirmed':
            await createNotification({
                userId: customerId,
                title: 'Booking Confirmed',
                body: `Your booking for ${serviceName} has been confirmed`,
                type: 'booking',
                data: { bookingId, action: 'booking_confirmed' },
            });
            break;
        case 'in_progress':
            await createNotification({
                userId: customerId,
                title: 'Service Started',
                body: `Your ${serviceName} service has started`,
                type: 'booking',
                data: { bookingId, action: 'booking_started' },
            });
            break;
        case 'completed':
            await createNotification({
                userId: customerId,
                title: 'Service Completed',
                body: `Your ${serviceName} service has been completed`,
                type: 'booking',
                data: { bookingId, action: 'booking_completed' },
            });
            await createNotification({
                userId: providerId,
                title: 'Service Completed',
                body: `You have completed a ${serviceName} service`,
                type: 'booking',
                data: { bookingId, action: 'booking_completed' },
            });
            break;
        case 'canceled':
            const notifyUserId = oldStatus === 'pending' ? providerId : customerId;
            await createNotification({
                userId: notifyUserId,
                title: 'Booking Canceled',
                body: `The ${serviceName} booking has been canceled`,
                type: 'booking',
                data: { bookingId, action: 'booking_canceled' },
            });
            break;
    }
}
async function createNotification(data) {
    await admin.firestore().collection('notifications').add({
        ...data,
        isRead: false,
        createdAt: firestore_1.FieldValue.serverTimestamp(),
    });
}
//# sourceMappingURL=bookingNotifications.js.map