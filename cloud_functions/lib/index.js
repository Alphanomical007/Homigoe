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
exports.onChatMessageCreated = exports.onBookingUpdated = exports.onAdminNotificationCreate = exports.onBookingCreated = exports.onJobCompleted = exports.onJobAssigned = void 0;
const admin = __importStar(require("firebase-admin"));
const functions = __importStar(require("firebase-functions"));
admin.initializeApp();
exports.onJobAssigned = functions
    .region('asia-south1')
    .firestore.document('jobs/{jobId}')
    .onWrite(async (change, context) => {
    if (!change.after.exists) {
        // Document deleted; nothing to do.
        return;
    }
    const beforeData = change.before.exists ? change.before.data() : undefined;
    const afterData = change.after.data();
    if (!afterData) {
        return;
    }
    const previousProviderId = (beforeData && typeof beforeData.providerId === 'string' && beforeData.providerId.trim().length > 0)
        ? beforeData.providerId
        : null;
    const currentProviderId = typeof afterData.providerId === 'string' && afterData.providerId.trim().length > 0
        ? afterData.providerId
        : null;
    if (!currentProviderId || currentProviderId === previousProviderId) {
        return;
    }
    const jobId = context.params.jobId;
    try {
        await notifyProviderOfAssignment(jobId, afterData, currentProviderId);
    }
    catch (error) {
        functions.logger.error('Failed to notify provider of assignment', {
            jobId,
            providerId: currentProviderId,
            error,
        });
    }
});
exports.onJobCompleted = functions
    .region('asia-south1')
    .firestore.document('jobs/{jobId}')
    .onUpdate(async (change, context) => {
    const beforeData = change.before.data();
    const afterData = change.after.data();
    if (!afterData) {
        return;
    }
    const previousStatus = (beforeData && typeof beforeData.status === 'string') ? beforeData.status : null;
    const currentStatus = typeof afterData.status === 'string' ? afterData.status : null;
    if (currentStatus !== 'completed' || previousStatus === 'completed') {
        return;
    }
    const jobId = context.params.jobId;
    try {
        await createCustomerCompletionNotification(jobId, afterData);
    }
    catch (error) {
        functions.logger.error('Failed to create completion notification for customer', {
            jobId,
            error,
        });
    }
});
async function notifyProviderOfAssignment(jobId, jobData, providerId) {
    const providerRef = admin.firestore().collection('providers').doc(providerId);
    const providerSnap = await providerRef.get();
    if (!providerSnap.exists) {
        functions.logger.warn('Provider document missing for assignment', { jobId, providerId });
        return;
    }
    const providerDataResult = providerSnap.data();
    const providerData = (providerDataResult && typeof providerDataResult === 'object') ? providerDataResult : {};
    const tokens = sanitizeTokens(providerData.fcmTokens);
    if (tokens.length === 0) {
        functions.logger.info('No FCM tokens registered for provider', { jobId, providerId });
        return;
    }
    const serviceName = typeof jobData.serviceName === 'string' && jobData.serviceName.trim().length > 0
        ? jobData.serviceName
        : undefined;
    const scheduledAt = formatTimestamp(jobData.scheduledAt);
    const dataPayload = {
        type: 'job_assigned',
        jobId,
        providerId,
    };
    if (serviceName) {
        dataPayload.serviceName = serviceName;
    }
    if (scheduledAt) {
        dataPayload.scheduledAt = scheduledAt;
    }
    await sendMulticast(tokens, {
        notification: {
            title: 'You have a new job assignment',
            body: serviceName
                ? `You have been assigned to ${serviceName}.`
                : 'You have been assigned a new job in Homigo.',
        },
        data: dataPayload,
    }, providerRef);
}
async function createCustomerCompletionNotification(jobId, jobData) {
    const customerId = typeof jobData.customerId === 'string' && jobData.customerId.trim().length > 0
        ? jobData.customerId
        : undefined;
    if (!customerId) {
        functions.logger.warn('Job completed without a valid customerId', { jobId });
        return;
    }
    const notificationsRef = admin.firestore().collection('notifications');
    const notificationDocId = `${jobId}_rating_prompt`;
    const notificationRef = notificationsRef.doc(notificationDocId);
    const existingNotification = await notificationRef.get();
    if (!existingNotification.exists) {
        await notificationRef.set({
            userId: customerId,
            type: 'job_completed',
            title: 'Please rate your service',
            message: 'Your service has been completed. Tell us how it went!',
            jobId,
            action: 'rate_service',
            isRead: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
    }
    else {
        await notificationRef.update({
            isRead: false,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
    }
    const userRef = admin.firestore().collection('users').doc(customerId);
    const userSnap = await userRef.get();
    if (!userSnap.exists) {
        functions.logger.info('Customer document missing when sending completion notification', {
            jobId,
            customerId,
        });
        return;
    }
    const userDataResult = userSnap.data();
    const userData = (userDataResult && typeof userDataResult === 'object') ? userDataResult : {};
    const tokens = sanitizeTokens(userData.fcmTokens);
    if (tokens.length === 0) {
        functions.logger.info('No FCM tokens registered for customer', { jobId, customerId });
        return;
    }
    const serviceName = typeof jobData.serviceName === 'string' && jobData.serviceName.trim().length > 0
        ? jobData.serviceName
        : undefined;
    const completedAt = formatTimestamp((jobData.completedAt && typeof jobData.completedAt === 'object') ? jobData.completedAt : jobData.updatedAt);
    const dataPayload = {
        type: 'job_completed',
        jobId,
        action: 'rate_service',
    };
    if (serviceName) {
        dataPayload.serviceName = serviceName;
    }
    if (completedAt) {
        dataPayload.completedAt = completedAt;
    }
    await sendMulticast(tokens, {
        notification: {
            title: 'Rate your recent service',
            body: serviceName
                ? `How was your ${serviceName}? Share your feedback.`
                : 'Your service is complete. Please rate your experience.',
        },
        data: dataPayload,
    }, userRef);
}
async function sendMulticast(tokens, message, cleanupRef) {
    if (tokens.length === 0) {
        return;
    }
    try {
        const response = await admin.messaging().sendEachForMulticast({
            ...message,
            tokens,
        });
        const invalidTokens = [];
        response.responses.forEach((resp, index) => {
            if (!resp.success && resp.error) {
                const code = resp.error.code;
                const token = tokens[index];
                functions.logger.warn('Failed to deliver FCM message', {
                    code,
                    token,
                    message: resp.error.message,
                });
                if (code === 'messaging/registration-token-not-registered' || code === 'messaging/invalid-registration-token') {
                    invalidTokens.push(token);
                }
            }
        });
        if (cleanupRef && invalidTokens.length > 0) {
            await cleanupRef.update({
                fcmTokens: admin.firestore.FieldValue.arrayRemove(...invalidTokens),
            });
        }
    }
    catch (error) {
        functions.logger.error('Unexpected error while sending FCM multicast', { error });
    }
}
function sanitizeTokens(value) {
    if (!Array.isArray(value)) {
        return [];
    }
    return value
        .filter((token) => typeof token === 'string')
        .map((token) => token.trim())
        .filter((token) => token.length > 0);
}
function formatTimestamp(value) {
    if (value instanceof admin.firestore.Timestamp) {
        const timestampValue = value;
        return timestampValue.toDate().toISOString();
    }
    if (value instanceof Date) {
        return value.toISOString();
    }
    if (typeof value === 'string' && value.trim().length > 0) {
        return value;
    }
    return undefined;
}
exports.onBookingCreated = functions
    .region('asia-south1')
    .firestore.document('bookings/{bookingId}')
    .onCreate(async (snapshot, context) => {
    const booking = snapshot.data();
    functions.logger.info('Booking created (stub handler)', {
        bookingId: context.params.bookingId,
        status: booking?.status,
        customerId: booking?.customerId,
        providerId: booking?.providerId,
    });
});
var adminNotifications_1 = require("./notifications/adminNotifications");
Object.defineProperty(exports, "onAdminNotificationCreate", { enumerable: true, get: function () { return adminNotifications_1.onAdminNotificationCreate; } });
exports.onBookingUpdated = functions
    .region('asia-south1')
    .firestore.document('bookings/{bookingId}')
    .onUpdate(async (change, context) => {
    const before = change.before.data() ?? {};
    const after = change.after.data() ?? {};
    const previousStatus = typeof before['status'] === 'string' ? before['status'] : null;
    const currentStatus = typeof after['status'] === 'string' ? after['status'] : null;
    if (currentStatus !== 'COMPLETED' || previousStatus === 'COMPLETED') {
        return;
    }
    const earningsRef = admin.firestore().collection('earnings').doc(context.params.bookingId);
    await earningsRef.set({
        bookingId: context.params.bookingId,
        providerId: after['providerId'] ?? null,
        customerId: after['customerId'] ?? null,
        price: after['price'] ?? 0,
        completedAt: admin.firestore.FieldValue.serverTimestamp(),
        source: 'stub-onBookingUpdated',
    }, { merge: true });
    functions.logger.info('Earnings stub document ensured after booking completion', {
        bookingId: context.params.bookingId,
    });
});
exports.onChatMessageCreated = functions
    .region('asia-south1')
    .firestore.document('bookings/{bookingId}/messages/{messageId}')
    .onCreate(async (snapshot, context) => {
    const messageData = snapshot.data();
    if (!messageData) {
        return;
    }
    const bookingId = context.params.bookingId;
    const senderRole = messageData.senderRole;
    const senderName = messageData.senderName;
    const messageText = messageData.message;
    const imageUrl = messageData.imageUrl;
    // Ignore system messages
    if (senderRole === 'system') {
        return;
    }
    try {
        let recipientId = messageData.receiverId;
        let recipientCollection = '';
        // Determine recipient based on sender role
        if (senderRole === 'provider') {
            recipientCollection = 'users'; // Recipient is customer
            if (!recipientId) {
                // Fallback: fetch booking to get customerId
                const bookingSnap = await admin.firestore().collection('bookings').doc(bookingId).get();
                recipientId = bookingSnap.data()?.customerId;
            }
        }
        else if (senderRole === 'customer') {
            recipientCollection = 'providers'; // Recipient is provider
            if (!recipientId) {
                // Fallback: fetch booking to get providerId
                const bookingSnap = await admin.firestore().collection('bookings').doc(bookingId).get();
                recipientId = bookingSnap.data()?.providerId;
            }
        }
        else {
            // Unknown role or admin
            return;
        }
        if (!recipientId) {
            functions.logger.warn('Recipient ID not found for chat message', { bookingId, messageId: context.params.messageId });
            return;
        }
        const recipientRef = admin.firestore().collection(recipientCollection).doc(recipientId);
        const recipientSnap = await recipientRef.get();
        if (!recipientSnap.exists) {
            functions.logger.warn('Recipient document not found', { recipientId, recipientCollection });
            return;
        }
        const recipientData = recipientSnap.data() || {};
        const tokens = sanitizeTokens(recipientData.fcmTokens);
        if (tokens.length === 0) {
            return; // No tokens to send to
        }
        const body = imageUrl ? 'Sent a photo' : messageText;
        await sendMulticast(tokens, {
            notification: {
                title: senderName || 'New Message',
                body: body,
            },
            data: {
                type: 'chat_message',
                jobId: bookingId,
                bookingId: bookingId, // Redundant but safe
                click_action: 'FLUTTER_NOTIFICATION_CLICK',
            },
        }, recipientRef);
    }
    catch (error) {
        functions.logger.error('Failed to send chat notification', { error, bookingId });
    }
});
//# sourceMappingURL=index.js.map