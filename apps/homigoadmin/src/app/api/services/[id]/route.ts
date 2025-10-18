import { NextRequest, NextResponse } from 'next/server';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

interface UpdatePayload {
  name?: string;
  description?: string;
  basePrice?: number;
  icon?: string;
  isActive?: boolean;
  category?: string;
}

export async function PATCH(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const { id: serviceId } = await params;
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const body = (await request.json()) as UpdatePayload;

    if (!Object.keys(body).length) {
      return NextResponse.json({ message: 'No fields provided for update' }, { status: 400 });
    }

    const updateData: Record<string, unknown> = { updatedAt: Timestamp.now() };

    if (typeof body.name === 'string') updateData.name = body.name;
    if (typeof body.description === 'string') updateData.description = body.description;
    if (typeof body.basePrice === 'number') updateData.basePrice = body.basePrice;
    if (typeof body.icon === 'string') updateData.icon = body.icon;
    if (typeof body.category === 'string') updateData.category = body.category;
    if (typeof body.isActive === 'boolean') updateData.isActive = body.isActive;

    await firebaseAdminDb.collection('services').doc(serviceId).update(updateData);

    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[services][PATCH]', error);
    return NextResponse.json({ message: 'Failed to update service' }, { status: 500 });
  }
}

export async function DELETE(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const { id: serviceId } = await params;
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    await firebaseAdminDb.collection('services').doc(serviceId).delete();

    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[services][DELETE]', error);
    return NextResponse.json({ message: 'Failed to delete service' }, { status: 500 });
  }
}
