import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

interface ReviewRecord {
  id: string;
  orderId: string;
  customerId: string;
  customerName: string;
  providerId: string;
  providerName: string;
  serviceId: string;
  serviceName: string;
  rating: number;
  comment: string;
  createdAt: string;
}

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

export async function GET(request: NextRequest) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      return NextResponse.json(
        { error: 'Firebase admin not ready' },
        { status: 503 }
      );
    }

    const { searchParams } = new URL(request.url);
    const page = parseInt(searchParams.get('page') || '0', 10);
    const pageSize = parseInt(searchParams.get('pageSize') || String(DEFAULT_PAGE_SIZE), 10);
    const search = searchParams.get('search') || '';

    // Get all orders that have reviews
    const ordersRef = firebaseAdminDb.collection('orders');
    const snapshot = await ordersRef
      .where('review', '!=', null)
      .orderBy('review')
      .orderBy('createdAt', 'desc')
      .get();

    let reviews: ReviewRecord[] = snapshot.docs
      .filter((doc) => {
        const data = doc.data();
        return data.review && data.review.rating && data.review.comment;
      })
      .map((doc) => {
        const data = doc.data();
        const review = data.review;

        return {
          id: `${doc.id}_review`,
          orderId: doc.id,
          customerId: data.customerId || '',
          customerName: data.customerName || '',
          providerId: data.providerId || '',
          providerName: data.providerName || '',
          serviceId: data.serviceId || '',
          serviceName: data.serviceName || '',
          rating: review.rating,
          comment: review.comment,
          createdAt: toIsoString(review.createdAt || data.completedAt || data.createdAt),
        };
      });

    // Apply search filter if provided
    if (search) {
      const searchLower = search.toLowerCase();
      reviews = reviews.filter(
        (review) =>
          review.customerName.toLowerCase().includes(searchLower) ||
          review.providerName.toLowerCase().includes(searchLower) ||
          review.serviceName.toLowerCase().includes(searchLower) ||
          review.comment.toLowerCase().includes(searchLower)
      );
    }

    const total = reviews.length;

    // Apply pagination
    const start = page * pageSize;
    const paginatedReviews = reviews.slice(start, start + pageSize);

    return NextResponse.json({
      data: paginatedReviews,
      total,
      page,
      pageSize,
      totalPages: Math.ceil(total / pageSize),
      _metadata: {
        message: 'Reviews extracted from orders collection',
      },
    });
  } catch (error) {
    console.error('Error in reviews API:', error);

    if (error instanceof AdminAuthError) {
      return NextResponse.json(
        { error: error.message },
        { status: error.status }
      );
    }

    return NextResponse.json(
      { error: 'Failed to fetch reviews', details: error instanceof Error ? error.message : 'Unknown error' },
      { status: 500 }
    );
  }
}
