import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

type ProviderStatus = 'Pending Approval' | 'Active' | 'Rejected' | 'Suspended';
type FirestoreDocSnapshot = {
  id: string;
  data: () => Record<string, unknown>;
};

interface ProviderRecord {
  id: string;
  name: string;
  serviceCategory: string;
  averageRating: number;
  status: ProviderStatus;
  email: string;
  phone?: string;
  description?: string;
  joinDate: string;
}

const DEFAULT_SORT_FIELD = 'joinDate';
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

const sortProviders = (
  providers: ProviderRecord[],
  field: string,
  order: 'asc' | 'desc',
): ProviderRecord[] => {
  const multiplier = order === 'asc' ? 1 : -1;

  const comparatorMap: Record<string, (a: ProviderRecord, b: ProviderRecord) => number> = {
    name: (a, b) => normaliseString(a.name).localeCompare(normaliseString(b.name)),
    serviceCategory: (a, b) => normaliseString(a.serviceCategory).localeCompare(normaliseString(b.serviceCategory)),
    status: (a, b) => normaliseString(a.status).localeCompare(normaliseString(b.status)),
    joinDate: (a, b) => new Date(a.joinDate).getTime() - new Date(b.joinDate).getTime(),
    averageRating: (a, b) => a.averageRating - b.averageRating,
  };

  const comparator = comparatorMap[field] ?? ((a, b) => a.id.localeCompare(b.id));

  return providers.slice().sort((a, b) => comparator(a, b) * multiplier);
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
    const statusFilter = searchParams.get('status');

    const snapshot = await firebaseAdminDb.collection('providers').get();

    const documents = snapshot.docs as FirestoreDocSnapshot[];

    let providers: ProviderRecord[] = documents.map((doc) => {
      const data = doc.data();

      return {
        id: doc.id,
        name: typeof data.name === 'string' ? data.name : '',
        serviceCategory: typeof data.serviceCategory === 'string' ? data.serviceCategory : '',
        averageRating: typeof data.averageRating === 'number' ? data.averageRating : 0,
        status: (data.status as ProviderStatus) ?? 'Pending Approval',
        email: typeof data.email === 'string' ? data.email : '',
        phone: typeof data.phone === 'string' ? data.phone : undefined,
        description: typeof data.description === 'string' ? data.description : undefined,
        joinDate: toIsoString(data.joinDate),
      } satisfies ProviderRecord;
    });

    if (searchTerm) {
      providers = providers.filter((provider) =>
        [provider.name, provider.email, provider.serviceCategory]
          .some((value) => normaliseString(value).includes(searchTerm)),
      );
    }

    if (statusFilter) {
      const normalisedStatus = normaliseString(statusFilter);
      providers = providers.filter((provider) => normaliseString(provider.status) === normalisedStatus);
    }

    providers = sortProviders(providers, sortField, sortOrder);

    const total = providers.length;

    if (!fetchAll) {
      const startIndex = page * pageSize;
      const endIndex = startIndex + pageSize;
      providers = providers.slice(startIndex, endIndex);
    }

    return NextResponse.json({ data: providers, total });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[providers][GET]', error);
    return NextResponse.json({ message: 'Failed to load providers' }, { status: 500 });
  }
}
