import { NextRequest, NextResponse } from 'next/server';
import type { QueryDocumentSnapshot } from 'firebase-admin/firestore';
import { Timestamp } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';
import { isValidSortField } from '@/lib/firestoreQueries';

interface ServiceRecord {
  id: string;
  name: string;
  description: string;
  detailedDescription?: string;
  basePrice: number;
  icon?: string;
  isActive: boolean;
  category: string;
  providerId?: string;
  providerName?: string;
  pricing?: any;
  availability?: any;
  duration?: any;
  rating?: number;
  reviewCount?: number;
  bookingCount?: number;
  completedBookings?: number;
  pendingBookings?: number;
  tags?: string[];
  requirements?: string[];
  images?: string[];
  cancellationPolicy?: string;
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

const resolveBasePrice = (data: Record<string, unknown>): number => {
  if (typeof data.basePrice === 'number') {
    return data.basePrice;
  }

  if (typeof data.basePrice === 'string') {
    const parsed = Number(data.basePrice);
    if (!Number.isNaN(parsed)) {
      return parsed;
    }
  }

  const pricing = data.pricing as Record<string, unknown> | undefined;
  if (pricing && typeof pricing === 'object') {
    const pricingBasePrice = pricing.basePrice;
    if (typeof pricingBasePrice === 'number') {
      return pricingBasePrice;
    }

    if (typeof pricingBasePrice === 'string') {
      const parsed = Number(pricingBasePrice);
      if (!Number.isNaN(parsed)) {
        return parsed;
      }
    }
  }

  return 0;
};

export async function GET(request: NextRequest) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      throw new AdminAuthError('Firestore is not available', 503);
    }

    const { searchParams } = request.nextUrl;
    const page = Math.max(0, Number.parseInt(searchParams.get('page') ?? '0', 10));
    const pageSize = Math.max(1, Math.min(100, Number.parseInt(searchParams.get('pageSize') ?? `${DEFAULT_PAGE_SIZE}`, 10)));
    const sortField = isValidSortField('services', searchParams.get('sortField') ?? '')
      ? searchParams.get('sortField')!
      : DEFAULT_SORT_FIELD;
    const sortOrder = (searchParams.get('sortOrder') ?? DEFAULT_SORT_ORDER) === 'asc' ? 'asc' : 'desc';
    const searchTerm = normaliseString(searchParams.get('search') ?? '');
    const categoryFilter = searchParams.get('category');
    const isActiveFilter = searchParams.get('isActive');

    // OPTIMIZATION: Build query with database-level filtering and sorting
    let query = firebaseAdminDb.collection('services') as any;

    // Apply category filter at database level if specified
    if (categoryFilter) {
      query = query.where('category', '==', categoryFilter);
    }

    // Apply isActive filter at database level if specified
    if (isActiveFilter !== null) {
      const isActive = isActiveFilter === 'true';
      query = query.where('isActive', '==', isActive);
    }

    // Apply sorting at database level
    query = query.orderBy(sortField, sortOrder === 'asc' ? 'asc' : 'desc');

    // Execute optimized query
    const snapshot = await query.get();
    
    console.log(`[services][GET] Query executed. Found ${snapshot.docs.length} documents. Category filter: ${categoryFilter}, IsActive filter: ${isActiveFilter}`);

    // Fetch all orders to calculate booking statistics dynamically
    const ordersSnapshot = await firebaseAdminDb.collection('orders').get();
    const bookingStats = new Map<string, { completed: number; pending: number; total: number }>();

    // Calculate statistics for each service from actual bookings
    ordersSnapshot.docs.forEach((orderDoc) => {
      const orderData = orderDoc.data();
      const serviceId = orderData.serviceId as string;
      const status = orderData.status as string;

      if (!serviceId) return;

      if (!bookingStats.has(serviceId)) {
        bookingStats.set(serviceId, { completed: 0, pending: 0, total: 0 });
      }

      const stats = bookingStats.get(serviceId)!;
      stats.total++;

      if (status === 'completed') {
        stats.completed++;
      } else if (status === 'pending') {
        stats.pending++;
      }
    });

    console.log(`[services][GET] Calculated booking statistics for ${bookingStats.size} services from ${ordersSnapshot.docs.length} orders`);

    let services: ServiceRecord[] = snapshot.docs.map((doc: QueryDocumentSnapshot) => {
      const data = doc.data() as Record<string, unknown>;
      const stats = bookingStats.get(doc.id) || { completed: 0, pending: 0, total: 0 };

      return {
        id: doc.id,
        name: typeof data.name === 'string' ? data.name : '',
        description: typeof data.description === 'string' ? data.description : '',
        detailedDescription: typeof data.detailedDescription === 'string' ? data.detailedDescription : undefined,
        basePrice: resolveBasePrice(data),
        icon: typeof data.icon === 'string' ? data.icon : undefined,
        isActive: typeof data.isActive === 'boolean' ? data.isActive : true,
        category: typeof data.category === 'string' ? data.category : 'Other',
        providerId: typeof data.providerId === 'string' ? data.providerId : undefined,
        providerName: typeof data.providerName === 'string' ? data.providerName : undefined,
        pricing: data.pricing || undefined,
        availability: data.availability || undefined,
        duration: data.duration || undefined,
        rating: typeof data.rating === 'number' ? data.rating : undefined,
        reviewCount: typeof data.reviewCount === 'number' ? data.reviewCount : undefined,
        bookingCount: stats.total,
        completedBookings: stats.completed,
        pendingBookings: stats.pending,
        tags: Array.isArray(data.tags) ? data.tags : undefined,
        requirements: Array.isArray(data.requirements) ? data.requirements : undefined,
        images: Array.isArray(data.images) ? data.images : undefined,
        cancellationPolicy: typeof data.cancellationPolicy === 'string' ? data.cancellationPolicy : undefined,
        createdAt: toIsoString(data.createdAt ?? doc.createTime) ?? new Date().toISOString(),
        updatedAt: toIsoString(data.updatedAt ?? doc.updateTime),
      } satisfies ServiceRecord;
    });

    // Client-side search filter (for multi-field search across name, category, description)
    if (searchTerm) {
      services = services.filter((service) =>
        [service.name, service.category, service.description]
          .some((value) => normaliseString(value).includes(searchTerm)),
      );
    }

    // Sort in memory to ensure correct order
    const sortServices = (a: ServiceRecord, b: ServiceRecord) => {
      let comparison = 0;
      
      switch (sortField) {
        case 'name':
          comparison = normaliseString(a.name).localeCompare(normaliseString(b.name));
          break;
        case 'category':
          comparison = normaliseString(a.category).localeCompare(normaliseString(b.category));
          break;
        case 'basePrice':
          comparison = a.basePrice - b.basePrice;
          break;
        case 'createdAt':
          comparison = new Date(a.createdAt).getTime() - new Date(b.createdAt ?? a.createdAt).getTime();
          break;
        default:
          comparison = 0;
      }
      
      return sortOrder === 'asc' ? comparison : -comparison;
    };
    
    services.sort(sortServices);

    // Get total before pagination
    const total = services.length;

    // Apply pagination in memory
    const startIndex = page * pageSize;
    services = services.slice(startIndex, startIndex + pageSize);

    return NextResponse.json({ 
      data: services, 
      total,
      page,
      pageSize,
      totalPages: Math.ceil(total / pageSize),
      _metadata: {
        optimized: true,
        readCount: snapshot.docs.length,
        sortedInMemory: true,
      }
    });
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
