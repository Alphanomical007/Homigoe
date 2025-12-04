import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

type DisputeStatus = 'Pending' | 'In Review' | 'Resolved' | 'Refund Issued';
type FirestoreDocSnapshot = {
  id: string;
  data: () => Record<string, unknown>;
};

type SortableField =
  | 'requestedAt'
  | 'bookingId'
  | 'customerName'
  | 'providerName'
  | 'status'
  | 'totalAmount';

interface DisputeRecord {
  id: string;
  bookingId: string;
  customerName: string;
  providerName: string;
  issueType: string;
  description: string;
  status: DisputeStatus;
  requestedAt: string;
  totalAmount: number;
  refundAmount?: number;
  resolutionNotes?: string;
  evidenceUrls?: string[];
  updatedAt?: string;
}

const DEFAULT_SORT_FIELD: SortableField = 'requestedAt';
const DEFAULT_SORT_ORDER: 'asc' | 'desc' = 'desc';
const DEFAULT_PAGE_SIZE = 20;

const normaliseString = (value?: string): string => (value ?? '').toLowerCase();

const toIsoString = (value: unknown): string => {
  if (!value) {
    return new Date().toISOString();
  }

  if (typeof value === 'string') {
    const parsed = new Date(value);
    return Number.isNaN(parsed.getTime()) ? new Date().toISOString() : parsed.toISOString();
  }

  if (typeof value === 'number') {
    return new Date(value).toISOString();
  }

  if (value instanceof Date) {
    return value.toISOString();
  }

  if (typeof value === 'object' && value !== null && 'toDate' in value && typeof value.toDate === 'function') {
    try {
      return (value as { toDate: () => Date }).toDate().toISOString();
    } catch {
      return new Date().toISOString();
    }
  }

  return new Date().toISOString();
};

const sortDisputes = (
  disputes: DisputeRecord[],
  field: SortableField,
  order: 'asc' | 'desc',
): DisputeRecord[] => {
  const multiplier = order === 'asc' ? 1 : -1;

  const comparatorMap: Record<SortableField, (a: DisputeRecord, b: DisputeRecord) => number> = {
    requestedAt: (a, b) => new Date(a.requestedAt).getTime() - new Date(b.requestedAt).getTime(),
    bookingId: (a, b) => a.bookingId.localeCompare(b.bookingId),
    customerName: (a, b) => normaliseString(a.customerName).localeCompare(normaliseString(b.customerName)),
    providerName: (a, b) => normaliseString(a.providerName).localeCompare(normaliseString(b.providerName)),
    status: (a, b) => normaliseString(a.status).localeCompare(normaliseString(b.status)),
    totalAmount: (a, b) => (a.totalAmount - b.totalAmount),
  };

  const comparator = comparatorMap[field] ?? comparatorMap.requestedAt;
  return disputes.slice().sort((a, b) => comparator(a, b) * multiplier);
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
    const sortField = (searchParams.get('sortField') as SortableField) ?? DEFAULT_SORT_FIELD;
    const sortOrder = (searchParams.get('sortOrder') ?? DEFAULT_SORT_ORDER) === 'asc' ? 'asc' : 'desc';
    const statusFilter = searchParams.get('status');

    const snapshot = await firebaseAdminDb.collection('disputes').get();

    const documents = snapshot.docs as FirestoreDocSnapshot[];

    let disputes: DisputeRecord[] = documents.map((doc) => {
      const data = doc.data();
      const updatedAtSource = data.updatedAt ?? data.lastUpdatedAt ?? data.processedAt ?? null;

      return {
        id: doc.id,
        bookingId: typeof data.bookingId === 'string' ? data.bookingId : '',
        customerName: typeof data.customerName === 'string' ? data.customerName : '',
        providerName: typeof data.providerName === 'string' ? data.providerName : '',
        issueType: typeof data.issueType === 'string' ? data.issueType : 'General',
        description: typeof data.description === 'string' ? data.description : '',
        status: (data.status as DisputeStatus) ?? 'Pending',
        requestedAt: toIsoString(data.requestedAt),
        totalAmount: typeof data.totalAmount === 'number' ? data.totalAmount : Number(data.totalAmount ?? 0) || 0,
        refundAmount: typeof data.refundAmount === 'number' ? data.refundAmount : undefined,
        resolutionNotes: typeof data.resolutionNotes === 'string' ? data.resolutionNotes : undefined,
        evidenceUrls: Array.isArray(data.evidenceUrls)
          ? data.evidenceUrls.filter((item): item is string => typeof item === 'string')
          : undefined,
        updatedAt: updatedAtSource ? toIsoString(updatedAtSource) : undefined,
      } satisfies DisputeRecord;
    });

    if (searchTerm) {
      disputes = disputes.filter((dispute) =>
        [dispute.bookingId, dispute.customerName, dispute.providerName, dispute.issueType]
          .some((value) => normaliseString(value).includes(searchTerm)),
      );
    }

    if (statusFilter) {
      const normalisedStatus = normaliseString(statusFilter);
      disputes = disputes.filter((dispute) => normaliseString(dispute.status) === normalisedStatus);
    }

    disputes = sortDisputes(disputes, sortField, sortOrder);

    const total = disputes.length;

    if (!fetchAll) {
      const startIndex = page * pageSize;
      const endIndex = startIndex + pageSize;
      disputes = disputes.slice(startIndex, endIndex);
    }

    return NextResponse.json({ data: disputes, total });
  } catch (error) {
    if (error instanceof AdminAuthError) {
      return NextResponse.json({ message: error.message }, { status: error.status });
    }

    console.error('[disputes][GET]', error);
    return NextResponse.json({ message: 'Failed to load disputes' }, { status: 500 });
  }
}
