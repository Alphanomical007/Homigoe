import { db } from '@/lib/firebase';
import {
    collection,
    query,
    where,
    onSnapshot,
    doc,
    addDoc,
    Timestamp
} from 'firebase/firestore';

export interface AdminLiveJob {
    id: string;
    providerId: string;
    customerId: string;
    serviceName: string;
    status: string;
    customerName: string;
    customerAddress: string;
    startTime: Date | null;
    initialLocation?: { // Piggyback for Pending Orders visualization
        latitude: number;
        longitude: number;
    };
}

export interface ProviderLocation {
    latitude: number;
    longitude: number;
    heading: number;
    speed: number;
    timestamp: Date;
}

export const AdminRepository = {
    // Stream active orders (confirmed, in_progress, arriving)
    subscribeToActiveOrders: (onUpdate: (jobs: AdminLiveJob[]) => void) => {
        const q = query(
            collection(db, 'bookings'),
            where('status', 'in', ['confirmed', 'in_progress', 'arriving'])
        );

        return onSnapshot(q, (snapshot) => {
            const jobs = snapshot.docs.map(doc => {
                const data = doc.data();
                return {
                    id: doc.id,
                    providerId: data.providerId,
                    customerId: data.userId,
                    serviceName: data.serviceName || 'Service',
                    status: data.status,
                    customerName: data.userName || 'Customer',
                    customerAddress: data.address || '',
                    startTime: data.scheduledAt ? (data.scheduledAt as Timestamp).toDate() : null,
                } as AdminLiveJob;
            });
            onUpdate(jobs);
        });
    },

    // Stream pending/searching orders (DEMAND)
    subscribeToPendingOrders: (onUpdate: (jobs: AdminLiveJob[]) => void) => {
        const q = query(
            collection(db, 'bookings'),
            where('status', 'in', ['pending', 'searching', 'payment_processing'])
        );

        return onSnapshot(q, (snapshot) => {
            const jobs = snapshot.docs.map(doc => {
                const data = doc.data();
                // Extract lat/lng from address map if available, or top-level if migrated
                // We need this for the map visualization of demand
                const addressMap = data.address as { latitude?: number; longitude?: number } | undefined;
                const lat = (addressMap && addressMap.latitude) ? addressMap.latitude : data.latitude;
                const lng = (addressMap && addressMap.longitude) ? addressMap.longitude : data.longitude;

                const loc = (lat && lng) ? {
                    latitude: lat,
                    longitude: lng,
                    heading: 0,
                    speed: 0,
                    timestamp: new Date()
                } : null;

                return {
                    id: doc.id,
                    providerId: '', // No provider yet
                    customerId: data.userId,
                    serviceName: data.serviceName || 'Service',
                    status: data.status,
                    customerName: data.userName || 'Customer',
                    customerAddress: '',
                    startTime: data.scheduledAt ? (data.scheduledAt as Timestamp).toDate() : null,
                    initialLocation: loc || undefined,
                } as AdminLiveJob;
            });
            onUpdate(jobs);
        });
    },

    // Stream single provider location
    subscribeToProviderLocation: (providerId: string, onUpdate: (loc: ProviderLocation | null) => void) => {
        // CHANGED: Listen to root document 'providers/{uid}' instead of subcollection
        const docRef = doc(db, 'providers', providerId);
        return onSnapshot(docRef, (snapshot) => {
            if (snapshot.exists()) {
                const data = snapshot.data();
                // Check if 'currentLocation' map exists (new format)
                if (data.currentLocation) {
                    onUpdate({
                        latitude: data.currentLocation.latitude,
                        longitude: data.currentLocation.longitude,
                        heading: data.currentLocation.heading || 0,
                        speed: data.currentLocation.speed || 0,
                        timestamp: data.lastLocationUpdate ? (data.lastLocationUpdate as Timestamp).toDate() : new Date(),
                    });
                }
                // Fallback to legacy 'location' GeoPoint if needed
                else if (data.location) {
                    onUpdate({
                        latitude: data.location.latitude,
                        longitude: data.location.longitude,
                        heading: 0,
                        speed: 0,
                        timestamp: data.lastActive ? (data.lastActive as Timestamp).toDate() : new Date(),
                    });
                }
                else {
                    onUpdate(null);
                }
            } else {
                onUpdate(null);
            }
        });
    },

    // Log admin actions for security/audit
    logAuditEvent: async (action: string, entity: string, details: unknown, adminEmail: string) => {
        try {
            await addDoc(collection(db, 'admin_audit_logs'), {
                action,
                entity,
                details,
                performedBy: adminEmail,
                timestamp: Timestamp.now(),
            });
        } catch (error) {
            console.error('Failed to log audit event:', error);
            // Non-blocking: don't throw, just log error
        }
    }
};
