import { addDoc, collection, serverTimestamp, query, where, orderBy, limit, onSnapshot } from 'firebase/firestore';
import { db, auth } from '@/lib/firebase';

export interface NotificationPayload {
    title: string;
    body: string;
    targetAudience: 'all' | 'customers' | 'providers';
    type: 'general' | 'promotion' | 'alert';
}

export interface NotificationItem extends NotificationPayload {
    id: string;
    createdAt: Date;
    sentBy?: string;
    sentAt?: unknown;
    status?: string;
}

export const NotificationService = {
    async sendNotification(payload: NotificationPayload) {
        if (!db) throw new Error('Firestore is not initialized');
        if (!auth?.currentUser) throw new Error('User is not authenticated');

        try {
            const docRef = await addDoc(collection(db, 'admin_notifications'), {
                ...payload,
                sentBy: auth.currentUser.uid,
                sentAt: serverTimestamp(),
                status: 'pending', // Cloud Function will update to 'sent'
            });
            return docRef.id;
        } catch (error) {
            console.error('Error sending notification:', error);
            throw error;
        }
    },

    subscribeToNotifications(userId: string, callback: (notifications: NotificationItem[]) => void) {
        if (!db) throw new Error('Firestore is not initialized');

        const q = query(
            collection(db, 'admin_notifications'),
            where('targetAudience', 'in', ['all', 'admins']), // Adjust based on your logic
            orderBy('sentAt', 'desc'),
            limit(20)
        );

        return onSnapshot(q, (snapshot) => {
            const notifications = snapshot.docs.map(doc => ({
                id: doc.id,
                ...doc.data(),
                createdAt: doc.data().sentAt?.toDate() || new Date(),
            } as NotificationItem));
            callback(notifications);
        });
    }
};
