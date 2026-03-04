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
Object.defineProperty(exports, "__esModule", { value: true });
exports.sendAdminBroadcast = exports.manageTopicsOnProviderUpdate = exports.manageTopicsOnUserUpdate = exports.checkExpiredOffers = exports.checkScheduledJobs = exports.processJobCirculation = exports.checkStaleOrders = exports.acceptOrder = exports.onBookingCreated = exports.sendPushNotification = exports.trackJobOfferStatusMetrics = exports.updateProviderEarningsOnJobCompletion = exports.recalculateDashboardStatsDaily = exports.updateDashboardStatsOnBookingChange = exports.updateProviderAvailability = exports.getProviderProfile = exports.getProviders = exports.searchServices = exports.getServices = exports.cancelOrder = exports.updateOrderStatus = exports.getMyOrders = exports.createOrder = exports.adminProxy = exports.updateProviderStats = exports.generateInvoice = exports.fanOutNotification = exports.sendBookingNotification = void 0;
const admin = __importStar(require("firebase-admin"));
// Initialize Firebase Admin as early as possible so other modules that import
// this file (or sibling modules) don't attempt to use admin services before
// the default app exists. This prevents "The default Firebase app does not
// exist" runtime errors when compiled modules are loaded in the emulator.
admin.initializeApp();
const bookingNotifications_1 = require("./notifications/bookingNotifications");
Object.defineProperty(exports, "sendBookingNotification", { enumerable: true, get: function () { return bookingNotifications_1.sendBookingNotification; } });
const invoiceGenerator_1 = require("./documents/invoiceGenerator");
Object.defineProperty(exports, "generateInvoice", { enumerable: true, get: function () { return invoiceGenerator_1.generateInvoice; } });
const fanOutNotifications_1 = require("./notifications/processors/fanOutNotifications");
Object.defineProperty(exports, "fanOutNotification", { enumerable: true, get: function () { return fanOutNotifications_1.fanOutNotification; } });
const notificationTriggers_1 = require("./triggers/notificationTriggers");
Object.defineProperty(exports, "sendPushNotification", { enumerable: true, get: function () { return notificationTriggers_1.sendPushNotification; } });
const providerStats_1 = require("./analytics/providerStats");
Object.defineProperty(exports, "updateProviderStats", { enumerable: true, get: function () { return providerStats_1.updateProviderStats; } });
const index_1 = require("./api/index");
Object.defineProperty(exports, "createOrder", { enumerable: true, get: function () { return index_1.createOrder; } });
Object.defineProperty(exports, "getMyOrders", { enumerable: true, get: function () { return index_1.getMyOrders; } });
Object.defineProperty(exports, "updateOrderStatus", { enumerable: true, get: function () { return index_1.updateOrderStatus; } });
Object.defineProperty(exports, "cancelOrder", { enumerable: true, get: function () { return index_1.cancelOrder; } });
Object.defineProperty(exports, "getServices", { enumerable: true, get: function () { return index_1.getServices; } });
Object.defineProperty(exports, "searchServices", { enumerable: true, get: function () { return index_1.searchServices; } });
Object.defineProperty(exports, "getProviders", { enumerable: true, get: function () { return index_1.getProviders; } });
Object.defineProperty(exports, "getProviderProfile", { enumerable: true, get: function () { return index_1.getProviderProfile; } });
Object.defineProperty(exports, "updateProviderAvailability", { enumerable: true, get: function () { return index_1.updateProviderAvailability; } });
const dashboardStats_1 = require("./triggers/dashboardStats");
Object.defineProperty(exports, "updateDashboardStatsOnBookingChange", { enumerable: true, get: function () { return dashboardStats_1.updateDashboardStatsOnBookingChange; } });
Object.defineProperty(exports, "recalculateDashboardStatsDaily", { enumerable: true, get: function () { return dashboardStats_1.recalculateDashboardStatsDaily; } });
const providerEarnings_1 = require("./triggers/providerEarnings");
Object.defineProperty(exports, "updateProviderEarningsOnJobCompletion", { enumerable: true, get: function () { return providerEarnings_1.updateProviderEarningsOnJobCompletion; } });
const offerMetrics_1 = require("./triggers/offerMetrics");
Object.defineProperty(exports, "trackJobOfferStatusMetrics", { enumerable: true, get: function () { return offerMetrics_1.trackJobOfferStatusMetrics; } });
const orders_1 = require("./triggers/orders");
Object.defineProperty(exports, "onBookingCreated", { enumerable: true, get: function () { return orders_1.onBookingCreated; } });
Object.defineProperty(exports, "acceptOrder", { enumerable: true, get: function () { return orders_1.acceptOrder; } });
const dispatcher_1 = require("./scheduled/dispatcher");
Object.defineProperty(exports, "checkStaleOrders", { enumerable: true, get: function () { return dispatcher_1.checkStaleOrders; } });
const circulation_1 = require("./scheduled/circulation");
Object.defineProperty(exports, "processJobCirculation", { enumerable: true, get: function () { return circulation_1.processJobCirculation; } });
const offerCleanup_1 = require("./scheduled/offerCleanup");
Object.defineProperty(exports, "checkExpiredOffers", { enumerable: true, get: function () { return offerCleanup_1.checkExpiredOffers; } });
const topics_1 = require("./triggers/topics");
Object.defineProperty(exports, "manageTopicsOnUserUpdate", { enumerable: true, get: function () { return topics_1.manageTopicsOnUserUpdate; } });
Object.defineProperty(exports, "manageTopicsOnProviderUpdate", { enumerable: true, get: function () { return topics_1.manageTopicsOnProviderUpdate; } });
const broadcast_1 = require("./callables/broadcast");
Object.defineProperty(exports, "sendAdminBroadcast", { enumerable: true, get: function () { return broadcast_1.sendAdminBroadcast; } });
const jobs_1 = require("./scheduled/jobs");
Object.defineProperty(exports, "checkScheduledJobs", { enumerable: true, get: function () { return jobs_1.checkScheduledJobs; } });
const { adminProxy } = require('./adminProxy');
exports.adminProxy = adminProxy;
//# sourceMappingURL=index.js.map