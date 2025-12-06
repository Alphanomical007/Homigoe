import {
    collection,
    addDoc,
    query,
    orderBy,
    limit,
    getDocs,
    Timestamp,
} from 'firebase/firestore';
import { db, auth } from '@/lib/firebase';

export interface AuditLog {
    id: string;
    action: string;
    adminEmail: string;
    adminId: string;
    targetId?: string;
    details?: Record<string, unknown>;
    timestamp: Date;
}

const COLLECTION = 'audit_logs';

export const AuditLogService = {
    async logAction(action: string, targetId?: string, details?: Record<string, unknown>) {
        if (!auth.currentUser) return; // Should not happen in protected routes

        try {
            await addDoc(collection(db, COLLECTION), {
                action,
                adminEmail: auth.currentUser.email,
                adminId: auth.currentUser.uid,
                targetId,
                details: details ? JSON.stringify(details) : null,
                timestamp: Timestamp.now(),
            });
        } catch (error) {
            console.error('Failed to log action:', error);
        }
    },

    async getLogs(limitCount = 50): Promise<AuditLog[]> {
        try {
            const q = query(
                collection(db, COLLECTION),
                orderBy('timestamp', 'desc'),
                limit(limitCount)
            );

            const snapshot = await getDocs(q);
            return snapshot.docs.map(doc => {
                const data = doc.data();
                return {
                    id: doc.id,
                    action: data.action,
                    adminEmail: data.adminEmail,
                    adminId: data.adminId,
                    targetId: data.targetId,
                    details: data.details ? JSON.parse(data.details) : undefined,
                    timestamp: data.timestamp?.toDate() || new Date(),
                };
            });
        } catch (error) {
            console.error('Failed to fetch audit logs:', error);
            return [];
        }
    }
};
