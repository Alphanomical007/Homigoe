"use strict";
/**
 * API Gateway Functions for Homigoe Platform
 *
 * This file exports HTTP callable functions that serve as API endpoints
 * for the customer and provider mobile apps.
 *
 * All functions:
 * - Require authentication
 * - Validate input data
 * - Return standardized response format
 * - Handle errors gracefully
 */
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
exports.api = exports.updateProviderAvailability = exports.getProviderProfile = exports.getProviders = exports.searchServices = exports.getServices = exports.cancelOrder = exports.updateOrderStatus = exports.getMyOrders = exports.createOrder = void 0;
const functions = __importStar(require("firebase-functions"));
const admin = __importStar(require("firebase-admin"));
const firestore_1 = require("firebase-admin/firestore");
const db = admin.firestore();
// ============================================================================
// HELPER FUNCTIONS
// ============================================================================
/**
 * Validates that the user is authenticated
 */
function requireAuth(context) {
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated to call this function');
    }
    return {
        uid: context.auth.uid,
        email: context.auth.token.email,
    };
}
/**
 * Validates required fields in request data
 */
function validateRequired(data, fields) {
    const missing = fields.filter(field => !data[field]);
    if (missing.length > 0) {
        throw new functions.https.HttpsError('invalid-argument', `Missing required fields: ${missing.join(', ')}`);
    }
}
/**
 * Checks if user has a specific role
 */
async function hasRole(uid, role) {
    const userDoc = await db.collection('users').doc(uid).get();
    return userDoc.exists && userDoc.data()?.role === role;
}
/**
 * Checks if user is an admin
 * Reserved for future admin-only endpoints
 */
// async function isAdmin(uid: string): Promise<boolean> {
//   const adminDoc = await db.collection('admins').doc(uid).get();
//   return adminDoc.exists;
// }
/**
 * Standardized success response
 */
function successResponse(data, message) {
    return {
        success: true,
        data,
        message,
    };
}
/**
 * Standardized error response
 * Reserved for future use - currently using direct response objects
 */
// function errorResponse(error: string): ApiResponse {
//   return {
//     success: false,
//     error,
//   };
// }
// ============================================================================
// ORDER/BOOKING FUNCTIONS
// ============================================================================
/**
 * Create a new order/booking
 */
exports.createOrder = functions.https.onCall(async (data, context) => {
    try {
        const auth = requireAuth(context);
        validateRequired(data, ['serviceId', 'providerId', 'scheduledDate', 'address']);
        // Verify user is a customer
        if (!(await hasRole(auth.uid, 'customer'))) {
            throw new functions.https.HttpsError('permission-denied', 'Only customers can create orders');
        }
        // Verify service exists
        const serviceDoc = await db.collection('services').doc(data.serviceId).get();
        if (!serviceDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'Service not found');
        }
        // Verify provider exists and is active
        const providerDoc = await db.collection('providers').doc(data.providerId).get();
        if (!providerDoc.exists || providerDoc.data()?.status !== 'active') {
            throw new functions.https.HttpsError('not-found', 'Provider not available');
        }
        const service = serviceDoc.data();
        const provider = providerDoc.data();
        // Create order
        const orderData = {
            customerId: auth.uid,
            customerName: data.customerName || '',
            customerEmail: auth.email || '',
            customerPhone: data.customerPhone || '',
            providerId: data.providerId,
            providerName: provider?.businessName || '',
            serviceId: data.serviceId,
            serviceName: service?.name || '',
            serviceCategory: service?.category || '',
            status: 'pending',
            paymentStatus: 'pending',
            scheduledDate: firestore_1.Timestamp.fromDate(new Date(data.scheduledDate)),
            scheduledTimeSlot: data.scheduledTimeSlot || null,
            address: {
                street: data.address.street,
                city: data.address.city,
                state: data.address.state,
                zipCode: data.address.zipCode,
                country: data.address.country || 'US',
                coordinates: data.address.coordinates || null,
            },
            pricing: {
                basePrice: service?.basePrice || 0,
                additionalCharges: data.additionalCharges || [],
                subtotal: data.subtotal || service?.basePrice || 0,
                tax: data.tax || 0,
                discount: data.discount || 0,
                total: data.total || service?.basePrice || 0,
                currency: 'USD',
            },
            requirements: data.requirements || '',
            requirementImages: data.requirementImages || [],
            specialInstructions: data.specialInstructions || '',
            createdAt: firestore_1.FieldValue.serverTimestamp(),
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        };
        const orderRef = await db.collection('orders').add(orderData);
        // Send notification to provider
        await db.collection('notifications').add({
            userId: data.providerId,
            type: 'new_booking',
            title: 'New Booking Request',
            body: `New ${service?.name} booking from ${data.customerName}`,
            data: {
                orderId: orderRef.id,
                customerId: auth.uid,
            },
            isRead: false,
            createdAt: firestore_1.FieldValue.serverTimestamp(),
        });
        return successResponse({
            orderId: orderRef.id,
            ...orderData,
        }, 'Order created successfully');
    }
    catch (error) {
        console.error('Error creating order:', error);
        if (error instanceof functions.https.HttpsError) {
            throw error;
        }
        throw new functions.https.HttpsError('internal', error.message);
    }
});
/**
 * Get orders for authenticated user (customer or provider)
 */
