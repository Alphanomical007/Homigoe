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
exports.createPaymentIntent = void 0;
const functions = __importStar(require("firebase-functions"));
const admin = __importStar(require("firebase-admin"));
const firestore_1 = require("firebase-admin/firestore");
const stripe_1 = __importDefault(require("stripe"));
const stripeSecret = functions.config().stripe?.secret || '';
const stripe = new stripe_1.default(stripeSecret, {
    apiVersion: '2024-06-20',
});
/**
 * Creates a Stripe payment intent for a booking
 * Called from client when initiating payment
 */
exports.createPaymentIntent = functions
    .region('asia-south1')
    .https.onCall(async (data, context) => {
    // Verify authentication
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated to create payment intent');
    }
    const { bookingId, amount, currency, customerId, providerId, description } = data;
    // Validate input
    if (!bookingId || !amount || !currency) {
        throw new functions.https.HttpsError('invalid-argument', 'Missing required fields: bookingId, amount, currency');
    }
    try {
        // Verify booking exists and belongs to user
        const bookingRef = admin.firestore().collection('bookings').doc(bookingId);
        const bookingDoc = await bookingRef.get();
        if (!bookingDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'Booking not found');
        }
        const bookingData = bookingDoc.data();
        if (bookingData?.customerId !== context.auth.uid) {
            throw new functions.https.HttpsError('permission-denied', 'User does not have permission to pay for this booking');
        }
        // Create payment intent with Stripe
        const paymentIntent = await stripe.paymentIntents.create({
            amount: Math.round(amount * 100), // Convert to cents
            currency: currency.toLowerCase(),
            metadata: {
                bookingId,
                customerId,
                providerId,
                platform: 'homigo',
            },
            description: description || `Payment for booking ${bookingId}`,
        });
        // Store payment intent in Firestore
        await admin.firestore().collection('payments').add({
            bookingId,
            customerId,
            providerId,
            amount,
            currency,
            stripePaymentIntentId: paymentIntent.id,
            status: 'pending',
            createdAt: firestore_1.FieldValue.serverTimestamp(),
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        });
        // Update booking with payment intent
        await bookingRef.update({
            paymentIntentId: paymentIntent.id,
            paymentStatus: 'pending',
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        });
        return {
            clientSecret: paymentIntent.client_secret,
            paymentIntentId: paymentIntent.id,
        };
    }
    catch (error) {
        functions.logger.error('Error creating payment intent:', error);
        throw new functions.https.HttpsError('internal', 'Failed to create payment intent', error);
    }
});
//# sourceMappingURL=paymentIntent.js.map