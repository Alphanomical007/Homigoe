import { NextRequest, NextResponse } from 'next/server';
import type { QueryDocumentSnapshot } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';
import { isValidSortField } from '@/lib/firestoreQueries';

interface UserRecord {
  id: string;
  name: string;
  email: string;
  signupDate: string;
  isActive: boolean;
  phone?: string;
  address?: string;
}

const DEFAULT_SORT_FIELD = 'signupDate';
const DEFAULT_SORT_ORDER: 'asc' | 'desc' = 'desc';
const DEFAULT_PAGE_SIZE = 20;

const hasToDate = (value: unknown): value is { toDate: () => Date } =>
  typeof value === 'object' && value !== null && typeof (value as { toDate?: unknown }).toDate === 'function';

const toIsoString = (value: unknown): string => {
  if (hasToDate(value)) {
    return value.toDate().toISOString();
  }

  if (value instanceof Date) {
    return value.toISOString();
  }

  if (typeof value === 'number') {
    return new Date(value).toISOString();
  }

  if (typeof value === 'string') {
    const parsed = new Date(value);
    return Number.isNaN(parsed.getTime()) ? new Date().toISOString() : parsed.toISOString();
  }

  return new Date().toISOString();
};

const normaliseString = (value?: string): string => (value ?? '').toLowerCase();

const toTrimmedString = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');

const resolveName = (data: Record<string, unknown>): string => {
  const directName = toTrimmedString(data.name);
  if (directName) {
    return directName;
  }

  const displayName = toTrimmedString(data.displayName);
  if (displayName) {
    return displayName;
  }

  const profile = data.profile as Record<string, unknown> | undefined;
  if (profile && typeof profile === 'object' && profile !== null) {
    const firstName = toTrimmedString((profile as Record<string, unknown>).firstName);
    const lastName = toTrimmedString((profile as Record<string, unknown>).lastName);
    const combined = [firstName, lastName].filter(Boolean).join(' ').trim();
    if (combined) {
      return combined;
    }
  }

  return '';
};

const resolveEmail = (data: Record<string, unknown>): string => {
  const directEmail = toTrimmedString(data.email);
  if (directEmail) {
    return directEmail;
  }

  const profile = data.profile as Record<string, unknown> | undefined;
  if (profile && typeof profile === 'object' && profile !== null) {
    const profileEmail = toTrimmedString((profile as Record<string, unknown>).email);
    if (profileEmail) {
      return profileEmail;
    }
  }

  return '';
};

const resolvePhone = (data: Record<string, unknown>): string | undefined => {
  const candidates = [data.phone, data.phoneNumber];
  const profile = data.profile as Record<string, unknown> | undefined;

  if (profile && typeof profile === 'object' && profile !== null) {
    candidates.push((profile as Record<string, unknown>).phone);
    candidates.push((profile as Record<string, unknown>).phoneNumber);
  }

  for (const candidate of candidates) {
    const phone = toTrimmedString(candidate);
    if (phone) {
      return phone;
    }
  }

  return undefined;
};

const resolveAddress = (data: Record<string, unknown>): string | undefined => {
  const topLevelAddress = data.address;
  if (typeof topLevelAddress === 'string' && topLevelAddress.trim()) {
    return topLevelAddress.trim();
  }

  const profile = data.profile as Record<string, unknown> | undefined;
  const profileAddress =
    profile && typeof profile === 'object' && profile !== null ? (profile as Record<string, unknown>).address : undefined;

  const addressSource =
    typeof topLevelAddress === 'object' && topLevelAddress !== null
      ? (topLevelAddress as Record<string, unknown>)
      : (profileAddress as Record<string, unknown> | undefined);

  if (!addressSource || typeof addressSource !== 'object') {
    return undefined;
  }

  const parts = ['street', 'city', 'state', 'zipCode', 'country']
    .map((key) => toTrimmedString(addressSource[key]))
    .filter(Boolean);

  return parts.length ? parts.join(', ') : undefined;
};

const resolveSignupDate = (data: Record<string, unknown>, doc: QueryDocumentSnapshot): string => {
  const source = data.signupDate ?? data.createdAt ?? doc.createTime ?? doc.updateTime ?? new Date();
  return toIsoString(source);
};

export async function GET(request: NextRequest) {
  try {
    await requireAdminAuth(request);

    const { searchParams } = new URL(request.url);
    const page = parseInt(searchParams.get('page') ?? '0', 10);
    const pageSize = parseInt(searchParams.get('pageSize') ?? `${DEFAULT_PAGE_SIZE}`, 10);
    const sortField = searchParams.get('sort') ?? DEFAULT_SORT_FIELD;
    const sortOrder = (searchParams.get('order') as 'asc' | 'desc') ?? DEFAULT_SORT_ORDER;
    const search = normaliseString(searchParams.get('search') ?? '');

    if (!isFirebaseAdminReady) {
      return NextResponse.json({ message: 'Firebase not initialized' }, { status: 503 });
    }

    if (!firebaseAdminDb) {
      return NextResponse.json({ message: 'Firestore not available' }, { status: 503 });
    }

    if (!isValidSortField('users', sortField)) {
      return NextResponse.json({ message: `Invalid sort field: ${sortField}` }, { status: 400 });
    }

    // Fetch only customers from the unified users collection
    const snapshot = await firebaseAdminDb
      .collection('users')
      .where('role', '==', 'customer')
      .get();
    
    // Map documents to UserRecord format
    let users: UserRecord[] = snapshot.docs.map((doc) => {
      const data = doc.data();
      return {
        id: doc.id,
        name: resolveName(data),
        email: resolveEmail(data),
        signupDate: resolveSignupDate(data, doc),
        isActive: Boolean(data.isActive !== false),
        phone: resolvePhone(data),
        address: resolveAddress(data),
      };
    });

    // Apply search filter
    if (search) {
      users = users.filter((user) =>
        [user.name, user.email, user.phone, user.address]
          .filter(Boolean)
          .some((value) => normaliseString(String(value)).includes(search)),
      );
    }

    // Sort in memory
    users.sort((a, b) => {
      let comparison = 0;
      
      switch (sortField) {
        case 'name':
          comparison = normaliseString(a.name).localeCompare(normaliseString(b.name));
          break;
        case 'email':
          comparison = normaliseString(a.email).localeCompare(normaliseString(b.email));
          break;
        case 'signupDate':
          comparison = new Date(a.signupDate).getTime() - new Date(b.signupDate).getTime();
          break;
        case 'isActive':
          comparison = Number(a.isActive) - Number(b.isActive);
          break;
        default:
          comparison = 0;
      }
      
      return sortOrder === 'asc' ? comparison : -comparison;
    });

    // Calculate total and get page
    const total = users.length;
    const startIndex = page * pageSize;
    const paginatedUsers = users.slice(startIndex, startIndex + pageSize);

    return NextResponse.json({
      data: paginatedUsers,
      total,
      page,
      pageSize,
      totalPages: Math.ceil(total / pageSize),
      _metadata: {
        totalRead: snapshot.docs.length,
        filteredCount: total,
        roleFilter: 'customer',
      }
    });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[users][GET]', error);
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    return NextResponse.json({ message: `Failed to load users: ${errorMessage}` }, { status: 500 });
  }
}
