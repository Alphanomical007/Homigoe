import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions';
import { Request, Response } from 'express';
import Stripe from 'stripe';

type FirestoreDocumentData = admin.firestore.DocumentData;
type FirestoreDocumentReference = admin.firestore.DocumentReference<admin.firestore.DocumentData>;
type RawBodyRequest = Request & { rawBody: Buffer };

admin.initializeApp();

const stripeConfig = functions.config().stripe;
const stripeSecret = (stripeConfig && stripeConfig.secret) as string | undefined;
const webhookSecret = (stripeConfig && stripeConfig.webhook) as string | undefined;

if (!stripeSecret) {
  functions.logger.warn(
    'Stripe secret key missing from functions config. Run `firebase functions:config:set stripe.secret="sk_test_..."` before deploying.',
  );
}

const stripe = stripeSecret
  ? new Stripe(stripeSecret, { apiVersion: '2024-06-20' as Stripe.LatestApiVersion })
  : (null as unknown as Stripe);

export const createPaymentIntentForJob = functions
  .region('asia-south1')
  .https.onCall(async (data: unknown) => {
    if (!stripe) {
      throw new functions.https.HttpsError(
        'failed-precondition',
        'Stripe has not been configured on the server.',
      );
    }

    const payload = (data && typeof data === 'object' && data !== null) ? (data as Record<string, unknown>) : {};
    const jobId = payload['jobId'] as string | undefined;
    const amount = payload['amount'] as number | undefined;
    const currencyValue = payload['currency'] as string | undefined;
    const currency = (currencyValue && typeof currencyValue === 'string') ? currencyValue.toLowerCase() : undefined;

    if (!jobId || !amount || !currency) {
      throw new functions.https.HttpsError('invalid-argument', 'Job ID, amount and currency are required.');
    }

    const jobRef = admin.firestore().collection('jobs').doc(jobId);
    const jobSnap = await jobRef.get();
    if (!jobSnap.exists) {
      throw new functions.https.HttpsError('not-found', 'Booking/job not found.');
    }

    const metadata: Stripe.MetadataParam = {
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

export const stripeWebhook = functions
  .region('asia-south1')
  .https.onRequest(async (req: Request, res: Response) => {
    if (!stripe || !webhookSecret) {
      res.status(500).send('Stripe is not configured.');
      return;
    }

    const signature = req.headers['stripe-signature'];
    if (!signature) {
      res.status(400).send('Missing stripe-signature header');
      return;
    }

    let event: Stripe.Event;
    try {
      const rawBody = (req as RawBodyRequest).rawBody;
      event = stripe.webhooks.constructEvent(rawBody, signature, webhookSecret);
    } catch (error) {
      functions.logger.error('Webhook signature verification failed', error);
      res.status(400).send('Invalid signature');
      return;
    }

    switch (event.type) {
      case 'payment_intent.succeeded':
        await handleIntentUpdate(event.data.object as Stripe.PaymentIntent, 'confirmed', 'succeeded');
        break;
      case 'payment_intent.payment_failed':
        await handleIntentUpdate(event.data.object as Stripe.PaymentIntent, 'payment_failed', 'failed');
        break;
      default:
        functions.logger.info(`Unhandled event type ${event.type}`);
    }

    res.json({ received: true });
  });

export const onJobAssigned = functions
  .region('asia-south1')
  .firestore.document('jobs/{jobId}')
  .onWrite(async (
    change: functions.Change<functions.firestore.DocumentSnapshot>,
    context: functions.EventContext,
  ) => {
    if (!change.after.exists) {
      // Document deleted; nothing to do.
      return;
    }

    const beforeData = change.before.exists ? (change.before.data() as FirestoreDocumentData) : undefined;
    const afterData = change.after.data() as FirestoreDocumentData | undefined;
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

    const jobId = context.params.jobId as string;

    try {
      await notifyProviderOfAssignment(jobId, afterData, currentProviderId);
    } catch (error) {
      functions.logger.error('Failed to notify provider of assignment', {
        jobId,
        providerId: currentProviderId,
        error,
      });
    }
  });

export const onJobCompleted = functions
  .region('asia-south1')
  .firestore.document('jobs/{jobId}')
  .onUpdate(async (
    change: functions.Change<functions.firestore.DocumentSnapshot>,
    context: functions.EventContext,
  ) => {
    const beforeData = change.before.data() as FirestoreDocumentData | undefined;
    const afterData = change.after.data() as FirestoreDocumentData | undefined;

    if (!afterData) {
      return;
    }

    const previousStatus = (beforeData && typeof beforeData.status === 'string') ? beforeData.status : null;
    const currentStatus = typeof afterData.status === 'string' ? afterData.status : null;

    if (currentStatus !== 'completed' || previousStatus === 'completed') {
      return;
    }

    const jobId = context.params.jobId as string;

    try {
      await createCustomerCompletionNotification(jobId, afterData);
    } catch (error) {
      functions.logger.error('Failed to create completion notification for customer', {
        jobId,
        error,
      });
    }
  });

async function handleIntentUpdate(
  intent: Stripe.PaymentIntent,
  status: string,
  paymentStatus: string,
) {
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

async function notifyProviderOfAssignment(
  jobId: string,
  jobData: FirestoreDocumentData,
  providerId: string,
) {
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

  const dataPayload: Record<string, string> = {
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

async function createCustomerCompletionNotification(
  jobId: string,
  jobData: FirestoreDocumentData,
) {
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
  } else {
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

  const dataPayload: Record<string, string> = {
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

async function sendMulticast(
  tokens: string[],
  message: Omit<admin.messaging.MulticastMessage, 'tokens'>,
  cleanupRef?: FirestoreDocumentReference,
) {
  if (tokens.length === 0) {
    return;
  }

  try {
    const response = await admin.messaging().sendEachForMulticast({
      ...message,
      tokens,
    });

    const invalidTokens: string[] = [];

    response.responses.forEach((resp: admin.messaging.SendResponse, index: number) => {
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
  } catch (error) {
    functions.logger.error('Unexpected error while sending FCM multicast', { error });
  }
}

function sanitizeTokens(value: unknown): string[] {
  if (!Array.isArray(value)) {
    return [];
  }

  return value
    .filter((token): token is string => typeof token === 'string')
    .map((token) => token.trim())
    .filter((token) => token.length > 0);
}

function formatTimestamp(value: unknown): string | undefined {
  if (value instanceof admin.firestore.Timestamp) {
    const timestampValue = value as admin.firestore.Timestamp;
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

export const onBookingCreated = functions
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

export { onAdminNotificationCreate } from './notifications/adminNotifications';

export const onBookingUpdated = functions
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
    await earningsRef.set(
      {
        bookingId: context.params.bookingId,
        providerId: after['providerId'] ?? null,
        customerId: after['customerId'] ?? null,
        price: after['price'] ?? 0,
        completedAt: admin.firestore.FieldValue.serverTimestamp(),
        source: 'stub-onBookingUpdated',
      },
      { merge: true },
    );

    functions.logger.info('Earnings stub document ensured after booking completion', {
      bookingId: context.params.bookingId,
    });
  });

export const onChatMessageCreated = functions
  .region('asia-south1')
  .firestore.document('bookings/{bookingId}/messages/{messageId}')
  .onCreate(async (snapshot, context) => {
    const messageData = snapshot.data();
    if (!messageData) {
      return;
    }

    const bookingId = context.params.bookingId;
    const senderRole = messageData.senderRole as string;
    const senderName = messageData.senderName as string;
    const messageText = messageData.message as string;
    const imageUrl = messageData.imageUrl as string | undefined;

    // Ignore system messages
    if (senderRole === 'system') {
      return;
    }

    try {
      let recipientId = messageData.receiverId as string | undefined;
      let recipientCollection = '';

      // Determine recipient based on sender role
      if (senderRole === 'provider') {
        recipientCollection = 'users'; // Recipient is customer
        if (!recipientId) {
          // Fallback: fetch booking to get customerId
          const bookingSnap = await admin.firestore().collection('bookings').doc(bookingId).get();
          recipientId = bookingSnap.data()?.customerId as string;
        }
      } else if (senderRole === 'customer') {
        recipientCollection = 'providers'; // Recipient is provider
        if (!recipientId) {
          // Fallback: fetch booking to get providerId
          const bookingSnap = await admin.firestore().collection('bookings').doc(bookingId).get();
          recipientId = bookingSnap.data()?.providerId as string;
        }
      } else {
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

    } catch (error) {
      functions.logger.error('Failed to send chat notification', { error, bookingId });
    }
  });

