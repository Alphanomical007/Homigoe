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
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.onJobCompleted = exports.onJobAssigned = exports.stripeWebhook = exports.createPaymentIntentForJob = void 0;
const admin = __importStar(require("firebase-admin"));
const functions = __importStar(require("firebase-functions"));
const stripe_1 = __importDefault(require("stripe"));
admin.initializeApp();
const stripeConfig = functions.config().stripe;
const stripeSecret = (stripeConfig && stripeConfig.secret);
const webhookSecret = (stripeConfig && stripeConfig.webhook);
if (!stripeSecret) {
    functions.logger.warn('Stripe secret key missing from functions config. Run `firebase functions:config:set stripe.secret="sk_test_..."` before deploying.');
}
const stripe = stripeSecret
    ? new stripe_1.default(stripeSecret, { apiVersion: '2024-06-20' })
    : null;
exports.createPaymentIntentForJob = functions
    .region('asia-south1')
    .https.onCall(async (data) => {
    if (!stripe) {
        throw new functions.https.HttpsError('failed-precondition', 'Stripe has not been configured on the server.');
    }
    const payload = (data && typeof data === 'object' && data !== null) ? data : {};
    const jobId = payload['jobId'];
    const amount = payload['amount'];
    const currencyValue = payload['currency'];
    const currency = (currencyValue && typeof currencyValue === 'string') ? currencyValue.toLowerCase() : undefined;
    if (!jobId || !amount || !currency) {
        throw new functions.https.HttpsError('invalid-argument', 'Job ID, amount and currency are required.');
    }
    const jobRef = admin.firestore().collection('jobs').doc(jobId);
    const jobSnap = await jobRef.get();
    if (!jobSnap.exists) {
        throw new functions.https.HttpsError('not-found', 'Booking/job not found.');
    }
    const metadata = {
        jobId,
        customerId: (jobSnap.get('customerId') && typeof jobSnap.get('customerId') === 'string') ? jobSnap.get('customerId') : '',
        serviceName: (jobSnap.get('serviceName') && typeof jobSnap.get('serviceName') === 'string') ? jobSnap.get('serviceName') : '',
    };
    const paymentIntent = await stripe.paymentIntents.create({
        amount,
        currency,
        automatic_payment_methods: { enabled: true },
        metadata,
    });
    await jobRef.update({
        payment: {
            intentId: paymentIntent.id,
            status: 'pending',
            clientSecret: paymentIntent.client_secret,
        },
        status: 'pending',
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return {
        clientSecret: paymentIntent.client_secret,
        paymentIntentId: paymentIntent.id,
    };
});
exports.stripeWebhook = functions
    .region('asia-south1')
    .https.onRequest(async (req, res) => {
    if (!stripe || !webhookSecret) {
        res.status(500).send('Stripe is not configured.');
        return;
    }
    const signature = req.headers['stripe-signature'];
    if (!signature) {
        res.status(400).send('Missing stripe-signature header');
        return;
    }
    let event;
    try {
        const rawBody = req.rawBody;
        event = stripe.webhooks.constructEvent(rawBody, signature, webhookSecret);
    }
    catch (error) {
        functions.logger.error('Webhook signature verification failed', error);
        res.status(400).send('Invalid signature');
        return;
    }
    switch (event.type) {
        case 'payment_intent.succeeded':
            await handleIntentUpdate(event.data.object, 'confirmed', 'succeeded');
            break;
        case 'payment_intent.payment_failed':
            await handleIntentUpdate(event.data.object, 'payment_failed', 'failed');
            break;
        default:
            functions.logger.info(`Unhandled event type ${event.type}`);
    }
    res.json({ received: true });
});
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
async function handleIntentUpdate(intent, status, paymentStatus) {
    const jobId = (intent.metadata && intent.metadata.jobId && typeof intent.metadata.jobId === 'string') ? intent.metadata.jobId : undefined;
    if (!jobId) {
        functions.logger.warn('Payment intent missing jobId metadata', intent.id);
        return;
    }
    const jobRef = admin.firestore().collection('jobs').doc(jobId);
    await jobRef.update({
        status,
        payment: {
            intentId: intent.id,
            status: paymentStatus,
            clientSecret: intent.client_secret,
            latestCharge: intent.latest_charge,
        },
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
}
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
            read: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
    }
    else {
        await notificationRef.update({
            read: false,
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
//# sourceMappingURL=index.js.map