exports.getMyOrders = functions.https.onCall(async (data, context) => {
    try {
        const auth = requireAuth(context);
        const { status, limit = 20, startAfter } = data;
        // Determine if user is customer or provider
        const isCustomer = await hasRole(auth.uid, 'customer');
        const isProvider = await hasRole(auth.uid, 'provider');
        if (!isCustomer && !isProvider) {
            throw new functions.https.HttpsError('permission-denied', 'Invalid user role');
        }
        // Build query
        let query = db.collection('orders');
        if (isCustomer) {
            query = query.where('customerId', '==', auth.uid);
        }
        else {
            query = query.where('providerId', '==', auth.uid);
        }
        if (status) {
            query = query.where('status', '==', status);
        }
        query = query.orderBy('createdAt', 'desc').limit(limit);
        if (startAfter) {
            const startDoc = await db.collection('orders').doc(startAfter).get();
            query = query.startAfter(startDoc);
        }
        const snapshot = await query.get();
        const orders = snapshot.docs.map(doc => ({
            id: doc.id,
            ...doc.data(),
        }));
        return successResponse({
            orders,
            hasMore: orders.length === limit,
        });
    }
    catch (error) {
        console.error('Error getting orders:', error);
        if (error instanceof functions.https.HttpsError) {
            throw error;
        }
        throw new functions.https.HttpsError('internal', error.message);
    }
});
/**
 * Update order status (provider only)
 */
exports.updateOrderStatus = functions.https.onCall(async (data, context) => {
    try {
        const auth = requireAuth(context);
        validateRequired(data, ['orderId', 'status']);
        // Verify user is a provider
        if (!(await hasRole(auth.uid, 'provider'))) {
            throw new functions.https.HttpsError('permission-denied', 'Only providers can update order status');
        }
        const orderRef = db.collection('orders').doc(data.orderId);
        const orderDoc = await orderRef.get();
        if (!orderDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'Order not found');
        }
        const order = orderDoc.data();
        // Verify provider owns this order
        if (order?.providerId !== auth.uid) {
            throw new functions.https.HttpsError('permission-denied', 'You do not have permission to update this order');
        }
        // Validate status transition
        const validStatuses = ['pending', 'confirmed', 'en_route', 'in_progress', 'completed', 'cancelled'];
        if (!validStatuses.includes(data.status)) {
            throw new functions.https.HttpsError('invalid-argument', 'Invalid status');
        }
        // Update order
        await orderRef.update({
            status: data.status,
            statusHistory: firestore_1.FieldValue.arrayUnion({
                status: data.status,
                timestamp: firestore_1.FieldValue.serverTimestamp(),
                updatedBy: auth.uid,
            }),
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
            ...(data.estimatedArrival && { estimatedArrival: data.estimatedArrival }),
            ...(data.notes && { providerNotes: data.notes }),
        });
        // Send notification to customer
        await db.collection('notifications').add({
            userId: order?.customerId,
            type: 'order_status_update',
            title: 'Order Status Updated',
            body: `Your order status has been updated to: ${data.status}`,
            data: {
                orderId: data.orderId,
                status: data.status,
            },
            isRead: false,
            createdAt: firestore_1.FieldValue.serverTimestamp(),
        });
        return successResponse({ orderId: data.orderId, status: data.status }, 'Order status updated');
    }
    catch (error) {
        console.error('Error updating order status:', error);
        if (error instanceof functions.https.HttpsError) {
            throw error;
        }
        throw new functions.https.HttpsError('internal', error.message);
    }
});
/**
 * Cancel order (customer or provider)
 */
