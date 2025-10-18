import { NextRequest, NextResponse } from 'next/server';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

interface UpdatePayload {
  isActive?: boolean;
}

export async function PATCH(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const { id: userId } = await params;
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const body = (await request.json()) as UpdatePayload;

    if (typeof body.isActive !== 'boolean') {
      return NextResponse.json({ message: 'isActive flag is required' }, { status: 400 });
    }

    await firebaseAdminDb
      .collection('users')
      .doc(userId)
      .update({
        isActive: body.isActive,
        updatedAt: Timestamp.now(),
      });

    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[users][PATCH]', error);
    return NextResponse.json({ message: 'Failed to update user' }, { status: 500 });
  }
}
