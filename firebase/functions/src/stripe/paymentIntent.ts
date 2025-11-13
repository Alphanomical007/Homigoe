import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { FieldValue } from 'firebase-admin/firestore';
import Stripe from 'stripe';

const stripeSecret = functions.config().stripe?.secret || '';
const stripe = new Stripe(stripeSecret, {
  apiVersion: '2024-06-20' as Stripe.LatestApiVersion,
});

interface PaymentIntentData {
  bookingId: string;
  amount: number;
  currency: string;
  customerId: string;
  providerId: string;
  description?: string;
}

/**
 * Creates a Stripe payment intent for a booking
 * Called from client when initiating payment
 */
export const createPaymentIntent = functions
  .region('asia-south1')
  .https.onCall(async (data: PaymentIntentData, context: any) => {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'User must be authenticated to create payment intent'
      );
    }

    const { bookingId, amount, currency, customerId, providerId, description } = data;

    // Validate input
    if (!bookingId || !amount || !currency) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Missing required fields: bookingId, amount, currency'
      );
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
        throw new functions.https.HttpsError(
          'permission-denied',
          'User does not have permission to pay for this booking'
        );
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
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      });

      // Update booking with payment intent
      await bookingRef.update({
        paymentIntentId: paymentIntent.id,
        paymentStatus: 'pending',
        updatedAt: FieldValue.serverTimestamp(),
      });

      return {
        clientSecret: paymentIntent.client_secret,
        paymentIntentId: paymentIntent.id,
      };
    } catch (error) {
      functions.logger.error('Error creating payment intent:', error);
      throw new functions.https.HttpsError(
        'internal',
        'Failed to create payment intent',
        error
      );
    }
  });
