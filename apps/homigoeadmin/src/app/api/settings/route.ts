import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

export interface SystemSettings {
    company: {
        name: string;
        email: string;
        phone: string;
        address: string;
        businessHours: string;
    };
    platform: {
        serviceCommission: number;
        minBookingAmount: number;
        cancellationCharge: number;
        maxServiceRadius: number;
    };
    notifications: {
        email: boolean;
        sms: boolean;
        push: boolean;
        bookingAlerts: boolean;
    };
    security: {
        twoFactorAuth: boolean;
        sessionTimeout: number;
    };
    localization: {
        language: string;
        timeZone: string;
        currency: string;
        dateFormat: string;
    };
    updatedAt?: string;
    updatedBy?: string;
}

const defaultSettings: SystemSettings = {
    company: {
        name: 'Homigoe Services',
        email: 'admin@homigoe.com',
        phone: '+91 98765 43210',
        address: 'Bangalore, Karnataka, India',
        businessHours: '9:00 AM - 9:00 PM',
    },
    platform: {
        serviceCommission: 15,
        minBookingAmount: 100,
        cancellationCharge: 10,
        maxServiceRadius: 25,
    },
    notifications: {
        email: true,
        sms: true,
        push: true,
        bookingAlerts: true,
    },
    security: {
        twoFactorAuth: false,
        sessionTimeout: 30,
    },
    localization: {
        language: 'English',
        timeZone: 'IST',
        currency: 'INR',
        dateFormat: 'DD/MM/YYYY',
    },
};

export async function GET(request: NextRequest) {
    try {
        await requireAdminAuth(request);

        if (!isFirebaseAdminReady || !firebaseAdminDb) {
            throw new AdminAuthError('Firestore is not available', 503);
        }

        const doc = await firebaseAdminDb.collection('systemSettings').doc('config').get();

        if (!doc.exists) {
            return NextResponse.json(defaultSettings);
        }

        return NextResponse.json({ ...defaultSettings, ...doc.data() });
    } catch (error) {
        if (error instanceof AdminAuthError) {
            return NextResponse.json({ message: error.message }, { status: error.status });
        }

        console.error('[settings][GET]', error);
        return NextResponse.json({ message: 'Failed to load settings' }, { status: 500 });
    }
}

export async function PATCH(request: NextRequest) {
    try {
        const userRecord = await requireAdminAuth(request);

        if (!isFirebaseAdminReady || !firebaseAdminDb) {
            throw new AdminAuthError('Firestore is not available', 503);
        }

        const body = await request.json();

        // Basic validation could go here, but for now we'll trust the admin input structure matches partially
        // We do a deep merge with defaults to ensure structure

        const updatedSettings = {
            ...body,
            updatedAt: new Date().toISOString(),
            updatedBy: userRecord.uid,
        };

        await firebaseAdminDb.collection('systemSettings').doc('config').set(updatedSettings, { merge: true });

        return NextResponse.json({ success: true, data: updatedSettings });
    } catch (error) {
        if (error instanceof AdminAuthError) {
            return NextResponse.json({ message: error.message }, { status: error.status });
        }

        console.error('[settings][PATCH]', error);
        return NextResponse.json({ message: 'Failed to update settings' }, { status: 500 });
    }
}
