import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

type NotificationPrefs = {
  email: boolean;
  sms: boolean;
  push: boolean;
  digest: boolean;
};

type AdminProfile = {
  displayName: string;
  title: string;
  email: string;
  phone: string;
  location: string;
  bio: string;
  photoUrl?: string;
  availability: string;
  links: {
    website?: string;
    linkedin?: string;
    twitter?: string;
  };
  preferences: {
    notifications: NotificationPrefs;
    language: string;
    timezone: string;
    digestSchedule: 'daily' | 'weekly' | 'monthly';
  };
  lastUpdated?: string;
  updatedBy?: string;
};

const defaultProfile = (email = 'admin@homigoe.com'): AdminProfile => ({
  displayName: 'Homigoe Admin',
  title: 'Operations Lead',
  email,
  phone: '+91 98765 43210',
  location: 'Bengaluru, India',
  bio: 'Keeping the marketplace balanced between customers, providers, and delightful service experiences.',
  photoUrl: '',
  availability: 'Weekdays · 9:00 AM – 6:00 PM IST',
  links: {},
  preferences: {
    notifications: {
      email: true,
      sms: false,
      push: true,
      digest: true,
    },
    language: 'English',
    timezone: 'Asia/Kolkata',
    digestSchedule: 'daily',
  },
});

const sanitizeString = (value: unknown, fallback = ''): string => {
  if (typeof value === 'string') {
    const trimmed = value.trim();
    return trimmed.length > 0 ? trimmed : fallback;
  }
  return fallback;
};

const sanitizeBoolean = (value: unknown, fallback = false): boolean => {
  if (typeof value === 'boolean') return value;
  if (typeof value === 'string') {
    return ['true', '1', 'yes', 'on'].includes(value.toLowerCase());
  }
  return fallback;
};

export async function GET(request: NextRequest) {
  try {
    const decoded = await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const docRef = firebaseAdminDb.collection('adminProfiles').doc(decoded.uid);
    const snapshot = await docRef.get();

    if (!snapshot.exists) {
      const profile = defaultProfile(decoded.email || undefined);
      return NextResponse.json({ data: profile });
    }

    const mergedProfile = {
      ...defaultProfile(decoded.email || undefined),
      ...snapshot.data(),
    } as AdminProfile;

    return NextResponse.json({ data: mergedProfile });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[profile][GET]', error);
    return NextResponse.json({ message: 'Failed to load profile' }, { status: 500 });
  }
}

export async function PATCH(request: NextRequest) {
  try {
    const decoded = await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const docRef = firebaseAdminDb.collection('adminProfiles').doc(decoded.uid);
    const snapshot = await docRef.get();
    const current = snapshot.exists
      ? ({ ...defaultProfile(decoded.email || undefined), ...snapshot.data() } as AdminProfile)
      : defaultProfile(decoded.email || undefined);

    const payload = await request.json().catch(() => ({}));

    const nextProfile: AdminProfile = {
      ...current,
      displayName: sanitizeString(payload.displayName, current.displayName),
      title: sanitizeString(payload.title, current.title),
      email: sanitizeString(payload.email, current.email || decoded.email || ''),
      phone: sanitizeString(payload.phone, current.phone),
      location: sanitizeString(payload.location, current.location),
      bio: sanitizeString(payload.bio, current.bio),
      photoUrl: sanitizeString(payload.photoUrl, current.photoUrl ?? ''),
      availability: sanitizeString(payload.availability, current.availability),
      links: {
        website: sanitizeString(payload.links?.website, current.links?.website ?? ''),
        linkedin: sanitizeString(payload.links?.linkedin, current.links?.linkedin ?? ''),
        twitter: sanitizeString(payload.links?.twitter, current.links?.twitter ?? ''),
      },
      preferences: {
        notifications: {
          email: sanitizeBoolean(payload.preferences?.notifications?.email, current.preferences.notifications.email),
          sms: sanitizeBoolean(payload.preferences?.notifications?.sms, current.preferences.notifications.sms),
          push: sanitizeBoolean(payload.preferences?.notifications?.push, current.preferences.notifications.push),
          digest: sanitizeBoolean(payload.preferences?.notifications?.digest, current.preferences.notifications.digest),
        },
        language: sanitizeString(payload.preferences?.language, current.preferences.language),
        timezone: sanitizeString(payload.preferences?.timezone, current.preferences.timezone),
        digestSchedule: ['daily', 'weekly', 'monthly'].includes(payload.preferences?.digestSchedule)
          ? payload.preferences.digestSchedule
          : current.preferences.digestSchedule,
      },
      lastUpdated: new Date().toISOString(),
      updatedBy: decoded.uid,
    };

    await docRef.set(nextProfile, { merge: true });

    return NextResponse.json({ data: nextProfile });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[profile][PATCH]', error);
    return NextResponse.json({ message: 'Failed to update profile' }, { status: 500 });
  }
}
