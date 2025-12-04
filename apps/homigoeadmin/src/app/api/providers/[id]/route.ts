import { NextRequest, NextResponse } from 'next/server';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { requireAdminAuth, AdminAuthError } from '@/lib/adminAuth';

interface RouteContext {
  params: Promise<{ id: string }>;
}

interface UpdateProviderPayload {
  status?: 'Pending Approval' | 'Active' | 'Rejected' | 'Suspended';
  notes?: string;
  rejectionReason?: string;
  rejectionDetails?: string;
}

export async function PATCH(request: NextRequest, context: RouteContext) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const { id } = await context.params;
    const body = (await request.json()) as UpdateProviderPayload;

    if (!body.status) {
      return NextResponse.json({ message: 'Status is required' }, { status: 400 });
    }

    const updateData: Record<string, unknown> = {
      status: body.status,
      updatedAt: Timestamp.now(),
    };

    if (body.status === 'Active') {
      if (body.notes) {
        updateData.adminNotes = body.notes;
      }
      // Clear rejection info if activating
      updateData.rejectionReason = null;
      updateData.rejectionDetails = null;
    } else if (body.status === 'Rejected') {
      if (body.rejectionReason) updateData.rejectionReason = body.rejectionReason;
      if (body.rejectionDetails) updateData.rejectionDetails = body.rejectionDetails;
    }

    await firebaseAdminDb.collection('providers').doc(id).update(updateData);



    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[providers][PATCH]', error);
    return NextResponse.json({ message: 'Failed to update provider' }, { status: 500 });
  }
}
