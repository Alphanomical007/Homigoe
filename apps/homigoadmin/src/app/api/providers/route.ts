import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';
import { buildFirestoreQuery, getCollectionCount, isValidSortField } from '@/lib/firestoreQueries';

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

export async function GET(request: NextRequest) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      return NextResponse.json({ message: 'Firestore not available' }, { status: 503 });
    }

    const { searchParams } = request.nextUrl;
    const page = Math.max(0, Number.parseInt(searchParams.get('page') ?? '0', 10));
    const pageSize = Math.max(1, Math.min(100, Number.parseInt(searchParams.get('pageSize') ?? `${DEFAULT_PAGE_SIZE}`, 10)));
    const sortField = isValidSortField('providers', searchParams.get('sortField') ?? '') 
      ? searchParams.get('sortField')!
      : DEFAULT_SORT_FIELD;
    const sortOrder = (searchParams.get('sortOrder') ?? DEFAULT_SORT_ORDER) === 'asc' ? 'asc' : 'desc';
    const searchTerm = normaliseString(searchParams.get('search') ?? '');

    // Fetch only providers from the unified users collection
    const snapshot = await firebaseAdminDb
      .collection('users')
      .where('role', '==', 'provider')
      .get();
    
    const documents = snapshot.docs;

    // Process documents into API format
    let providers: ProviderRecord[] = documents.map((doc) => {
      const data = doc.data() as Record<string, any>;
      const providerDetails = data.providerDetails || {};

      // Map fields from consolidated user format to API format
      const name = providerDetails.businessName || data.displayName || '';
      const email = data.email || '';
      const phone = data.phoneNumber || providerDetails.contactInfo?.phone;
      const description = providerDetails.description || '';
      const rating = providerDetails.rating || 0;

      // Handle serviceCategories array -> single serviceCategory string
      let serviceCategory = '';
      if (Array.isArray(providerDetails.serviceCategories) && providerDetails.serviceCategories.length > 0) {
        serviceCategory = providerDetails.serviceCategories[0];
      }

      const resolvedStatus: ProviderStatus = (() => {
        if (providerDetails.isAvailable === false) {
          return 'Suspended';
        }
        if (providerDetails.isVerified === true) {
          return 'Active';
        }
        if (providerDetails.isVerified === false) {
          return 'Pending Approval';
        }
        return 'Pending Approval';
      })();

      return {
        id: doc.id,
        name: typeof name === 'string' ? name : '',
        serviceCategory,
        averageRating: typeof rating === 'number' ? rating : 0,
        status: resolvedStatus,
        email: typeof email === 'string' ? email : '',
        phone: typeof phone === 'string' ? phone : undefined,
        description: typeof description === 'string' ? description : undefined,
        joinDate: toIsoString(providerDetails.createdAt || data.createdAt),
      } satisfies ProviderRecord;
    });

    // Client-side search filter
    if (searchTerm) {
      providers = providers.filter((provider) =>
        [provider.name, provider.email, provider.serviceCategory]
          .filter(Boolean)
          .some((value) => normaliseString(String(value)).includes(searchTerm)),
      );
    }

    // Sort in memory
    providers.sort((a, b) => {
      let comparison = 0;
      
      switch (sortField) {
        case 'name':
          comparison = normaliseString(a.name).localeCompare(normaliseString(b.name));
          break;
        case 'serviceCategory':
          comparison = normaliseString(a.serviceCategory).localeCompare(normaliseString(b.serviceCategory));
          break;
        case 'status':
          comparison = normaliseString(a.status).localeCompare(normaliseString(b.status));
          break;
        case 'averageRating':
          comparison = a.averageRating - b.averageRating;
          break;
        case 'joinDate':
          comparison = new Date(a.joinDate).getTime() - new Date(b.joinDate).getTime();
          break;
        default:
          comparison = 0;
      }
      
      return sortOrder === 'asc' ? comparison : -comparison;
    });

    // Calculate total and get page
    const total = providers.length;
    const startIndex = page * pageSize;
    const paginatedProviders = providers.slice(startIndex, startIndex + pageSize);

    return NextResponse.json({
      data: paginatedProviders,
      total,
      page,
      pageSize,
      totalPages: Math.ceil(total / pageSize),
      _metadata: {
        totalRead: documents.length,
        filteredCount: total,
        roleFilter: 'provider',
      }
    });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[providers][GET]', error);
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    return NextResponse.json({ message: `Failed to load providers: ${errorMessage}` }, { status: 500 });
  }
}
