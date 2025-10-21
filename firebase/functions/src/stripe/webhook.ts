import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import Stripe from 'stripe';

const stripeSecret = functions.config().stripe?.secret || '';
const webhookSecret = functions.config().stripe?.webhook || '';
const stripe = new Stripe(stripeSecret, {
  apiVersion: '2024-06-20' as Stripe.LatestApiVersion,
});

/**
 * Handles Stripe webhook events
 * Processes payment confirmations, failures, etc.
 */
export const stripeWebhook = functions
  .region('asia-south1')
  .https.onRequest(async (req: any, res: any) => {
    const sig = req.headers['stripe-signature'] as string;

    let event: Stripe.Event;

    try {
      // Verify webhook signature
      event = stripe.webhooks.constructEvent(req.rawBody, sig, webhookSecret);
    } catch (err: any) {
      functions.logger.error('Webhook signature verification failed:', err.message);
      res.status(400).send(`Webhook Error: ${err.message}`);
      return;
    }

    // Handle the event
    try {
      switch (event.type) {
        case 'payment_intent.succeeded':
          await handlePaymentSuccess(event.data.object as Stripe.PaymentIntent);
          break;

        case 'payment_intent.payment_failed':
          await handlePaymentFailure(event.data.object as Stripe.PaymentIntent);
          break;

        case 'payment_intent.canceled':
          await handlePaymentCanceled(event.data.object as Stripe.PaymentIntent);
          break;

        default:
          functions.logger.log(`Unhandled event type: ${event.type}`);
      }

      res.json({ received: true });
    } catch (error) {
      functions.logger.error('Error processing webhook:', error);
      res.status(500).send('Webhook processing failed');
    }
  });

async function handlePaymentSuccess(paymentIntent: Stripe.PaymentIntent) {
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
      completedAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }

  // Update booking status
  const bookingRef = db.collection('bookings').doc(bookingId);
  batch.update(bookingRef, {
    paymentStatus: 'paid',
    status: 'confirmed',
    paidAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  await batch.commit();
  functions.logger.log(`Payment succeeded for booking: ${bookingId}`);
}

async function handlePaymentFailure(paymentIntent: Stripe.PaymentIntent) {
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
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }

  // Update booking status
  const bookingRef = db.collection('bookings').doc(bookingId);
  batch.update(bookingRef, {
    paymentStatus: 'failed',
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  await batch.commit();
  functions.logger.log(`Payment failed for booking: ${bookingId}`);
}

async function handlePaymentCanceled(paymentIntent: Stripe.PaymentIntent) {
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
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }

  functions.logger.log(`Payment canceled for booking: ${bookingId}`);
}
