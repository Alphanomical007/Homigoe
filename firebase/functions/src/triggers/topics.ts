import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';


const messaging = admin.messaging();

// --- Helpers ---

/**
 * Sanitizes a string for use as an FCM topic.
 * Topics must match the pattern [a-zA-Z0-9-_.~%]+
 */
function sanitizeTopic(input: string): string {
    return input
        .toLowerCase()
        .replace(/[^a-z0-9-_.~%]/g, '_');
}

/**
 * Subscribes tokens to a list of topics.
 */
async function subscribeToTopics(tokens: string[], topics: string[]) {
    if (!tokens.length || !topics.length) return;

    // subscribeToTopic accepts max 1000 tokens. We assume < 1000 for a single user.
    const promises = topics.map(topic =>
        messaging.subscribeToTopic(tokens, topic)
            .catch(err => console.error(`Error subscribing to ${topic}:`, err))
    );
    await Promise.all(promises);
}

// --- Triggers ---

/**
 * Manages topic subscriptions for Users.
 * Subscribes to: role_customer, geo_{city}
 */
export const manageTopicsOnUserUpdate = functions.firestore
    .document('users/{userId}')
    .onWrite(async (change, context) => {
        const afterData = change.after.exists ? change.after.data() : null;

        if (!afterData || !afterData.fcmTokens || afterData.fcmTokens.length === 0) {
            return;
        }

        const tokens = afterData.fcmTokens as string[];
        const topics: string[] = ['role_customer'];

        // Geo Topic
        if (afterData.address && afterData.address.city) {
            topics.push(`geo_${sanitizeTopic(afterData.address.city)}`);
        }

        // We only subscribe on new/update. Unsubscribing logic is complex and expensive to sync perfectly.
        // For now, we rely on the fact that 'subscribe' is idempotent.
        await subscribeToTopics(tokens, topics);
    });

/**
 * Manages topic subscriptions for Providers.
 * Subscribes to: role_provider, geo_{city}, service_{serviceId}
 */
export const manageTopicsOnProviderUpdate = functions.firestore
    .document('providers/{userId}')
    .onWrite(async (change, context) => {
        const afterData = change.after.exists ? change.after.data() : null;

        if (!afterData || !afterData.fcmTokens || afterData.fcmTokens.length === 0) {
            return;
        }

        const tokens = afterData.fcmTokens as string[];
        const topics: string[] = ['role_provider'];

        // Geo Topic
        if (afterData.address && afterData.address.city) {
            topics.push(`geo_${sanitizeTopic(afterData.address.city)}`);
        } else if (afterData.city) {
            topics.push(`geo_${sanitizeTopic(afterData.city)}`);
        }

        // Service Topics
        if (afterData.servicesOffered && Array.isArray(afterData.servicesOffered)) {
            afterData.servicesOffered.forEach((s: any) => {
                // s can be string ID or object
                const sId = typeof s === 'string' ? s : s.serviceId;
                if (sId) {
                    topics.push(`service_${sanitizeTopic(sId)}`);
                }
            });
        }

        await subscribeToTopics(tokens, topics);
    });
