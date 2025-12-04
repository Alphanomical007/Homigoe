import {
  addDoc,
  collection,
  Firestore,
  serverTimestamp,
} from 'firebase/firestore';
import { checkDemoMode, db } from '@/lib/firebase';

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

const USERS_COLLECTION = 'users';
const NOTIFICATIONS_COLLECTION = 'notifications';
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
    const targets = normalizeAudience(payload.target);

    if (targets.length === 0) {
      throw new Error('Please select at least one audience before sending a notification.');
    }

    if (checkDemoMode()) {
      console.info('[AdminNotificationService] Demo mode active. Skipping Firestore write.', {
        title: payload.title,
        audiences: targets,
      });
      return { audience: targets, delivered: 0 };
    }

    const firestore = ensureDb();

    // We only create the audit record (trigger), and let the Cloud Function handle the fan-out.
    // This prevents double notifications and offloads heavy lifting to the server.
    await logAuditRecord(firestore, 0, payload, targets);

    return { audience: targets, delivered: 0 }; // Delivered count is unknown/async now
  },
};
