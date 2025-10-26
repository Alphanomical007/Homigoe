import { NextRequest, NextResponse } from 'next/server';
import type { QueryDocumentSnapshot } from 'firebase-admin/firestore';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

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

const sortUsers = (
  users: UserRecord[],
  field: string,
  order: 'asc' | 'desc',
): UserRecord[] => {
  const multiplier = order === 'asc' ? 1 : -1;

  const comparatorMap: Record<string, (a: UserRecord, b: UserRecord) => number> = {
    name: (a, b) => normaliseString(a.name).localeCompare(normaliseString(b.name)),
    email: (a, b) => normaliseString(a.email).localeCompare(normaliseString(b.email)),
    signupDate: (a, b) => new Date(a.signupDate).getTime() - new Date(b.signupDate).getTime(),
    isActive: (a, b) => Number(a.isActive) - Number(b.isActive),
  };

  const comparator = comparatorMap[field] ?? ((a, b) => a.id.localeCompare(b.id));

  return users.slice().sort((a, b) => comparator(a, b) * multiplier);
};

export async function GET(request: NextRequest) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const { searchParams } = request.nextUrl;
    const page = Number.parseInt(searchParams.get('page') ?? '0', 10);
    const pageSize = Number.parseInt(searchParams.get('pageSize') ?? `${DEFAULT_PAGE_SIZE}`, 10);
    const fetchAll = searchParams.get('all') === 'true';
    const searchTerm = normaliseString(searchParams.get('search') ?? '');
    const sortField = searchParams.get('sortField') ?? DEFAULT_SORT_FIELD;
    const sortOrder = (searchParams.get('sortOrder') ?? DEFAULT_SORT_ORDER) === 'asc' ? 'asc' : 'desc';

    const snapshot = await firebaseAdminDb.collection('users').get();

    let users: UserRecord[] = snapshot.docs.map((doc: QueryDocumentSnapshot) => {
      const data = doc.data();

      return {
        id: doc.id,
        name: data.name ?? '',
        email: data.email ?? '',
        signupDate: toIsoString(data.signupDate),
        isActive: data.isActive ?? false,
        phone: data.phone ?? undefined,
        address: data.address ?? undefined,
      } satisfies UserRecord;
    });

    if (searchTerm) {
      users = users.filter((user) =>
        [user.name, user.email, user.phone, user.address]
          .some((value) => normaliseString(value).includes(searchTerm)),
      );
    }

    users = sortUsers(users, sortField, sortOrder);

    const total = users.length;

    if (!fetchAll) {
      const startIndex = page * pageSize;
      const endIndex = startIndex + pageSize;
      users = users.slice(startIndex, endIndex);
    }

    return NextResponse.json({ data: users, total });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[users][GET]', error);
    return NextResponse.json({ message: 'Failed to load users' }, { status: 500 });
  }
}
