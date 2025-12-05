import * as functions from 'firebase-functions';
const Razorpay = require('razorpay');
import * as crypto from 'crypto';

// Initialize Razorpay
// NOTE: These keys should ideally be in environment variables
// functions.config().razorpay.key_id and functions.config().razorpay.key_secret
const razorpay = new Razorpay({
    key_id: process.env.RAZORPAY_KEY_ID || 'rzp_test_placeholder',
    key_secret: process.env.RAZORPAY_KEY_SECRET || 'rzp_test_secret_placeholder',
});

/**
 * Creates a Razorpay order
 * Expected data: { amount: number (in smallest currency unit, e.g., paise), currency: string }
 */
export const createRazorpayOrder = functions.https.onCall(async (data, context) => {
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
    }

    const { amount, currency = 'INR' } = data;

    if (!amount) {
        throw new functions.https.HttpsError('invalid-argument', 'The function must be called with an "amount" argument.');
    }

    try {
        const options = {
            amount: amount, // amount in the smallest currency unit
            currency: currency,
            receipt: `order_rcptid_${Date.now()}_${Math.floor(Math.random() * 1000)}`,
        };

        const order = await razorpay.orders.create(options);
        return order;
    } catch (error: any) {
        console.error('Error creating Razorpay order:', error);
        throw new functions.https.HttpsError('internal', 'Unable to create order', error);
    }
});

/**
 * Verifies Razorpay payment signature
 * Expected data: { orderId: string, paymentId: string, signature: string }
 */
export const verifyRazorpayPayment = functions.https.onCall(async (data, context) => {
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
    }

    const { orderId, paymentId, signature } = data;

    if (!orderId || !paymentId || !signature) {
        throw new functions.https.HttpsError('invalid-argument', 'Missing required arguments: orderId, paymentId, or signature.');
    }

    const generatedSignature = crypto
        .createHmac('sha256', process.env.RAZORPAY_KEY_SECRET || 'rzp_test_secret_placeholder')
        .update(orderId + '|' + paymentId)
        .digest('hex');

    if (generatedSignature === signature) {
        return { status: 'success', verified: true };
    } else {
        throw new functions.https.HttpsError('invalid-argument', 'Payment verification failed: Signature mismatch.');
    }
});
