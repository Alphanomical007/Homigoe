import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const messaging = admin.messaging();

interface BroadcastRequest {
    topic: string;
    title: string;
    body: string;
    data?: Record<string, string>;
}

/**
 * Sends a broadcast notification to a specific FCM topic.
 * Callable by Admins only.
 */
export const sendAdminBroadcast = functions.https.onCall(async (data: BroadcastRequest, context) => {
    // 1. Auth Check
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'User must be logged in.');
    }

    // Strict Admin Role Check
    const token = context.auth.token;
    if (token.admin !== true && token.role !== 'admin' && token.email !== 'admin@homigoe.com') {
        throw new functions.https.HttpsError('permission-denied', 'Admin privileges required.');
    }

    const { topic, title, body, data: msgData } = data;

    if (!topic || !title || !body) {
        throw new functions.https.HttpsError('invalid-argument', 'Missing topic, title, or body.');
    }

    console.log(`Sending broadcast to topic: ${topic}`);

    try {
        const message: admin.messaging.Message = {
            topic: topic,
            notification: {
                title,
                body,
            },
            data: msgData || {},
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

        const response = await messaging.send(message);
        console.log('Successfully sent broadcast:', response);
        return { success: true, messageId: response };

    } catch (error) {
        console.error('Error sending broadcast:', error);
        throw new functions.https.HttpsError('internal', 'Failed to send broadcast.');
    }
});
