import { db } from '@/lib/firebase';
import {
    collection,
    query,
    where,
    onSnapshot,
    doc,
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
        // Note: 'arriving' might be a sub-status or handled via 'in_progress' with metadata
        // Adjust status list as per your Booking/Order model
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
                    customerId: data.userId, // verifying mapping
                    serviceName: data.serviceName || 'Service',
                    status: data.status,
                    customerName: data.userName || 'Customer', // verifying mapping
                    customerAddress: data.address || '',
                    startTime: data.scheduledAt ? (data.scheduledAt as Timestamp).toDate() : null,
                } as AdminLiveJob;
            });
            onUpdate(jobs);
        });
    },

    // Stream single provider location
    subscribeToProviderLocation: (providerId: string, onUpdate: (loc: ProviderLocation | null) => void) => {
        const docRef = doc(db, 'providers', providerId, 'liveLocation', 'current');
        return onSnapshot(docRef, (snapshot) => {
            if (snapshot.exists()) {
                const data = snapshot.data();
                onUpdate({
                    latitude: data.latitude,
                    longitude: data.longitude,
                    heading: data.heading || 0,
                    speed: data.speed || 0,
                    timestamp: data.timestamp ? (data.timestamp as Timestamp).toDate() : new Date(),
                });
            } else {
                onUpdate(null);
            }
        });
    }
};