exports.cancelOrder = functions.https.onCall(async (data, context) => {
    try {
        const auth = requireAuth(context);
        validateRequired(data, ['orderId', 'reason']);
        const orderRef = db.collection('orders').doc(data.orderId);
        const orderDoc = await orderRef.get();
        if (!orderDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'Order not found');
        }
        const order = orderDoc.data();
        // Verify user is involved in this order
        if (order?.customerId !== auth.uid && order?.providerId !== auth.uid) {
            throw new functions.https.HttpsError('permission-denied', 'You do not have permission to cancel this order');
        }
        // Check if order can be cancelled
        if (['completed', 'cancelled', 'disputed'].includes(order?.status)) {
            throw new functions.https.HttpsError('failed-precondition', 'Order cannot be cancelled in current status');
        }
        // Update order
        await orderRef.update({
            status: 'cancelled',
            cancellationReason: data.reason,
            cancelledBy: auth.uid,
            cancelledAt: firestore_1.FieldValue.serverTimestamp(),
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        });
        // Notify the other party
        const notifyUserId = order?.customerId === auth.uid ? order?.providerId : order?.customerId;
        await db.collection('notifications').add({
            userId: notifyUserId,
            type: 'order_cancelled',
            title: 'Order Cancelled',
            body: `Order has been cancelled. Reason: ${data.reason}`,
            data: {
                orderId: data.orderId,
                reason: data.reason,
            },
            isRead: false,
            createdAt: firestore_1.FieldValue.serverTimestamp(),
        });
        return successResponse({ orderId: data.orderId }, 'Order cancelled successfully');
    }
    catch (error) {
        console.error('Error cancelling order:', error);
        if (error instanceof functions.https.HttpsError) {
            throw error;
        }
        throw new functions.https.HttpsError('internal', error.message);
    }
});
// ============================================================================
// SERVICE FUNCTIONS
// ============================================================================
/**
 * Get all active services (public)
 */
exports.getServices = functions.https.onCall(async (data) => {
    try {
        const { category, limit = 50, startAfter } = data;
        let query = db.collection('services')
            .where('isActive', '==', true);
        if (category) {
            query = query.where('category', '==', category);
        }
        query = query.orderBy('rating', 'desc').limit(limit);
        if (startAfter) {
            const startDoc = await db.collection('services').doc(startAfter).get();
            query = query.startAfter(startDoc);
        }
        const snapshot = await query.get();
        const services = snapshot.docs.map(doc => ({
            id: doc.id,
            ...doc.data(),
        }));
        return successResponse({
            services,
            hasMore: services.length === limit,
        });
    }
    catch (error) {
        console.error('Error getting services:', error);
        throw new functions.https.HttpsError('internal', error.message);
    }
});
/**
 * Search services by name or tags
 */
exports.searchServices = functions.https.onCall(async (data) => {
    try {
        validateRequired(data, ['query']);
        const searchQuery = data.query.toLowerCase();
        // This is a simple implementation - for production, use Algolia or similar
        const snapshot = await db.collection('services')
            .where('isActive', '==', true)
            .get();
        const services = snapshot.docs
            .map(doc => ({
            id: doc.id,
            ...doc.data(),
        }))
            .filter((service) => {
            return service.name?.toLowerCase().includes(searchQuery) ||
                service.description?.toLowerCase().includes(searchQuery) ||
                service.tags?.some((tag) => tag.toLowerCase().includes(searchQuery));
        })
            .slice(0, data.limit || 20);
        return successResponse({ services });
    }
    catch (error) {
        console.error('Error searching services:', error);
        throw new functions.https.HttpsError('internal', error.message);
    }
});
// ============================================================================
// PROVIDER FUNCTIONS
// ============================================================================
/**
 * Get active providers (optionally filter by service category)
 */
