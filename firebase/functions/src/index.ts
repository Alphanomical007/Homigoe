import * as admin from 'firebase-admin';
import { stripeWebhook } from './stripe/webhook';
import { createPaymentIntent } from './stripe/paymentIntent';
import { sendBookingNotification } from './notifications/bookingNotifications';
import { generateInvoice } from './documents/invoiceGenerator';
import { updateProviderStats } from './analytics/providerStats';
import type { HttpsFunction } from 'firebase-functions';

// Use require here because VS Code sometimes fails to resolve the sibling TypeScript file while the
// Firebase compiler handles it correctly. Casting keeps the exported symbol typed for consumers.
const { adminProxy } = require('./adminProxy') as { adminProxy: HttpsFunction };

// Initialize Firebase Admin
admin.initializeApp();

// Export Cloud Functions
export {
	stripeWebhook,
	createPaymentIntent,
	sendBookingNotification,
	generateInvoice,
	updateProviderStats,
	adminProxy,
};
