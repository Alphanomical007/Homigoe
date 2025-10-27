import * as admin from 'firebase-admin';
import { stripeWebhook } from './stripe/webhook';
import { createPaymentIntent } from './stripe/paymentIntent';
import { sendBookingNotification } from './notifications/bookingNotifications';
import { generateInvoice } from './documents/invoiceGenerator';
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

// Initialize Firebase Admin
admin.initializeApp();

// Export Cloud Functions
export {
	// Stripe/Payment functions
	stripeWebhook,
	createPaymentIntent,
	
	// Notification functions
	sendBookingNotification,
	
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

