import { NextRequest, NextResponse } from 'next/server';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

type ProviderStatus = 'Pending Approval' | 'Active' | 'Rejected' | 'Suspended';

interface UpdatePayload {
  status?: ProviderStatus;
}

const isValidStatus = (status: unknown): status is ProviderStatus =>
  status === 'Pending Approval' || status === 'Active' || status === 'Rejected' || status === 'Suspended';

export async function PATCH(request: NextRequest, { params }: { params: { id: string } }) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const { id } = params;
    const body = (await request.json()) as UpdatePayload;

    if (!isValidStatus(body.status)) {
      return NextResponse.json({ message: 'Invalid provider status' }, { status: 400 });
    }

    await firebaseAdminDb
      .collection('providers')
      .doc(id)
      .update({
        status: body.status,
        updatedAt: Timestamp.now(),
      });

    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[providers][PATCH]', error);
    return NextResponse.json({ message: 'Failed to update provider' }, { status: 500 });
  }
}
