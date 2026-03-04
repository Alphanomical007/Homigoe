import * as admin from 'firebase-admin';

// Initialize Firebase Admin as early as possible so other modules that import
// this file (or sibling modules) don't attempt to use admin services before
// the default app exists. This prevents "The default Firebase app does not
// exist" runtime errors when compiled modules are loaded in the emulator.
admin.initializeApp();

import { sendBookingNotification } from './notifications/bookingNotifications';
import { generateInvoice } from './documents/invoiceGenerator';
import { fanOutNotification } from './notifications/processors/fanOutNotifications';
import { sendPushNotification } from './triggers/notificationTriggers';
import { updateProviderStats } from './analytics/providerStats';
import type { HttpsFunction } from 'firebase-functions';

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

import {
	updateDashboardStatsOnBookingChange,
	recalculateDashboardStatsDaily,
} from './triggers/dashboardStats';

import { updateProviderEarningsOnJobCompletion } from './triggers/providerEarnings';
import { trackJobOfferStatusMetrics } from './triggers/offerMetrics';

import { onBookingCreated, acceptOrder } from './triggers/orders';
import { checkStaleOrders } from './scheduled/dispatcher';
import { processJobCirculation } from './scheduled/circulation';
import { checkExpiredOffers } from './scheduled/offerCleanup';
import { manageTopicsOnUserUpdate, manageTopicsOnProviderUpdate } from './triggers/topics';
import { sendAdminBroadcast } from './callables/broadcast';
import { checkScheduledJobs } from './scheduled/jobs';

const { adminProxy } = require('./adminProxy') as { adminProxy: HttpsFunction };

export {
	sendBookingNotification,
	fanOutNotification,

	generateInvoice,

	updateProviderStats,

	adminProxy,

	createOrder,
	getMyOrders,
	updateOrderStatus,
	cancelOrder,
	getServices,
	searchServices,
	getProviders,
	getProviderProfile,
	updateProviderAvailability,

	updateDashboardStatsOnBookingChange,
	recalculateDashboardStatsDaily,

	updateProviderEarningsOnJobCompletion,
	trackJobOfferStatusMetrics,

	sendPushNotification,

	// Phase 3: Intelligent Job Circulation
	onBookingCreated,
	acceptOrder,
	checkStaleOrders,
	processJobCirculation,
	checkScheduledJobs,
	checkExpiredOffers,

	// Phase 6: Notifications Architecture
	manageTopicsOnUserUpdate,
	manageTopicsOnProviderUpdate,
	sendAdminBroadcast,
};