exports.getProviders = functions.https.onCall(async (data) => {
    try {
        const { serviceCategory, limit = 20, startAfter } = data;
        let query = db.collection('providers')
            .where('status', '==', 'active');
        if (serviceCategory) {
            query = query.where('serviceCategories', 'array-contains', serviceCategory);
        }
        query = query.orderBy('rating', 'desc').limit(limit);
        if (startAfter) {
            const startDoc = await db.collection('providers').doc(startAfter).get();
            query = query.startAfter(startDoc);
        }
        const snapshot = await query.get();
        const providers = snapshot.docs.map(doc => ({
            id: doc.id,
            ...doc.data(),
        }));
        return successResponse({
            providers,
            hasMore: providers.length === limit,
        });
    }
    catch (error) {
        console.error('Error getting providers:', error);
        throw new functions.https.HttpsError('internal', error.message);
    }
});
/**
 * Get provider profile
 */
exports.getProviderProfile = functions.https.onCall(async (data) => {
    try {
        validateRequired(data, ['providerId']);
        const providerDoc = await db.collection('providers').doc(data.providerId).get();
        if (!providerDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'Provider not found');
        }
        // Get provider reviews
        const reviewsSnapshot = await db.collection('providers')
            .doc(data.providerId)
            .collection('reviews')
            .orderBy('createdAt', 'desc')
            .limit(10)
            .get();
        const reviews = reviewsSnapshot.docs.map(doc => ({
            id: doc.id,
            ...doc.data(),
        }));
        return successResponse({
            provider: {
                id: providerDoc.id,
                ...providerDoc.data(),
            },
            reviews,
        });
    }
    catch (error) {
        console.error('Error getting provider profile:', error);
        if (error instanceof functions.https.HttpsError) {
            throw error;
        }
        throw new functions.https.HttpsError('internal', error.message);
    }
});
/**
 * Update provider availability (provider only)
 */
exports.updateProviderAvailability = functions.https.onCall(async (data, context) => {
    try {
        const auth = requireAuth(context);
        validateRequired(data, ['isAvailable']);
        if (!(await hasRole(auth.uid, 'provider'))) {
            throw new functions.https.HttpsError('permission-denied', 'Only providers can update availability');
        }
        // Find provider document by userId
        const providersSnapshot = await db.collection('providers')
            .where('userId', '==', auth.uid)
            .limit(1)
            .get();
        if (providersSnapshot.empty) {
            throw new functions.https.HttpsError('not-found', 'Provider profile not found');
        }
        const providerDoc = providersSnapshot.docs[0];
        await providerDoc.ref.update({
            isAvailable: data.isAvailable,
            updatedAt: firestore_1.FieldValue.serverTimestamp(),
        });
        return successResponse({
            providerId: providerDoc.id,
            isAvailable: data.isAvailable,
        }, 'Availability updated successfully');
    }
    catch (error) {
        console.error('Error updating availability:', error);
        if (error instanceof functions.https.HttpsError) {
            throw error;
        }
        throw new functions.https.HttpsError('internal', error.message);
    }
});
// Export all API functions
exports.api = {
    createOrder: exports.createOrder,
    getMyOrders: exports.getMyOrders,
    updateOrderStatus: exports.updateOrderStatus,
    cancelOrder: exports.cancelOrder,
    getServices: exports.getServices,
    searchServices: exports.searchServices,
    getProviders: exports.getProviders,
    getProviderProfile: exports.getProviderProfile,
    updateProviderAvailability: exports.updateProviderAvailability,
};
//# sourceMappingURL=index.js.map