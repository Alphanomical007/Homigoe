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
exports.stripeWebhook = void 0;
const functions = __importStar(require("firebase-functions"));
const admin = __importStar(require("firebase-admin"));
const firestore_1 = require("firebase-admin/firestore");
const stripe_1 = __importDefault(require("stripe"));
const stripeSecret = functions.config().stripe?.secret || '';
const webhookSecret = functions.config().stripe?.webhook || '';
const stripe = new stripe_1.default(stripeSecret, {
    apiVersion: '2024-06-20',
});
/**
 * Handles Stripe webhook events
 * Processes payment confirmations, failures, etc.
 */
exports.stripeWebhook = functions
    .region('asia-south1')
    .https.onRequest(async (req, res) => {
    const sig = req.headers['stripe-signature'];
    let event;
    try {
        // Verify webhook signature
        event = stripe.webhooks.constructEvent(req.rawBody, sig, webhookSecret);
    }
    catch (err) {
        functions.logger.error('Webhook signature verification failed:', err.message);
        res.status(400).send(`Webhook Error: ${err.message}`);
        return;
    }
    // Handle the event
    try {
        switch (event.type) {
            case 'payment_intent.succeeded':
                await handlePaymentSuccess(event.data.object);
                break;
            case 'payment_intent.payment_failed':
                await handlePaymentFailure(event.data.object);
                break;
            case 'payment_intent.canceled':
                await handlePaymentCanceled(event.data.object);
                break;
            default:
                functions.logger.log(`Unhandled event type: ${event.type}`);
        }
        res.json({ received: true });
    }
    catch (error) {
        functions.logger.error('Error processing webhook:', error);
        res.status(500).send('Webhook processing failed');
    }
});
async function handlePaymentSuccess(paymentIntent) {
    const bookingId = paymentIntent.metadata.bookingId;
    if (!bookingId) {
        functions.logger.error('No bookingId in payment intent metadata');
        return;
    }
    const db = admin.firestore();
    const batch = db.batch();
    // Update payment record
    const paymentsQuery = await db
        .collection('payments')
        .where('stripePaymentIntentId', '==', paymentIntent.id)
        .limit(1)
        .get();
    if (!paymentsQuery.empty) {
        const paymentRef = paymentsQuery.docs[0].ref;
        batch.update(paymentRef, {
            status: 'completed',
            completedAt: firestore_1.FieldValue.serverTimestamp(),
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        });
    }
    // Update booking status
    const bookingRef = db.collection('bookings').doc(bookingId);
    batch.update(bookingRef, {
        paymentStatus: 'paid',
        status: 'confirmed',
        paidAt: firestore_1.FieldValue.serverTimestamp(),
        updatedAt: firestore_1.FieldValue.serverTimestamp(),
    });
    await batch.commit();
    functions.logger.log(`Payment succeeded for booking: ${bookingId}`);
}
async function handlePaymentFailure(paymentIntent) {
    const bookingId = paymentIntent.metadata.bookingId;
    if (!bookingId) {
        functions.logger.error('No bookingId in payment intent metadata');
        return;
    }
    const db = admin.firestore();
    const batch = db.batch();
    // Update payment record
    const paymentsQuery = await db
        .collection('payments')
        .where('stripePaymentIntentId', '==', paymentIntent.id)
        .limit(1)
        .get();
    if (!paymentsQuery.empty) {
        const paymentRef = paymentsQuery.docs[0].ref;
        batch.update(paymentRef, {
            status: 'failed',
            failureReason: paymentIntent.last_payment_error?.message || 'Unknown error',
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        });
    }
    // Update booking status
    const bookingRef = db.collection('bookings').doc(bookingId);
    batch.update(bookingRef, {
        paymentStatus: 'failed',
        updatedAt: firestore_1.FieldValue.serverTimestamp(),
    });
    await batch.commit();
    functions.logger.log(`Payment failed for booking: ${bookingId}`);
}
async function handlePaymentCanceled(paymentIntent) {
    const bookingId = paymentIntent.metadata.bookingId;
    if (!bookingId) {
        functions.logger.error('No bookingId in payment intent metadata');
        return;
    }
    const db = admin.firestore();
    // Update payment record
    const paymentsQuery = await db
        .collection('payments')
        .where('stripePaymentIntentId', '==', paymentIntent.id)
        .limit(1)
        .get();
    if (!paymentsQuery.empty) {
        await paymentsQuery.docs[0].ref.update({
            status: 'canceled',
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        });
    }
    functions.logger.log(`Payment canceled for booking: ${bookingId}`);
}
//# sourceMappingURL=webhook.js.map