import { NextRequest, NextResponse } from 'next/server';
import type { QueryDocumentSnapshot } from 'firebase-admin/firestore';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

interface ServiceRecord {
  id: string;
  name: string;
  description: string;
  basePrice: number;
  icon?: string;
  isActive: boolean;
  category: string;
  createdAt: string;
  updatedAt?: string;
}

interface CreatePayload {
  name?: string;
  description?: string;
  basePrice?: number;
  icon?: string;
  isActive?: boolean;
  category?: string;
}

const DEFAULT_SORT_FIELD = 'createdAt';
const DEFAULT_SORT_ORDER: 'asc' | 'desc' = 'desc';
const DEFAULT_PAGE_SIZE = 20;

const hasToDate = (value: unknown): value is { toDate: () => Date } =>
  typeof value === 'object' && value !== null && typeof (value as { toDate?: unknown }).toDate === 'function';

const toIsoString = (value: unknown): string | undefined => {
  if (!value) {
    return undefined;
  }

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

const sortServices = (
  services: ServiceRecord[],
  field: string,
  order: 'asc' | 'desc',
): ServiceRecord[] => {
  const multiplier = order === 'asc' ? 1 : -1;

  const comparatorMap: Record<string, (a: ServiceRecord, b: ServiceRecord) => number> = {
    name: (a, b) => normaliseString(a.name).localeCompare(normaliseString(b.name)),
    category: (a, b) => normaliseString(a.category).localeCompare(normaliseString(b.category)),
    basePrice: (a, b) => a.basePrice - b.basePrice,
    createdAt: (a, b) => new Date(a.createdAt).getTime() - new Date(b.createdAt).getTime(),
    updatedAt: (a, b) => new Date(a.updatedAt ?? a.createdAt).getTime() - new Date(b.updatedAt ?? b.createdAt).getTime(),
  };

  const comparator = comparatorMap[field] ?? ((a, b) => a.id.localeCompare(b.id));

  return services.slice().sort((a, b) => comparator(a, b) * multiplier);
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

    const snapshot = await firebaseAdminDb.collection('services').get();

    let services: ServiceRecord[] = snapshot.docs.map((doc: QueryDocumentSnapshot) => {
      const data = doc.data();

      return {
        id: doc.id,
        name: data.name ?? '',
        description: data.description ?? '',
        basePrice: typeof data.basePrice === 'number' ? data.basePrice : Number(data.basePrice ?? 0),
        icon: data.icon ?? undefined,
        isActive: data.isActive ?? true,
        category: data.category ?? 'Other',
        createdAt: toIsoString(data.createdAt) ?? new Date().toISOString(),
        updatedAt: toIsoString(data.updatedAt),
      } satisfies ServiceRecord;
    });

    if (searchTerm) {
      services = services.filter((service) =>
        [service.name, service.category, service.description]
          .some((value) => normaliseString(value).includes(searchTerm)),
      );
    }

    services = sortServices(services, sortField, sortOrder);

    const total = services.length;

    if (!fetchAll) {
      const startIndex = page * pageSize;
      const endIndex = startIndex + pageSize;
      services = services.slice(startIndex, endIndex);
    }

    return NextResponse.json({ data: services, total });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[services][GET]', error);
    return NextResponse.json({ message: 'Failed to load services' }, { status: 500 });
  }
}

export async function POST(request: NextRequest) {
  try {
    const decoded = await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const body = (await request.json()) as CreatePayload;

    if (!body.name || !body.description || typeof body.basePrice !== 'number' || !body.category) {
      return NextResponse.json({ message: 'Missing required fields' }, { status: 400 });
    }

    const now = Timestamp.now();

    const docRef = await firebaseAdminDb.collection('services').add({
      name: body.name,
      description: body.description,
      basePrice: body.basePrice,
      icon: body.icon ?? null,
      isActive: body.isActive ?? true,
      category: body.category,
      createdAt: now,
      updatedAt: now,
      createdBy: decoded.uid,
    });

    const snapshot = await docRef.get();
    const data = snapshot.data() ?? {};

    const record: ServiceRecord = {
      id: docRef.id,
      name: data.name ?? body.name,
      description: data.description ?? body.description,
      basePrice: data.basePrice ?? body.basePrice,
      icon: data.icon ?? body.icon,
      isActive: data.isActive ?? body.isActive ?? true,
      category: data.category ?? body.category,
      createdAt: toIsoString(data.createdAt) ?? new Date().toISOString(),
      updatedAt: toIsoString(data.updatedAt),
    };

    return NextResponse.json({ data: record }, { status: 201 });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[services][POST]', error);
    return NextResponse.json({ message: 'Failed to create service' }, { status: 500 });
  }
}
