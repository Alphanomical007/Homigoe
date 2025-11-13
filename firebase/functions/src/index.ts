import * as admin from 'firebase-admin';

// Initialize Firebase Admin as early as possible so other modules that import
// this file (or sibling modules) don't attempt to use admin services before
// the default app exists. This prevents "The default Firebase app does not
// exist" runtime errors when compiled modules are loaded in the emulator.
admin.initializeApp();

import { stripeWebhook } from './stripe/webhook';
import { createPaymentIntent } from './stripe/paymentIntent';
import { sendBookingNotification } from './notifications/bookingNotifications';
import { generateInvoice } from './documents/invoiceGenerator';
import { fanOutNotification } from './notifications/processors/fanOutNotifications';
import { updateProviderStats } from './analytics/providerStats';
import type { HttpsFunction } from 'firebase-functions';

// Import new API functions
import {
	createOrder,
	getMyOrders,
	updateOrderStatus,
	cancelOrder,
	getServices,
	searchServices,
	getProviders,
	getProviderProfile,
	updateProviderAvailability,
} from './api/index';

// Import dashboard stats triggers
import {
	updateDashboardStatsOnBookingChange,
	recalculateDashboardStatsDaily,
} from './triggers/dashboardStats';

// Use require here because VS Code sometimes fails to resolve the sibling TypeScript file while the
// Firebase compiler handles it correctly. Casting keeps the exported symbol typed for consumers.
const { adminProxy } = require('./adminProxy') as { adminProxy: HttpsFunction };

// NOTE: admin.initializeApp() is called near the top of this file to ensure
// the default app is available to all imported modules.

// Export Cloud Functions
export {
	// Stripe/Payment functions
	stripeWebhook,
	createPaymentIntent,
	
	// Notification functions
	sendBookingNotification,
	fanOutNotification,
	
	// Document functions
	generateInvoice,
	
	// Analytics functions
	updateProviderStats,
	
	// Admin functions
	adminProxy,
	
	// API Gateway functions
	createOrder,
	getMyOrders,
	updateOrderStatus,
	cancelOrder,
	getServices,
	searchServices,
	getProviders,
	getProviderProfile,
	updateProviderAvailability,
	
	// Dashboard triggers
	updateDashboardStatsOnBookingChange,
	recalculateDashboardStatsDaily,
};

