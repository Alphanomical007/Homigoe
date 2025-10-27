import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

type DisputeStatus = 'Pending' | 'In Review' | 'Resolved' | 'Refund Issued';

interface PatchPayload {
  status?: DisputeStatus;
  resolutionNotes?: string;
}

type RouteContext = { params: Promise<{ id: string }> };

export async function PATCH(request: NextRequest, context: RouteContext) {
  const { id: disputeId } = await context.params;

  if (!disputeId) {
    return NextResponse.json({ message: 'Missing dispute identifier' }, { status: 400 });
  }

  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const payload = (await request.json()) as PatchPayload;

    if (!payload.status) {
      return NextResponse.json({ message: 'Status is required' }, { status: 400 });
    }

    const allowedStatuses: DisputeStatus[] = ['Pending', 'In Review', 'Resolved', 'Refund Issued'];
    if (!allowedStatuses.includes(payload.status)) {
      return NextResponse.json({ message: 'Invalid dispute status supplied' }, { status: 400 });
    }

    const updateData: Record<string, unknown> = {
      status: payload.status,
      updatedAt: new Date(),
    };

    if (typeof payload.resolutionNotes === 'string') {
      updateData.resolutionNotes = payload.resolutionNotes;
    }

    await firebaseAdminDb.collection('disputes').doc(disputeId).set(updateData, { merge: true });

    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[disputes][PATCH]', error);
    return NextResponse.json({ message: 'Failed to update dispute' }, { status: 500 });
  }
}
