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
exports.onAdminNotificationCreate = void 0;
const admin = __importStar(require("firebase-admin"));
const logger = __importStar(require("firebase-functions/logger"));
const firestore_1 = require("firebase-functions/v2/firestore");
exports.onAdminNotificationCreate = (0, firestore_1.onDocumentCreated)('admin_notifications/{notificationId}', async (event) => {
    try {
        if (!event.data)
            return;
        const data = event.data.data() ?? {};
        const target = data['target'];
        const title = typeof data['title'] === 'string' ? data['title'] : 'Admin Broadcast';
        const body = typeof data['body'] === 'string' ? data['body'] : 'New admin notification';
        const metadata = data['metadata'] ?? {};
        const normalizedTargets = Array.isArray(target)
            ? target
                .filter((value) => typeof value === 'string')
                .map((value) => value.trim())
                .filter((value) => value.length > 0)
            : typeof target === 'string' && target.trim().length > 0
                ? [target.trim()]
                : ['all'];
        logger.info('Processing admin notification', {
            notificationId: event.params.notificationId,
            targets: normalizedTargets,
            title,
        });
        // Resolve users
        const userIds = new Set();
        const db = admin.firestore();
        // Helper to fetch users by role
        const fetchUsersByRole = async (role) => {
            const usersSnap = await db.collection('users').where('role', '==', role).get();
            usersSnap.forEach((doc) => userIds.add(doc.id));
        };
        const audiences = new Set(normalizedTargets);
        if (audiences.has('all')) {
            await fetchUsersByRole('customer');
            await fetchUsersByRole('provider');
        }
        else {
            if (audiences.has('customers'))
                await fetchUsersByRole('customer');
            if (audiences.has('providers'))
                await fetchUsersByRole('provider');
        }
        if (userIds.size === 0) {
            logger.warn('No users found for target audience', { targets: normalizedTargets });
            await event.data.ref.update({ status: 'completed', deliveredCount: 0 });
            return;
        }
        logger.info(`Found ${userIds.size} users to notify.`);
        // Fan-out
        const notificationsRef = db.collection('notifications');
        const chunks = [];
        let currentChunk = [];
        userIds.forEach((uid) => {
            if (currentChunk.length === 400) {
                chunks.push(currentChunk);
                currentChunk = [];
            }
            currentChunk.push(uid);
        });
        if (currentChunk.length > 0)
            chunks.push(currentChunk);
        let deliveredCount = 0;
        await Promise.all(chunks.map(async (chunk) => {
            const batch = db.batch();
            chunk.forEach((uid) => {
                const ref = notificationsRef.doc();
                batch.set(ref, {
                    userId: uid,
                    title,
                    body,
                    metadata,
                    target: normalizedTargets,
                    adminNotificationId: event.params.notificationId,
                    createdAt: admin.firestore.FieldValue.serverTimestamp(),
                    isRead: false,
                    delivery: 'cloud-function-fanout',
                });
            });
            await batch.commit();
            deliveredCount += chunk.length;
        }));
        await event.data.ref.update({
            status: 'completed',
            deliveredCount,
            processedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        logger.info('Admin notification fan-out completed', {
            notificationId: event.params.notificationId,
            deliveredCount,
        });
    }
    catch (error) {
        logger.error('Error in onAdminNotificationCreate', error);
    }
});
//# sourceMappingURL=adminNotifications.js.map