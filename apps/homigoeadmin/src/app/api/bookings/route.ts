import { NextRequest, NextResponse } from 'next/server';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

interface BookingRecord {
  id: string;
  customerId: string;
  customerName: string;
  customerEmail?: string;
  customerPhone?: string;
  providerId?: string;
  providerName?: string;
  serviceId: string;
  serviceName: string;
  serviceCategory: string;
  status: 'pending' | 'confirmed' | 'in_progress' | 'completed' | 'cancelled';
  paymentStatus: 'pending' | 'paid' | 'refunded';
  scheduledDate: string;
  scheduledTimeSlot?: string;
  completedAt?: string | null;
  address: {
    street: string;
    city: string;
    state: string;
    zipCode: string;
    country: string;
    coordinates?: unknown;
  };
  pricing: {
    basePrice: number;
    additionalCharges?: Array<{ name: string; amount: number }>;
    subtotal: number;
    tax: number;
    discount: number;
    total: number;
    currency: string;
  };
  requirements?: string;
  requirementImages?: string[];
  evidenceImages?: string[];
  specialInstructions?: string;
  rating?: number | null;
  review?: {
    rating: number;
    comment: string;
    createdAt: string;
  } | null;
  createdAt: string;
  updatedAt: string;
  adminLog?: Array<Record<string, unknown>>;
  statusHistory?: Array<Record<string, unknown>>;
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
    const statusFilter = searchParams.get('status') || '';
    const sortField = searchParams.get('sortField') || 'createdAt';
    const sortOrder = searchParams.get('sortOrder') === 'asc' ? 'asc' : 'desc';

    // Query bookings collection
    const bookingsRef = firebaseAdminDb.collection('bookings');
    let query = bookingsRef.orderBy(sortField, sortOrder);

    // Apply status filter if provided
    if (statusFilter) {
      query = query.where('status', '==', statusFilter);
    }

    const snapshot = await query.get();

    let bookings: BookingRecord[] = snapshot.docs.map((doc) => {
      const data = doc.data();

      return {
        id: doc.id,
        customerId: data.customerId || '',
        customerName: data.customerName || '',
        customerEmail: data.customerEmail || '',
        customerPhone: data.customerPhone || '',
        providerId: data.providerId || '',
        providerName: data.providerName || '',
        serviceId: data.serviceId || '',
        serviceName: data.serviceName || '',
        serviceCategory: data.serviceCategory || '',
        status: data.status || 'pending',
        paymentStatus: data.paymentStatus || 'pending',
        scheduledDate: toIsoString(data.scheduledDate),
        scheduledTimeSlot: data.scheduledTimeSlot || '',
        completedAt: data.completedAt ? toIsoString(data.completedAt) : null,
        address: data.address || {
          street: '',
          city: '',
          state: '',
          zipCode: '',
          country: 'US',
        },
        pricing: data.pricing || {
          basePrice: 0,
          additionalCharges: [],
          subtotal: 0,
          tax: 0,
          discount: 0,
          total: 0,
          currency: 'USD',
        },
        requirements: data.requirements || '',
        requirementImages: data.requirementImages || [],
        evidenceImages: data.evidenceImages || [],
        specialInstructions: data.specialInstructions || '',
        rating: data.rating || null,
        review: data.review || null,
        createdAt: toIsoString(data.createdAt),
        updatedAt: toIsoString(data.updatedAt),
        adminLog: data.adminLog || [],
        statusHistory: data.statusHistory || [],
      };
    });

    // Apply search filter if provided
    if (search) {
      const searchLower = search.toLowerCase();
      bookings = bookings.filter(
        (booking) =>
          booking.customerName.toLowerCase().includes(searchLower) ||
          booking.providerName?.toLowerCase().includes(searchLower) ||
          booking.serviceName.toLowerCase().includes(searchLower) ||
          booking.serviceCategory.toLowerCase().includes(searchLower) ||
          booking.id.toLowerCase().includes(searchLower)
      );
    }

    const total = bookings.length;

    // Apply pagination
    const start = page * pageSize;
    const paginatedBookings = bookings.slice(start, start + pageSize);

    return NextResponse.json({
      data: paginatedBookings,
      total,
      page,
      pageSize,
      totalPages: Math.ceil(total / pageSize),
      _metadata: {
        message: 'Fetched from orders collection',
      },
    });
  } catch (error) {
    console.error('Error in bookings API:', error);

    if (error instanceof AdminAuthError) {
      return NextResponse.json(
        { error: error.message },
        { status: error.status }
      );
    }

    return NextResponse.json(
      { error: 'Failed to fetch bookings', details: error instanceof Error ? error.message : 'Unknown error' },
      { status: 500 }
    );
  }
}

export async function PATCH(request: NextRequest) {
  try {
    await requireAdminAuth(request);

    if (!isFirebaseAdminReady || !firebaseAdminDb) {
      return NextResponse.json(
        { error: 'Firebase admin not ready' },
        { status: 503 }
      );
    }

    const body = await request.json();
    const { id, status, providerId, providerName } = body;

    if (!id) {
      return NextResponse.json({ error: 'Booking ID is required' }, { status: 400 });
    }

    const bookingRef = firebaseAdminDb.collection('bookings').doc(id);
    const updateData: Record<string, unknown> = {
      updatedAt: new Date().toISOString(),
    };

    if (status) updateData.status = status;
    if (providerId) updateData.providerId = providerId;
    if (providerName) updateData.providerName = providerName;

    await bookingRef.update(updateData);

    return NextResponse.json({ message: 'Booking updated successfully' });
  } catch (error) {
    console.error('Error updating booking:', error);

    if (error instanceof AdminAuthError) {
      return NextResponse.json(
        { error: error.message },
        { status: error.status }
      );
    }

    return NextResponse.json(
      { error: 'Failed to update booking', details: error instanceof Error ? error.message : 'Unknown error' },
      { status: 500 }
    );
  }
}
