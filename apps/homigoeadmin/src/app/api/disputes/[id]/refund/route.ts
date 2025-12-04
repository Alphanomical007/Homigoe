import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

type DisputeStatus = 'Pending' | 'In Review' | 'Resolved' | 'Refund Issued';

interface RefundPayload {
  amount?: number;
  notes?: string;
}

const callRefundFunction = async (payload: { disputeId: string; amount: number; notes?: string }) => {
  const functionUrl = process.env.REFUND_FUNCTION_URL;

  if (!functionUrl) {
    return;
  }

  try {
    await fetch(functionUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
  } catch (error) {
    console.error('[disputes][refund][function]', error);
  }
};

type RouteContext = { params: Promise<{ id: string }> };

export async function POST(request: NextRequest, context: RouteContext) {
  const { id: disputeId } = await context.params;

  if (!disputeId) {
    return NextResponse.json({ message: 'Missing dispute identifier' }, { status: 400 });
  }

  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const payload = (await request.json()) as RefundPayload;

    if (typeof payload.amount !== 'number' || Number.isNaN(payload.amount) || payload.amount <= 0) {
      return NextResponse.json({ message: 'A positive refund amount is required' }, { status: 400 });
    }

    const updateData: Record<string, unknown> = {
      status: 'Refund Issued' as DisputeStatus,
      refundAmount: payload.amount,
      refundNotes: payload.notes ?? null,
      refundIssuedAt: new Date(),
      updatedAt: new Date(),
    };

    await firebaseAdminDb.collection('disputes').doc(disputeId).set(updateData, { merge: true });

    await firebaseAdminDb.collection('refundRequests').add({
      disputeId,
      amount: payload.amount,
      notes: payload.notes ?? null,
      createdAt: new Date(),
      status: 'queued',
    });

    await callRefundFunction({ disputeId, amount: payload.amount, notes: payload.notes });

    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[disputes][refund][POST]', error);
    return NextResponse.json({ message: 'Failed to issue refund' }, { status: 500 });
  }
}
