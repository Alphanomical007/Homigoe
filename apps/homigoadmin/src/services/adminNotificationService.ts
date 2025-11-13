import {
  addDoc,
  collection,
  doc,
  Firestore,
  getDocs,
  query,
  serverTimestamp,
  where,
  writeBatch,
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
const ADMIN_AUDIT_COLLECTION = 'adminNotifications';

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

const resolveAudienceUserIds = async (
  firestore: Firestore,
  targets: AdminNotificationAudience[],
): Promise<Set<string>> => {
  const lookups = targets.map((audience) =>
    getDocs(query(collection(firestore, USERS_COLLECTION), where('role', '==', audience.slice(0, -1)))),
  );

  const snapshots = await Promise.all(lookups);
  const userIds = new Set<string>();
  snapshots.forEach((snapshot) => {
    snapshot.forEach((docSnap) => {
      userIds.add(docSnap.id);
    });
  });

  return userIds;
};

const fanOutNotifications = async (
  firestore: Firestore,
  userIds: Set<string>,
  payload: AdminBroadcastPayload,
  audiences: AdminNotificationAudience[],
): Promise<void> => {
  const notifications = collection(firestore, NOTIFICATIONS_COLLECTION);
  const chunks: string[][] = [];
  let currentChunk: string[] = [];

  userIds.forEach((uid) => {
    if (currentChunk.length === 400) {
      chunks.push(currentChunk);
      currentChunk = [];
    }
    currentChunk.push(uid);
  });

  if (currentChunk.length > 0) {
    chunks.push(currentChunk);
  }

  await Promise.all(
    chunks.map(async (chunk) => {
      const batch = writeBatch(firestore);
      chunk.forEach((uid) => {
        const ref = doc(notifications);
        batch.set(ref, {
          userId: uid,
          title: payload.title,
          body: payload.body,
          metadata: payload.metadata ?? {},
          target: audiences,
          delivery: 'admin-composer',
          isRead: false,
          createdAt: serverTimestamp(),
        });
      });
      await batch.commit();
    }),
  );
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
    const userIds = await resolveAudienceUserIds(firestore, targets);

    if (userIds.size === 0) {
      return { audience: targets, delivered: 0 };
    }

    await fanOutNotifications(firestore, userIds, payload, targets);
    await logAuditRecord(firestore, userIds.size, payload, targets);

    return { audience: targets, delivered: userIds.size };
  },
};
