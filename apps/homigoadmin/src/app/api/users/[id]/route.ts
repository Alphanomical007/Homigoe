import { NextRequest, NextResponse } from 'next/server';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

interface UpdatePayload {
  isActive?: boolean;
  name?: string;
  phone?: string;
  address?: string;
  email?: string;
}

type RouteContext = { params: Promise<{ id: string }> };

export async function PATCH(request: NextRequest, context: RouteContext) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

  const { id } = await context.params;
    const body = (await request.json()) as UpdatePayload;

    if (!Object.keys(body).length) {
      return NextResponse.json({ message: 'No fields provided for update' }, { status: 400 });
    }

    const updateData: Record<string, unknown> = { updatedAt: Timestamp.now() };

    if (typeof body.isActive === 'boolean') {
      updateData.isActive = body.isActive;
    }

    if (typeof body.name === 'string') {
      updateData.name = body.name.trim();
    }

    if (typeof body.phone === 'string') {
      updateData.phone = body.phone.trim();
    }

    if (typeof body.address === 'string') {
      updateData.address = body.address.trim();
    }

    if (typeof body.email === 'string') {
      updateData.email = body.email.trim().toLowerCase();
    }

    await firebaseAdminDb.collection('users').doc(id).update(updateData);

    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[users][PATCH]', error);
    return NextResponse.json({ message: 'Failed to update user' }, { status: 500 });
  }
}
