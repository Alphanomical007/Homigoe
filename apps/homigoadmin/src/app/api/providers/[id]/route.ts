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

type RouteContext = { params: Promise<{ id: string }> };

export async function PATCH(request: NextRequest, context: RouteContext) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

  const { id } = await context.params;
    const body = (await request.json()) as UpdatePayload;

    // Validate status if provided
    if (body.status && !isValidStatus(body.status)) {
      return NextResponse.json({ message: 'Invalid provider status' }, { status: 400 });
    }

    // Update provider with any provided fields
    const updateData: any = {
      ...body,
      updatedAt: Timestamp.now(),
    };

    await firebaseAdminDb
      .collection('providers')
      .doc(id)
      .update(updateData);

    console.log(`✅ Updated provider ${id}:`, updateData);

    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[providers][PATCH]', error);
    return NextResponse.json({ message: 'Failed to update provider' }, { status: 500 });
  }
}
