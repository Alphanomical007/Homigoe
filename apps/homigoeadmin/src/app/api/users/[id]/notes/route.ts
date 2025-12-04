import { NextRequest, NextResponse } from 'next/server';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

interface NotePayload {
    note: string;
}

type RouteContext = { params: Promise<{ id: string }> };

export async function POST(request: NextRequest, context: RouteContext) {
    try {
        const userRecord = await requireAdminAuth(request);

        if (!isFirebaseAdminReady || !firebaseAdminDb) {
            throw new AdminAuthError('Firestore is not available', 503);
        }

        const { id } = await context.params;
        const body = (await request.json()) as NotePayload;

        if (!body.note || typeof body.note !== 'string' || !body.note.trim()) {
            return NextResponse.json({ message: 'Note content is required' }, { status: 400 });
        }

        const noteData = {
            note: body.note.trim(),
            adminId: userRecord.uid,
            adminName: userRecord.email || 'Admin', // Fallback if name is not available
            timestamp: Timestamp.now(),
        };

        await firebaseAdminDb
            .collection('users')
            .doc(id)
            .collection('adminNotes')
            .add(noteData);

        return NextResponse.json({ success: true });
    } catch (error) {
        if (error instanceof AdminAuthError) {
            return NextResponse.json({ message: error.message }, { status: error.status });
        }

        console.error('[users][notes][POST]', error);
        return NextResponse.json({ message: 'Failed to add note' }, { status: 500 });
    }
}

export async function GET(request: NextRequest, context: RouteContext) {
    try {
        await requireAdminAuth(request);

        if (!isFirebaseAdminReady || !firebaseAdminDb) {
            throw new AdminAuthError('Firestore is not available', 503);
        }

        const { id } = await context.params;

        const snapshot = await firebaseAdminDb
            .collection('users')
            .doc(id)
            .collection('adminNotes')
            .orderBy('timestamp', 'desc')
            .get();

        const notes = snapshot.docs.map(doc => ({
            id: doc.id,
            ...doc.data(),
            timestamp: doc.data().timestamp?.toDate().toISOString() || new Date().toISOString(),
        }));

        return NextResponse.json({ data: notes });
    } catch (error) {
        if (error instanceof AdminAuthError) {
            return NextResponse.json({ message: error.message }, { status: error.status });
        }

        console.error('[users][notes][GET]', error);
        return NextResponse.json({ message: 'Failed to fetch notes' }, { status: 500 });
    }
}
