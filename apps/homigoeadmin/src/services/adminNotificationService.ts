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


