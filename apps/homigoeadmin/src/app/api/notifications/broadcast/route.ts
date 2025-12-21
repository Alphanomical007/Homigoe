
import { NextResponse } from 'next/server';
import { adminMessaging, adminDb } from '@/lib/firebase-admin';
import { AdminBroadcastPayload, AdminNotificationAudience } from '@/services/adminNotificationService';
import { Timestamp } from 'firebase-admin/firestore';

export async function POST(request: Request) {
    try {
        const payload: AdminBroadcastPayload = await request.json();
        const { title, body, target, metadata } = payload;

        if (!title || !body || !target) {
            return NextResponse.json({ error: 'Missing required fields' }, { status: 400 });
        }

        const audiences = Array.isArray(target) ? target : [target];
        const normalizedAudiences: string[] = [];

        // Normalize topics
        if (audiences.includes('all')) {
            normalizedAudiences.push('customers', 'providers');
        } else {
            if (audiences.includes('customers')) normalizedAudiences.push('customers');
            if (audiences.includes('providers')) normalizedAudiences.push('providers');
        }

        const results = [];
        let successCount = 0;

        // Send to each topic
        for (const topic of normalizedAudiences) {
            const message = {
                notification: {
                    title,
                    body,
                },
                data: {
                    ...metadata as Record<string, string>,
                    click_action: 'FLUTTER_NOTIFICATION_CLICK',
                },
                topic: topic,
            };

            try {
                const response = await adminMessaging.send(message);
                results.push({ topic, messageId: response, status: 'success' });
                successCount++;
                console.log(`Successfully sent message to topic: ${topic}`, response);
            } catch (error) {
                console.error(`Error sending message to topic: ${topic}`, error);
                results.push({ topic, error: (error as Error).message, status: 'error' });
            }
        }

        // Audit Log in Firestore
        await adminDb.collection('admin_notifications').add({
            title,
            body,
            target: normalizedAudiences,
            metadata: metadata || {},
            results,
            delivered: successCount, // Approximate (topics don't give count immediately)
            createdAt: Timestamp.now(),
        });

        return NextResponse.json({
            success: true,
            results,
            delivered: successCount
        });

    } catch (error) {
        console.error('Broadcast API Error:', error);
        return NextResponse.json({ error: 'Internal Server Error' }, { status: 500 });
    }
}
