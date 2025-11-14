import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { FieldValue, Timestamp } from 'firebase-admin/firestore';

interface NotificationRecord {
  userId: string;
  type: string;
  title: string;
  body: string;
  metadata?: Record<string, unknown>;
  channels?: Record<string, boolean>;
  isRead?: boolean;
  read?: boolean;
  readAt?: FirebaseFirestore.Timestamp | null;
  createdAt?: FirebaseFirestore.Timestamp | null;
}

const db = admin.firestore();
const NOTIFICATION_FEEDS_COLLECTION = 'notificationFeeds';
const NOTIFICATION_INBOX_COLLECTION = 'notificationInbox';
const FEED_ITEMS_SUBCOLLECTION = 'items';

const REGION = functions.config().app?.region ?? 'asia-south1';

const feedItemRef = (userId: string, notificationId: string) =>
  db.collection(NOTIFICATION_FEEDS_COLLECTION).doc(userId).collection(FEED_ITEMS_SUBCOLLECTION).doc(notificationId);

const inboxRef = (userId: string) => db.collection(NOTIFICATION_INBOX_COLLECTION).doc(userId);

const isUnread = (record?: NotificationRecord | null): boolean => {
  if (!record) {
    return false;
  }
  const resolvedReadFlag = record.isRead ?? record.read;
  if (resolvedReadFlag === true) {
    return false;
  }
  if (record.readAt) {
    return false;
  }
  return true;
};

const isTimestamp = (value: unknown): value is FirebaseFirestore.Timestamp =>
  Boolean(
    value &&
      typeof (value as FirebaseFirestore.Timestamp).toMillis === 'function' &&
      typeof (value as FirebaseFirestore.Timestamp).toDate === 'function',
  );

const asTimestamp = (value?: FirebaseFirestore.Timestamp | null): FirebaseFirestore.Timestamp =>
  isTimestamp(value) ? value : Timestamp.now();

const toMillis = (value?: FirebaseFirestore.Timestamp | null): number | null =>
  isTimestamp(value) ? value.toMillis() : null;

const cleanupFanOutForUser = async (
  userId: string,
  notificationId: string,
  previousRecord: NotificationRecord | null,
): Promise<void> => {
  const userFeedRef = feedItemRef(userId, notificationId);
  const userInboxRef = inboxRef(userId);

  await db.runTransaction(async (transaction) => {
    const feedQuery = db
      .collection(NOTIFICATION_FEEDS_COLLECTION)
      .doc(userId)
      .collection(FEED_ITEMS_SUBCOLLECTION)
      .orderBy('createdAt', 'desc')
      .limit(5);

    const [inboxSnapshot, feedSnapshot] = await Promise.all([
      transaction.get(userInboxRef),
      transaction.get(feedQuery),
    ]);

    const fallback = feedSnapshot.docs.find((doc) => doc.id !== notificationId);

    const currentUnread = (inboxSnapshot.data()?.unreadCount ?? 0) as number;
    const unreadDelta = isUnread(previousRecord) ? -1 : 0;
    const nextUnread = Math.max(0, currentUnread + unreadDelta);

    const update: Record<string, unknown> = {
      unreadCount: nextUnread,
      updatedAt: FieldValue.serverTimestamp(),
    };

    if (fallback) {
      update.lastNotification = {
        notificationId: fallback.id,
        title: fallback.get('title'),
        type: fallback.get('type'),
        createdAt: fallback.get('createdAt') ?? Timestamp.now(),
      };
    } else {
      update.lastNotification = null;
    }

    transaction.delete(userFeedRef);
    transaction.set(userInboxRef, update, { merge: true });
  });
};

export const fanOutNotification = functions
  .region(REGION)
  .firestore.document('notifications/{notificationId}')
  .onWrite(async (change, context) => {
    const notificationId = context.params.notificationId as string;
    const before = change.before.exists ? (change.before.data() as NotificationRecord) : null;
    const after = change.after.exists ? (change.after.data() as NotificationRecord) : null;

    const beforeUserId = before?.userId ?? null;
    const afterUserId = after?.userId ?? null;

    if (!after) {
      if (beforeUserId) {
        await cleanupFanOutForUser(beforeUserId, notificationId, before);
      }
      return;
    }

    if (!afterUserId) {
      if (beforeUserId) {
        await cleanupFanOutForUser(beforeUserId, notificationId, before);
      }
      functions.logger.warn('Skipping fanOutNotification write due to missing userId', {
        notificationId,
      });
      return;
    }

    if (beforeUserId && beforeUserId !== afterUserId) {
      await cleanupFanOutForUser(beforeUserId, notificationId, before);
    }

    const targetUserId = afterUserId;
    const targetFeedRef = feedItemRef(targetUserId, notificationId);
    const targetInboxRef = inboxRef(targetUserId);

    const createdAt = asTimestamp(after.createdAt ?? null);
    const readAt = after.readAt ?? null;
    const unreadBefore = beforeUserId === targetUserId && isUnread(before) ? 1 : 0;
    const unreadAfter = isUnread(after) ? 1 : 0;
    const notificationType = typeof after.type === 'string' && after.type.trim().length > 0 ? after.type.trim() : 'general';

    await db.runTransaction(async (transaction) => {
      const inboxSnapshot = await transaction.get(targetInboxRef);
      const inboxData = inboxSnapshot.data() ?? {};
      const currentUnread = (inboxData.unreadCount ?? 0) as number;
      const nextUnread = Math.max(0, currentUnread - unreadBefore + unreadAfter);

      const lastNotification = inboxData.lastNotification;
      const lastCreatedAtMillis = toMillis(lastNotification?.createdAt ?? null);
      const shouldReplaceLast =
        !lastNotification ||
        lastNotification.notificationId === notificationId ||
        lastCreatedAtMillis === null ||
        createdAt.toMillis() >= lastCreatedAtMillis;

      transaction.set(
        targetFeedRef,
        {
          userId: targetUserId,
          notificationId,
          type: notificationType,
          title: after.title,
          body: after.body,
          metadata: after.metadata ?? {},
          channels: after.channels ?? {},
          isRead: unreadAfter === 0,
          readAt: readAt ?? null,
          createdAt,
          updatedAt: FieldValue.serverTimestamp(),
        },
        { merge: false },
      );

      const update: Record<string, unknown> = {
        userId: targetUserId,
        unreadCount: nextUnread,
        updatedAt: FieldValue.serverTimestamp(),
      };

      if (shouldReplaceLast) {
        update.lastNotification = {
          notificationId,
          title: after.title,
          type: notificationType,
          createdAt,
        };
      }

      transaction.set(targetInboxRef, update, { merge: true });
    });
  });
