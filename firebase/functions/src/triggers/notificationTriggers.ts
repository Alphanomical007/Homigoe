import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

interface NotificationData {
    userId: string;
    title: string;
    body: string;
    targetCollection?: string; // 'users' or 'providers'
    data?: Record<string, string>;
}

export const sendPushNotification = functions
    .region('asia-south1')
    .firestore.document('notifications/{notificationId}')
    .onCreate(async (snapshot, context) => {
        const notification = snapshot.data() as NotificationData;
        const { userId, title, body, data, targetCollection } = notification;

        if (!userId || !title || !body) {
            console.log('Invalid notification data', notification);
            return;
        }

        // Determine which collection to look for tokens in
        // Default to 'users' if not specified, or fallback logic
        const collectionName = targetCollection || 'users';

        try {
            const userDoc = await admin.firestore().collection(collectionName).doc(userId).get();
            const userData = userDoc.data();

            if (!userData) {
                console.log(`User/Provider not found in ${collectionName}: ${userId}`);
                return;
            }

            const fcmTokens = userData.fcmTokens as string[];

            if (!fcmTokens || fcmTokens.length === 0) {
                console.log(`No FCM tokens for ${collectionName}: ${userId}`);
                return;
            }

            const message: admin.messaging.MulticastMessage = {
                tokens: fcmTokens,
                notification: {
                    title,
                    body,
                },
                data: data || {},
                android: {
                    priority: 'high',
                    notification: {
                        clickAction: 'FLUTTER_NOTIFICATION_CLICK',
                    }
                },
                apns: {
                    payload: {
                        aps: {
                            sound: 'default',
                            contentAvailable: true,
                        }
                    }
                }
            };

            // Use sendEachForMulticast for better reliability with HTTP/2
            const response = await admin.messaging().sendEachForMulticast(message);

            if (response.failureCount > 0) {
                const failedTokens: string[] = [];
                response.responses.forEach((resp, idx) => {
                    if (!resp.success) {
                        failedTokens.push(fcmTokens[idx]);
                    }
                });

                if (failedTokens.length > 0) {
                    console.log(`Removing ${failedTokens.length} invalid tokens`);
                    await admin.firestore().collection(collectionName).doc(userId).update({
                        fcmTokens: admin.firestore.FieldValue.arrayRemove(...failedTokens)
                    });
                }
            }

            console.log(`Successfully sent message to ${response.successCount} devices`);

        } catch (error) {
            console.error('Error sending push notification:', error);
        }
    });
