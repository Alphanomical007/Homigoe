import {
  addDoc,
  collection,
  Firestore,
  serverTimestamp,
} from 'firebase/firestore';
import { db } from '@/lib/firebase';

export type AdminNotificationAudience = 'customers' | 'providers' | 'all';

export interface AdminBroadcastPayload {
  title: string;
  body: string;
  target: AdminNotificationAudience | AdminNotificationAudience[];
  metadata?: Record<string, unknown>;
}

export interface AdminBroadcastResult {
  audience: AdminNotificationAudience[];
  delivered: number;
}

const ADMIN_AUDIT_COLLECTION = 'admin_notifications';

const ensureDb = (): Firestore => {
  if (!db) {
    throw new Error('Firebase has not been initialised. Cannot send notifications.');
  }
  return db;
};

const normalizeAudience = (
  raw: AdminNotificationAudience | AdminNotificationAudience[],
): AdminNotificationAudience[] => {
  const list = Array.isArray(raw) ? raw : [raw];
  const normalized = new Set<AdminNotificationAudience>();

  if (list.includes('all')) {
    normalized.add('customers');
    normalized.add('providers');
  } else {
    list.forEach((entry) => normalized.add(entry));
  }

  return Array.from(normalized);
};

const logAuditRecord = async (
  firestore: Firestore,
  delivered: number,
  payload: AdminBroadcastPayload,
  audiences: AdminNotificationAudience[],
): Promise<void> => {
  await addDoc(collection(firestore, ADMIN_AUDIT_COLLECTION), {
    title: payload.title,
    body: payload.body,
    target: audiences,
    metadata: payload.metadata ?? {},
    delivered,
    createdAt: serverTimestamp(),
  });
};

export const AdminNotificationService = {
  async sendBroadcast(payload: AdminBroadcastPayload): Promise<AdminBroadcastResult> {
    const response = await fetch('/api/notifications/broadcast', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    });

    if (!response.ok) {
      const err = await response.json();
      throw new Error(err.error || 'Failed to send broadcast');
    }

    const data = await response.json();
    return {
      audience: payload.target as AdminNotificationAudience[], // Simplification for UI
      delivered: data.delivered,
    };
  },
};


