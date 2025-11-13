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
exports.updateProviderStats = void 0;
const functions = __importStar(require("firebase-functions"));
const admin = __importStar(require("firebase-admin"));
const firestore_1 = require("firebase-admin/firestore");
/**
 * Updates provider statistics when bookings are completed
 * Triggered by Firestore write on bookings collection
 */
exports.updateProviderStats = functions
    .region('asia-south1')
    .firestore.document('bookings/{bookingId}')
    .onWrite(async (change, context) => {
    const bookingData = change.after.data();
    // Only process completed bookings
    if (!bookingData || bookingData.status !== 'completed') {
        return;
    }
    // Check if this is a status change to completed
    const wasCompleted = change.before.exists &&
        change.before.data()?.status === 'completed';
    if (wasCompleted) {
        return; // Already processed
    }
    const { providerId, totalPrice = 0, scheduledDate } = bookingData;
    try {
        const db = admin.firestore();
        const providerRef = db.collection('providers').doc(providerId);
        const statsRef = db.collection('analytics').doc(`provider_${providerId}`);
        // Update provider's total completed jobs and revenue
        await providerRef.update({
            'stats.completedJobs': firestore_1.FieldValue.increment(1),
            'stats.totalRevenue': firestore_1.FieldValue.increment(totalPrice),
            'stats.lastJobDate': firestore_1.FieldValue.serverTimestamp(),
        });
        // Update detailed analytics
        const month = scheduledDate?.toDate?.()?.toISOString().slice(0, 7) ||
            new Date().toISOString().slice(0, 7);
        const statsDoc = await statsRef.get();
        const currentStats = statsDoc.data() || {};
        const monthlyData = currentStats.monthly || {};
        const currentMonthData = monthlyData[month] || {
            completedJobs: 0,
            revenue: 0,
            avgRating: 0,
        };
        monthlyData[month] = {
            completedJobs: (currentMonthData.completedJobs || 0) + 1,
            revenue: (currentMonthData.revenue || 0) + totalPrice,
            avgRating: currentMonthData.avgRating || 0,
        };
        await statsRef.set({
            providerId,
            monthly: monthlyData,
            totalCompletedJobs: firestore_1.FieldValue.increment(1),
            totalRevenue: firestore_1.FieldValue.increment(totalPrice),
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        }, { merge: true });
        functions.logger.log(`Updated stats for provider: ${providerId}`);
    }
    catch (error) {
        functions.logger.error('Error updating provider stats:', error);
    }
});
//# sourceMappingURL=providerStats.js.map