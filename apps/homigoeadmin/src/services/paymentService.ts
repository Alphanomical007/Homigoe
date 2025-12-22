import {
  addDoc,
  collection,
  doc,
  getDoc,
  getDocs,
  increment,
  limit,
  orderBy,
  query,
  serverTimestamp,
  updateDoc,
} from 'firebase/firestore';

import { auth, db } from '@/lib/firebase';

export type PayoutRequestStatus = 'pending' | 'approved' | 'rejected' | 'processing' | 'completed' | string;

export interface PayoutAccount {
  id?: string;
  type?: 'bank' | 'upi' | string;
  bankName?: string | null;
  accountHolderName?: string | null;
  accountLast4?: string | null;
  ifsc?: string | null;
  upiId?: string | null;
}

export interface PayoutRequest {
  id: string;
  providerId: string;
  amount: number;
  currency: string;
  status: PayoutRequestStatus;
  createdAt?: Date;
  processedAt?: Date | null;
  payoutReference?: string | null;
  notes?: string | null;
  payoutMethod?: string | null;
  payoutAccountId?: string | null;
  payoutAccount?: PayoutAccount | null;
}

function toDateSafe(value: unknown): Date | undefined {
  if (!value) return undefined;
  // Firestore Timestamp shape
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const anyVal = value as any;
  if (typeof anyVal?.toDate === 'function') return anyVal.toDate();
  if (value instanceof Date) return value;
  return undefined;
}

function toNumber(value: unknown, fallback = 0): number {
  if (typeof value === 'number' && Number.isFinite(value)) return value;
  if (typeof value === 'string') {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  }
  return fallback;
}

export const PaymentService = {
  async listPayoutRequests(max = 50): Promise<PayoutRequest[]> {
    if (!db) return [];

    const q = query(
      collection(db, 'provider_payout_requests'),
      orderBy('createdAt', 'desc'),
      limit(max),
    );

    const snapshot = await getDocs(q);

    return snapshot.docs.map((d) => {
      const data = d.data();
      return {
        id: d.id,
        providerId: (data.providerId as string) || '',
        amount: toNumber(data.amount),
        currency: ((data.currency as string) || 'INR').toUpperCase(),
        status: (data.status as string) || 'pending',
        createdAt: toDateSafe(data.createdAt),
        processedAt: toDateSafe(data.processedAt) ?? null,
        payoutReference: (data.payoutReference as string) ?? null,
        notes: (data.notes as string) ?? null,
        payoutMethod: (data.payoutMethod as string) ?? null,
        payoutAccountId: (data.payoutAccountId as string) ?? null,
        payoutAccount: (data.payoutAccount as PayoutAccount) ?? null,
      };
    });
  },

  async approvePayoutRequest(requestId: string): Promise<void> {
    if (!db) throw new Error('Firestore is not initialized');
    if (!auth?.currentUser) throw new Error('User is not authenticated');

    const reqRef = doc(db, 'provider_payout_requests', requestId);
    const snapshot = await getDoc(reqRef);
    if (!snapshot.exists()) throw new Error('Payout request not found');

    const data = snapshot.data();
    const providerId = (data.providerId as string) || '';
    const amount = toNumber(data.amount);
    const currency = ((data.currency as string) || 'INR').toUpperCase();
    const payoutMethod = (data.payoutMethod as string) || 'bank_transfer';

    if (!providerId) throw new Error('Missing providerId');
    if (amount <= 0) throw new Error('Invalid payout amount');

    const payoutReference = `ADM_PAYOUT_${providerId.substring(0, 6)}_${Date.now()}`;

    await updateDoc(reqRef, {
      status: 'approved',
      processedAt: serverTimestamp(),
      payoutReference,
      processedBy: auth.currentUser.uid,
    });

    // Create a withdrawal history entry
    await addDoc(collection(db, 'withdrawals'), {
      providerId,
      amount,
      currency,
      status: 'completed',
      requestDate: data.createdAt ?? serverTimestamp(),
      processedDate: serverTimestamp(),
      transactionId: payoutReference,
      notes: 'Approved by admin',
      paymentMethod: payoutMethod,
      createdAt: serverTimestamp(),
    });

    // Update provider_earnings aggregates (best-effort)
    try {
      const earningsRef = doc(db, 'provider_earnings', providerId);
      await updateDoc(earningsRef, {
        pendingAmount: increment(-amount),
        withdrawnAmount: increment(amount),
        lastUpdated: serverTimestamp(),
      });
    } catch {
      // Ignore if doc doesn't exist or rules block it; payout request itself still updates.
    }

    // Provider in-app notification
    await addDoc(collection(db, 'notifications'), {
      userId: providerId,
      type: 'payout_update',
      title: 'Withdrawal approved',
      body: `Your withdrawal of ${currency} ${amount} has been approved.`,
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
      isRead: false,
      readAt: null,
      metadata: { deepLink: 'provider://payouts', providerId, payoutReference },
      channels: { inApp: true, push: false },
    });
  },

  async rejectPayoutRequest(requestId: string, reason: string): Promise<void> {
    if (!db) throw new Error('Firestore is not initialized');
    if (!auth?.currentUser) throw new Error('User is not authenticated');

    const reqRef = doc(db, 'provider_payout_requests', requestId);
    const snapshot = await getDoc(reqRef);
    if (!snapshot.exists()) throw new Error('Payout request not found');

    const data = snapshot.data();
    const providerId = (data.providerId as string) || '';
    const amount = toNumber(data.amount);
    const currency = ((data.currency as string) || 'INR').toUpperCase();

    await updateDoc(reqRef, {
      status: 'rejected',
      processedAt: serverTimestamp(),
      processedBy: auth.currentUser.uid,
      rejectionReason: reason,
    });

    if (providerId) {
      await addDoc(collection(db, 'notifications'), {
        userId: providerId,
        type: 'payout_update',
        title: 'Withdrawal rejected',
        body: reason?.trim()
          ? `Your withdrawal of ${currency} ${amount} was rejected: ${reason}`
          : `Your withdrawal of ${currency} ${amount} was rejected.`,
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
        isRead: false,
        readAt: null,
        metadata: { deepLink: 'provider://payouts', providerId },
        channels: { inApp: true, push: false },
      });
    }
  },
};
