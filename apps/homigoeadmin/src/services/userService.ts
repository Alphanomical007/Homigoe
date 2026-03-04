import {
  collection,
  getDocs,
  doc,
  updateDoc,
  setDoc,
  deleteDoc,
  addDoc,
  writeBatch,
  query,
  where,
  Timestamp,
  orderBy,
  limit,
  getDoc,
} from 'firebase/firestore';

import { auth, db } from '@/lib/firebase';

export type SeasonalThemeMode = 'standard' | 'christmas';

export interface PaginationOptions {
  page?: number;
  pageSize?: number;
  search?: string;
  sortField?: string;
  sortOrder?: 'asc' | 'desc';
  fetchAll?: boolean;
  status?: string;
  startDate?: Date;
  endDate?: Date;
}

export interface PaginatedResult<T> {
  data: T[];
  total: number;
}

export interface User {
  id: string;
  name: string;
  email: string;
  signupDate: Date;
  isActive: boolean;
  phone?: string;
  address?: string;
  photoURL?: string;
  totalBookings?: number;
  totalSpent?: number;
  lastBooking?: Date;
}

export const UserService = {
  async getUsers(options: PaginationOptions = {}): Promise<PaginatedResult<User>> {
    void options;
    if (!db) return { data: [], total: 0 };
    try {
      let q = query(collection(db, 'users'), orderBy('createdAt', 'desc'));
      q = query(q, limit(50));

      const snapshot = await getDocs(q);
      const users: User[] = snapshot.docs.map(doc => {
        const data = doc.data();
        return {
          id: doc.id,
          name: data.name || data.fullName || 'Unknown',
          email: data.email || '',
          signupDate: data.createdAt ? new Date(data.createdAt.toDate ? data.createdAt.toDate() : data.createdAt) : new Date(),
          isActive: data.isActive ?? true,
          phone: data.phone,
          address: formatAddress(data.address),
          photoURL: data.photoURL,
          totalBookings: data.totalBookings,
          totalSpent: data.totalSpent,
          lastBooking: data.lastBooking ? new Date(data.lastBooking.toDate ? data.lastBooking.toDate() : data.lastBooking) : undefined
        };
      });
      return { data: users, total: users.length };
    } catch (error) {
      console.error('Error fetching users:', error);
      throw error;
    }
  },

  async getUser(userId: string): Promise<User | null> {
    if (!db) return null;
    try {
      const docRef = doc(db, 'users', userId);
      const snapshot = await getDoc(docRef);
      if (snapshot.exists()) {
        const data = snapshot.data();
        return {
          id: snapshot.id,
          name: data.name || data.fullName || 'Unknown',
          email: data.email || '',
          signupDate: data.createdAt ? new Date(data.createdAt.toDate ? data.createdAt.toDate() : data.createdAt) : new Date(),
          isActive: data.isActive ?? true,
          phone: data.phone,
          address: formatAddress(data.address),
          photoURL: data.photoURL,
          totalBookings: data.totalBookings,
          totalSpent: data.totalSpent,
          lastBooking: data.lastBooking ? new Date(data.lastBooking.toDate ? data.lastBooking.toDate() : data.lastBooking) : undefined
        };
      }
      return null;
    } catch (e) {
      console.warn('Error fetching user', e);
      return null;
    }
  },

  async getAllUsers(): Promise<User[]> {
    const { data } = await this.getUsers({ fetchAll: true, page: 0, pageSize: 1000 });
    return data;
  },

  async deactivateUser(userId: string): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'users', userId), { isActive: false });
  },

  async activateUser(userId: string): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'users', userId), { isActive: true });
  },

  async updateUser(userId: string, data: Partial<User>): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'users', userId), { ...data });
  },

  async addUserNote(userId: string, note: string): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    const user = auth?.currentUser;
    await addDoc(collection(db, 'users', userId, 'notes'), {
      note,
      adminName: user?.displayName || 'Admin',
      adminId: user?.uid || 'unknown',
      timestamp: Timestamp.now(),
    });
  },

  async getUserNotes(userId: string): Promise<AdminNote[]> {
    if (!db) return [];
    const snapshot = await getDocs(query(collection(db, 'users', userId, 'notes'), orderBy('timestamp', 'desc')));
    return snapshot.docs.map(doc => {
      const data = doc.data();
      return {
        id: doc.id,
        adminName: data.adminName || 'Admin',
        note: data.note,
        timestamp: data.timestamp ? data.timestamp.toDate() : new Date(),
      };
    });
  },

  async bulkActivateUsers(userIds: string[]): Promise<void> {
    await Promise.all(userIds.map(id => this.activateUser(id)));
  },

  async bulkDeactivateUsers(userIds: string[]): Promise<void> {
    await Promise.all(userIds.map(id => this.deactivateUser(id)));
  },

  async getUserWallet(userId: string): Promise<{ balance: number; currency: string } | null> {
    if (!db) return null;
    try {
      const docRef = doc(db, 'wallets', userId);
      const snapshot = await getDoc(docRef);
      if (snapshot.exists()) {
        const data = snapshot.data();
        return {
          balance: data.balance || 0,
          currency: data.currency || 'INR',
        };
      }
      return null;
    } catch (e) {
      console.warn('Error fetching user wallet', e);
      return null;
    }
  },
};

export interface AdminNote {
  id: string;
  adminName: string;
  note: string;
  timestamp: Date;
}

export interface Provider {
  id: string;
  name: string;
  businessName?: string;
  serviceCategory: string;
  categories?: string[];
  averageRating: number;
  reviewCount?: number;
  status: 'Pending Approval' | 'Active' | 'Rejected' | 'Suspended';
  email: string;
  phone?: string;
  description?: string;
  bio?: string;
  joinDate: Date;
  photoURL?: string;
  experienceYears?: number;
  city?: string;
  isVerified?: boolean;
  documents?: {
    idProof?: string;
    businessLicense?: string;
    insurance?: string;
    other?: string[];
  };
  bankDetails?: {
    accountNumber: string;
    ifscCode: string;
    accountHolderName: string;
    bankName?: string;
  };
  address?: {
    street: string;
    city: string;
    state: string;
    zip: string;
    country: string;
  };
  identity?: {
    panNumber?: string;
    aadhaarNumber?: string;
  };
}

export const ProviderService = {
  async getProviders(options: PaginationOptions = {}): Promise<PaginatedResult<Provider>> {
    void options;
    if (!db) return { data: [], total: 0 };
    try {
      let q = query(collection(db, 'providers'), orderBy('createdAt', 'desc'));
      q = query(q, limit(50));

      const snapshot = await getDocs(q);
      const providers: Provider[] = snapshot.docs.map(doc => {
        const data = doc.data();
        return {
          id: doc.id,
          name: data.displayName || data.name || 'Unknown',
          businessName: data.businessName,
          serviceCategory: Array.isArray(data.categories) ? data.categories[0] : (data.serviceCategory || 'Uncategorized'),
          categories: data.categories || [],
          averageRating: data.rating || 0,
          reviewCount: data.reviewCount || 0,
          status: (data.status as Provider['status']) || 'Pending Approval',
          email: data.email || '',
          phone: data.phoneNumber || data.phone,
          description: data.description,
          bio: data.bio,
          joinDate: data.createdAt ? new Date(data.createdAt.toDate ? data.createdAt.toDate() : data.createdAt) : new Date(),
          photoURL: data.photoURL,
          experienceYears: data.experienceYears,
          city: data.city,
          isVerified: data.isVerified,
          documents: data.documents
        };
      });
      return { data: providers, total: providers.length };
    } catch (error) {
      console.error('Error fetching providers:', error);
      throw error;
    }
  },

  async getProvider(providerId: string): Promise<Provider | null> {
    if (!db) return null;
    try {
      const docRef = doc(db, 'providers', providerId);
      const snapshot = await getDoc(docRef);
      if (snapshot.exists()) {
        const data = snapshot.data();
        return {
          id: snapshot.id,
          name: data.displayName || data.name || 'Unknown',
          businessName: data.businessName,
          serviceCategory: Array.isArray(data.categories) ? data.categories[0] : (data.serviceCategory || 'Uncategorized'),
          categories: data.categories || [],
          averageRating: data.rating || 0,
          reviewCount: data.reviewCount || 0,
          status: (data.status as Provider['status']) || 'Pending Approval',
          email: data.email || '',
          phone: data.phoneNumber || data.phone,
          description: data.description,
          bio: data.bio,
          joinDate: data.createdAt ? new Date(data.createdAt.toDate ? data.createdAt.toDate() : data.createdAt) : new Date(),
          photoURL: data.photoURL,
          experienceYears: data.experienceYears,
          city: data.city,
          isVerified: data.isVerified,
          documents: data.documents
        };
      }
      return null;
    } catch (e) {
      console.warn('Error fetching provider', e);
      return null;
    }
  },

  async approveProvider(providerId: string, notes?: string): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'providers', providerId), {
      status: 'Active',
      adminNotes: notes || null,
      rejectionReason: null,
      rejectionDetails: null,
      updatedAt: Timestamp.now(),
    });
  },

  async rejectProvider(providerId: string, reason: string, details?: string): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'providers', providerId), {
      status: 'Rejected',
      rejectionReason: reason,
      rejectionDetails: details || null,
      updatedAt: Timestamp.now(),
    });
  },

  async suspendProvider(providerId: string): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'providers', providerId), {
      status: 'Suspended',
      updatedAt: Timestamp.now(),
    });
  },
};

export interface ServiceItem {
  id: string;
  name: string;
  description: string;
  basePrice: number;
  icon?: string;
  isActive: boolean;
  category: string;
  createdAt: Date;
  updatedAt?: Date;
}

export interface ServicePayload {
  name: string;
  description: string;
  basePrice: number;
  icon?: string;
  isActive?: boolean;
  category: string;
}

export const ServicesService = {
  async getServices(options: PaginationOptions = {}): Promise<PaginatedResult<ServiceItem>> {
    void options;
    if (!db) return { data: [], total: 0 };
    try {
      let q = query(collection(db, 'services'), orderBy('createdAt', 'desc'));
      q = query(q, limit(50));
      const snapshot = await getDocs(q);
      const services: ServiceItem[] = snapshot.docs.map(doc => {
        const data = doc.data();
        return {
          id: doc.id,
          name: data.name || '',
          description: data.description || '',
          basePrice: Number(data.basePrice) || 0,
          icon: data.icon,
          isActive: data.isActive ?? true,
          category: data.category || 'General',
          createdAt: data.createdAt ? new Date(data.createdAt.toDate ? data.createdAt.toDate() : data.createdAt) : new Date(),
          updatedAt: data.updatedAt ? new Date(data.updatedAt.toDate ? data.updatedAt.toDate() : data.updatedAt) : undefined,
        };
      });
      return { data: services, total: services.length };
    } catch (error) {
      console.error('Error fetching services:', error);
      throw error;
    }
  },

  async createService(payload: ServicePayload): Promise<ServiceItem> {

    if (!db) throw new Error('Firestore not initialized');

    const docRef = await addDoc(collection(db, 'services'), {
      ...payload,
      createdAt: Timestamp.now(),
      basePrice: Number(payload.basePrice),
    });

    return {
      id: docRef.id,
      ...payload,
      isActive: payload.isActive ?? true,
      createdAt: new Date(),
    };
  },

  async updateService(serviceId: string, payload: Partial<ServicePayload>): Promise<void> {

    if (!db) throw new Error('Firestore not initialized');

    await updateDoc(doc(db, 'services', serviceId), {
      ...payload,
      updatedAt: Timestamp.now(),
    });
  },

  async deleteService(serviceId: string): Promise<void> {

    if (!db) throw new Error('Firestore not initialized');

    await deleteDoc(doc(db, 'services', serviceId));
  },
};

export type BookingStatus = 'Pending' | 'Active' | 'In Progress' | 'Completed' | 'Canceled';

export interface Booking {
  id: string;
  customerId: string;
  customerName: string;
  providerId?: string;
  providerName?: string;
  service: string;
  serviceCategory: string;
  scheduledDate: Date;
  status: BookingStatus;
  description?: string;
  address: string;
  location?: { latitude: number; longitude: number };
  price?: number;
  pricing?: {
    total: number;
    subtotal: number;
    tax: number;
    currency: string;
  };
  createdAt: Date;
  updatedAt?: Date;
  dispute?: {
    status: string;
    description?: string;
    resolution?: string;
    resolvedAt?: Date;
    resolvedBy?: string;
  };
}

export interface AvailableProvider {
  id: string;
  name: string;
  serviceCategory: string;
  averageRating: number;
  isOnline: boolean;
  status: string;
}

const apiStatusToBookingStatus: Record<string, BookingStatus> = {
  pending: 'Pending',
  confirmed: 'Active',
  in_progress: 'In Progress',
  completed: 'Completed',
  cancelled: 'Canceled',
};

const bookingStatusToApiStatus: Record<BookingStatus, string> = {
  Pending: 'pending',
  Active: 'confirmed',
  'In Progress': 'in_progress',
  Completed: 'completed',
  Canceled: 'cancelled',
};

export const formatAddress = (address?: unknown): string => {
  if (!address) return '';
  if (typeof address === 'string') return address;
  if (typeof address === 'object' && address !== null) {
    const addr = address as { street?: string; area?: string; city?: string; state?: string; zipCode?: string; country?: string };
    const parts = [addr.street, addr.area, addr.city, addr.state, addr.zipCode, addr.country]
      .map((part) => (part ?? '').trim())
      .filter(Boolean);
    return parts.join(', ');
  }
  return '';
};

const safeDate = (val: unknown): Date => {
  if (!val) return new Date();
  if (typeof val === 'object' && val !== null && 'toDate' in val && typeof (val as { toDate?: () => Date }).toDate === 'function') {
    return (val as { toDate: () => Date }).toDate();
  }
  return new Date(val as string | number | Date);
};

const toLocation = (value: unknown): { latitude: number; longitude: number } | undefined => {
  if (value && typeof value === 'object') {
    const loc = value as { latitude?: unknown; longitude?: unknown };
    const latitude = typeof loc.latitude === 'number' ? loc.latitude : Number(loc.latitude);
    const longitude = typeof loc.longitude === 'number' ? loc.longitude : Number(loc.longitude);
    if (Number.isFinite(latitude) && Number.isFinite(longitude)) {
      return { latitude, longitude };
    }
  }
  return undefined;
};

const toPricing = (value: unknown): { total: number; subtotal: number; tax: number; currency: string } | undefined => {
  if (value && typeof value === 'object') {
    const pricing = value as { total?: unknown; subtotal?: unknown; tax?: unknown; currency?: unknown };
    return {
      total: Number(pricing.total) || 0,
      subtotal: Number(pricing.subtotal) || 0,
      tax: Number(pricing.tax) || 0,
      currency: typeof pricing.currency === 'string' ? pricing.currency : 'INR',
    };
  }
  return undefined;
};

const toDispute = (value: unknown): Booking['dispute'] => {
  if (value && typeof value === 'object') {
    const dispute = value as { status?: unknown; description?: unknown; resolution?: unknown; resolvedAt?: unknown; resolvedBy?: unknown };
    return {
      status: typeof dispute.status === 'string' ? dispute.status : 'Pending',
      description: typeof dispute.description === 'string' ? dispute.description : undefined,
      resolution: typeof dispute.resolution === 'string' ? dispute.resolution : undefined,
      resolvedAt: dispute.resolvedAt ? safeDate(dispute.resolvedAt) : undefined,
      resolvedBy: typeof dispute.resolvedBy === 'string' ? dispute.resolvedBy : undefined,
    };
  }
  return undefined;
};

const mapBookingRecord = (record: Record<string, unknown>): Booking => ({
  id: String(record.id ?? ''),
  customerId: String(record.customerId ?? ''),
  customerName: typeof record.customerName === 'string' ? record.customerName : '',
  providerId: record.providerId ? String(record.providerId) : undefined,
  providerName: record.providerName ? String(record.providerName) : undefined,
  service: typeof record.serviceName === 'string' ? record.serviceName : '',
  serviceCategory: typeof record.serviceCategory === 'string' ? record.serviceCategory : '',
  scheduledDate: safeDate(record.scheduledDate),
  status: apiStatusToBookingStatus[record.status as BookingStatus] ?? 'Pending',
  description: typeof record.requirements === 'string'
    ? record.requirements
    : typeof record.specialInstructions === 'string'
      ? record.specialInstructions
      : undefined,
  address: formatAddress(record.address),
  location: toLocation(record.location),
  price: (() => {
    const pricingTotal = toPricing(record.pricing)?.total;
    if (typeof pricingTotal === 'number') return pricingTotal;
    const maybeNumber = typeof record.price === 'number' ? record.price : Number(record.price);
    return Number.isFinite(maybeNumber) ? maybeNumber : undefined;
  })(),
  pricing: toPricing(record.pricing),
  createdAt: safeDate(record.createdAt),
  updatedAt: record.updatedAt ? safeDate(record.updatedAt) : undefined,
  dispute: toDispute(record.dispute),
});

export const BookingService = {
  async getBookings(options: PaginationOptions = {}): Promise<PaginatedResult<Booking>> {
    const { status, startDate, endDate } = options;
    if (!db) return { data: [], total: 0 };
    try {
      let q = query(collection(db, 'bookings'), orderBy('createdAt', 'desc'));

      if (status && status !== 'All') {
        const apiStatus = bookingStatusToApiStatus[status as BookingStatus];
        if (apiStatus) q = query(q, where('status', '==', apiStatus));
      }

      if (startDate) {
        q = query(q, where('createdAt', '>=', Timestamp.fromDate(startDate)));
      }

      if (endDate) {
        // Set end date to end of day if it's the same as start date or just generic date
        const endOfDay = new Date(endDate);
        endOfDay.setHours(23, 59, 59, 999);
        q = query(q, where('createdAt', '<=', Timestamp.fromDate(endOfDay)));
      }

      q = query(q, limit(50));
      const snapshot = await getDocs(q);
      const bookings: Booking[] = snapshot.docs.map(doc => {
        const data = doc.data();
        return mapBookingRecord({ ...data, id: doc.id });
      });
      return { data: bookings, total: bookings.length };
    } catch (error) {
      console.error('Error fetching bookings:', error);
      throw error;
    }
  },

  async getUserBookings(userId: string): Promise<Booking[]> {
    if (!db) return [];
    try {
      const q = query(
        collection(db, 'bookings'),
        where('customerId', '==', userId),
        orderBy('createdAt', 'desc')
      );
      const snapshot = await getDocs(q);
      return snapshot.docs.map(doc => mapBookingRecord({ ...doc.data(), id: doc.id }));
    } catch (error) {
      console.error('Error fetching user bookings:', error);
      return [];
    }
  },

  async getAllBookings(): Promise<Booking[]> {
    const { data } = await this.getBookings({ fetchAll: true, page: 0, pageSize: 500 });
    return data;
  },

  subscribeToBookings(callback: (bookings: Booking[]) => void): (() => void) {

    let isActive = true;
    const fetchAndNotify = async () => {
      try {
        const { data } = await BookingService.getBookings({ fetchAll: true, page: 0, pageSize: 500 });
        if (isActive) callback(data);
      } catch (error) {
        console.error('Failed to refresh bookings:', error);
      }
    };
    fetchAndNotify();
    const interval = setInterval(fetchAndNotify, 30000);
    return () => { isActive = false; clearInterval(interval); };
  },

  async getAvailableProviders(serviceCategory: string): Promise<AvailableProvider[]> {
    if (!db) throw new Error('Firestore not initialized');
    const providersQuery = query(
      collection(db, 'providers'),
      where('serviceCategory', '==', serviceCategory),
      where('status', '==', 'Active'),
      where('isOnline', '==', true),
    );
    const querySnapshot = await getDocs(providersQuery);
    return querySnapshot.docs.map((snapshot) => {
      const data = snapshot.data();
      return {
        id: snapshot.id,
        name: data.name,
        serviceCategory: data.serviceCategory,
        averageRating: data.averageRating ?? 0,
        isOnline: data.isOnline ?? false,
        status: data.status,
      } satisfies AvailableProvider;
    });
  },

  async assignProvider(bookingId: string, providerId: string, providerName: string): Promise<void> {

    if (!db) throw new Error('Firestore not initialized');
    const now = Timestamp.now();
    const bookingRef = doc(db, 'bookings', bookingId);
    const bookingSnapshot = await getDoc(bookingRef);
    const bookingData = bookingSnapshot.exists() ? bookingSnapshot.data() : null;

    const batch = writeBatch(db);
    batch.update(bookingRef, {
      providerId,
      providerName,
      status: 'confirmed',
      updatedAt: now,
    });

    const existingOffersSnapshot = await getDocs(collection(db, 'bookings', bookingId, 'job_offers'));
    for (const offerDoc of existingOffersSnapshot.docs) {
      if (offerDoc.id === providerId) {
        continue;
      }
      const offerData = offerDoc.data();
      if (offerData.status === 'PENDING') {
        batch.set(
          offerDoc.ref,
          {
            status: 'EXPIRED',
            updatedAt: now,
            expiredAt: now,
            expiredReason: 'reassigned_by_admin',
          },
          { merge: true },
        );
      }
    }

    const offerRef = doc(db, 'bookings', bookingId, 'job_offers', providerId);
    batch.set(
      offerRef,
      {
        providerId,
        status: 'PENDING',
        source: 'admin_assignment',
        createdAt: now,
        updatedAt: now,
        expiresAt: Timestamp.fromMillis(now.toMillis() + 10 * 60 * 1000),
      },
      { merge: true },
    );

    const serviceName =
      typeof bookingData?.serviceName === 'string' && bookingData.serviceName.trim().length > 0
        ? bookingData.serviceName.trim()
        : 'new job';

    const notificationRef = doc(collection(db, 'notifications'));
    batch.set(notificationRef, {
      userId: providerId,
      targetCollection: 'providers',
      type: 'job_offer',
      title: 'New Job Assignment',
      body: `You have been assigned ${serviceName}.`,
      message: `You have been assigned ${serviceName}.`,
      metadata: {
        type: 'job_offer',
        bookingId,
        orderId: bookingId,
        deepLink: '/jobs',
        source: 'admin_assignment',
      },
      data: {
        type: 'job_offer',
        bookingId,
        orderId: bookingId,
      },
      channels: {
        inApp: true,
        push: true,
      },
      isRead: false,
      createdAt: now,
      updatedAt: now,
    });

    await batch.commit();
  },

  async updateStatus(bookingId: string, status: BookingStatus): Promise<void> {

    if (!db) throw new Error('Firestore not initialized');
    const apiStatus = bookingStatusToApiStatus[status] ?? 'pending';
    await updateDoc(doc(db, 'bookings', bookingId), {
      status: apiStatus,
      updatedAt: Timestamp.now(),
    });
  },

  async addAdminNote(bookingId: string, note: string): Promise<void> {

    if (!db) throw new Error('Firestore not initialized');
    const user = auth?.currentUser;
    await addDoc(collection(db, 'bookings', bookingId, 'adminNotes'), {
      note,
      adminId: user?.uid || 'current-admin-id',
      adminName: user?.displayName || 'Admin',
      timestamp: Timestamp.now(),
    });
  },

  async resolveDispute(bookingId: string, resolution: string): Promise<void> {

    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'bookings', bookingId), {
      'dispute.status': 'Resolved',
      'dispute.resolution': resolution,
      'dispute.resolvedAt': Timestamp.now(),
      'dispute.resolvedBy': auth?.currentUser?.uid || 'current-admin-id',
      updatedAt: Timestamp.now(),
    });
  },

  async getBookingNotes(bookingId: string): Promise<Array<{ id: string; adminName?: string; note: string; timestamp: Date }>> {
    if (!db) return [];
    try {
      const q = query(collection(db, 'bookings', bookingId, 'adminNotes'), orderBy('timestamp', 'desc'));
      const snapshot = await getDocs(q);
      return snapshot.docs.map(docSnap => {
        const data = docSnap.data();
        const note = typeof data.note === 'string' ? data.note : '';
        const adminName = typeof data.adminName === 'string' ? data.adminName : undefined;
        const ts = data.timestamp && typeof data.timestamp === 'object' && 'toDate' in data.timestamp
          ? (data.timestamp as { toDate: () => Date }).toDate()
          : new Date();
        return {
          id: docSnap.id,
          adminName,
          note,
          timestamp: ts,
        };
      });
    } catch (e) {
      console.warn('Failed to fetch booking notes', e);
      return [];
    }
  },

  async getBookingTimeline(bookingId: string): Promise<Array<{ id: string; status: string; description: string; timestamp: Date; actor?: string }>> {
    if (!db) return [];
    try {
      // 1. Try fetching dedicated timeline collection if it exists
      const timelineRef = collection(db, 'bookings', bookingId, 'timeline');
      const snapshot = await getDocs(query(timelineRef, orderBy('timestamp', 'desc')));
      if (!snapshot.empty) {
        return snapshot.docs.map(d => {
          const data = d.data();
          const timestamp = data.timestamp && typeof data.timestamp === 'object' && 'toDate' in data.timestamp
            ? (data.timestamp as { toDate: () => Date }).toDate()
            : new Date();
          return {
            id: String(data.id ?? d.id),
            status: typeof data.status === 'string' ? data.status : 'Unknown',
            description: typeof data.description === 'string' ? data.description : '',
            actor: typeof data.actor === 'string' ? data.actor : undefined,
            timestamp,
          };
        });
      }

      // 2. Fallback: Infer from booking document (simplified)
      const docRef = doc(db, 'bookings', bookingId);
      const snapshotDoc = await getDoc(docRef);
      if (!snapshotDoc.exists()) return [];

      const data = snapshotDoc.data();
      const events: Array<{ id: string; status: string; description: string; timestamp: Date; actor?: string }> = [];

      // Created
      if (data.createdAt) {
        events.push({
          id: 'evt_created',
          status: 'Created',
          description: 'Booking request created',
          timestamp: data.createdAt.toDate ? data.createdAt.toDate() : new Date(data.createdAt as string | number | Date),
          actor: data.customerName || 'Customer'
        });
      }

      // Status-based inference (this is approximate if we don't store history)
      if (data.status === 'confirmed' || data.status === 'in_progress' || data.status === 'completed') {
        events.push({
          id: 'evt_confirmed',
          status: 'Confirmed',
          description: 'Provider assigned and booking confirmed',
          timestamp: data.updatedAt?.toDate ? data.updatedAt.toDate() : new Date(), // Approximate
          actor: 'System'
        });
      }

      if (data.status === 'completed') {
        events.push({
          id: 'evt_completed',
          status: 'Completed',
          description: 'Service completed successfully',
          timestamp: data.updatedAt?.toDate ? data.updatedAt.toDate() : new Date(),
          actor: data.providerName || 'Provider'
        });
      }

      // Ensure at least one event exists if we have data
      if (events.length === 0 && data.createdAt) {
        const createdAtDate = data.createdAt.toDate ? data.createdAt.toDate() : new Date(data.createdAt as string | number | Date);
        events.push({
          id: 'evt_created_fallback',
          status: 'Created',
          description: 'Booking initialized',
          timestamp: createdAtDate,
          actor: 'System'
        });
      }

      return events.sort((a, b) => b.timestamp.getTime() - a.timestamp.getTime());

    } catch (e) {
      console.warn('Error generating timeline', e);
      return [];
    }
  },
};

export type DisputeStatus = 'Pending' | 'In Review' | 'Resolved' | 'Refund Issued';

export interface UpdateDisputePayload {
  status: DisputeStatus;
  notes?: string;
}

export interface IssueRefundPayload {
  amount: number;
  notes?: string;
}

export interface Dispute {
  id: string;
  bookingId: string;
  customerName: string;
  providerName: string;
  issueType: string;
  status: DisputeStatus;
  description?: string;
  resolutionNotes?: string;
  evidenceUrls?: string[];
  totalAmount?: number;
  refundAmount?: number;
  requestedAt: Date;
  createdAt: Date;
}

export const DisputeService = {
  async getDisputes(options: PaginationOptions = {}): Promise<PaginatedResult<Dispute>> {
    const { status, search } = options;
    if (!db) return { data: [], total: 0 };
    try {
      let q = query(collection(db, 'disputes'), orderBy('createdAt', 'desc'));

      if (status && status !== 'all') {
        q = query(q, where('status', '==', status));
      }

      q = query(q, limit(50));

      const snapshot = await getDocs(q);
      const disputes: Dispute[] = snapshot.docs.map(doc => {
        const data = doc.data();
        return {
          id: doc.id,
          bookingId: data.bookingId || '',
          customerName: data.customerName || 'Unknown',
          providerName: data.providerName || 'Unknown',
          issueType: data.issueType || 'General',
          status: data.status || 'Pending',
          description: data.description,
          resolutionNotes: data.resolutionNotes,
          evidenceUrls: data.evidenceUrls,
          totalAmount: data.totalAmount,
          refundAmount: data.refundAmount,
          requestedAt: data.createdAt ? new Date(data.createdAt.toDate ? data.createdAt.toDate() : data.createdAt) : new Date(),
          createdAt: data.createdAt ? new Date(data.createdAt.toDate ? data.createdAt.toDate() : data.createdAt) : new Date(),
        };
      });

      let filteredData = disputes;
      if (search) {
        const lowerSearch = search.toLowerCase();
        filteredData = disputes.filter(d =>
          d.bookingId.toLowerCase().includes(lowerSearch) ||
          d.customerName.toLowerCase().includes(lowerSearch) ||
          d.providerName.toLowerCase().includes(lowerSearch)
        );
      }

      return { data: filteredData, total: filteredData.length };
    } catch (error) {
      console.error('Error fetching disputes:', error);
      throw error;
    }
  },

  async updateDispute(disputeId: string, payload: UpdateDisputePayload): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'disputes', disputeId), {
      status: payload.status,
      resolutionNotes: payload.notes,
      updatedAt: Timestamp.now(),
    });
  },

  async issueRefund(disputeId: string, payload: IssueRefundPayload): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await updateDoc(doc(db, 'disputes', disputeId), {
      status: 'Refund Issued',
      refundAmount: payload.amount,
      resolutionNotes: payload.notes,
      resolvedAt: Timestamp.now(),
      updatedAt: Timestamp.now(),
    });
  },

  async deleteDispute(disputeId: string): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    await deleteDoc(doc(db, 'disputes', disputeId));
  },
};

export interface AdminProfile {
  displayName: string;
  title?: string;
  email: string;
  phone?: string;
  location?: string;
  bio?: string;
  availability?: string;
  photoUrl?: string;
  preferences: {
    digestSchedule: 'daily' | 'weekly' | 'monthly';
    language: string;
    timezone: string;
    notifications: {
      email: boolean;
      push: boolean;
      sms: boolean;
      slack?: boolean;
    };
  };
  links: {
    website?: string;
    linkedin?: string;
    twitter?: string;
  };
  lastUpdated?: string;
  updatedBy?: string;
}

export const AdminProfileService = {
  async getProfile(): Promise<AdminProfile> {
    if (!db) {
      return {
        displayName: 'Admin User',
        email: auth?.currentUser?.email || 'admin@homigoe.com',
        preferences: {
          digestSchedule: 'daily',
          language: 'en',
          timezone: 'UTC',
          notifications: { email: true, push: true, sms: false }
        },
        links: {}
      };
    }

    const docRef = doc(db, 'adminProfiles', 'default');
    const snapshot = await getDoc(docRef);

    if (snapshot.exists()) {
      return snapshot.data() as AdminProfile;
    } else {
      return {
        displayName: 'Admin User',
        email: auth?.currentUser?.email || 'admin@homigoe.com',
        preferences: {
          digestSchedule: 'daily',
          language: 'en',
          timezone: 'UTC',
          notifications: { email: true, push: true, sms: false }
        },
        links: {}
      };
    }
  },

  async updateProfile(data: AdminProfile): Promise<AdminProfile> {
    if (!db) throw new Error('Firestore not initialized');

    const docRef = doc(db, 'adminProfiles', 'default');
    const updatedData = {
      ...data,
      lastUpdated: new Date().toISOString(),
      updatedBy: auth?.currentUser?.email || 'Admin',
    };

    await setDoc(docRef, updatedData, { merge: true });
    return updatedData;
  }
};

export interface SystemSettings {
  company: {
    name: string;
    email: string;
    phone: string;
    address: string;
    businessHours: string;
  };
  platform: {
    serviceCommission: number;
    minBookingAmount: number;
    cancellationCharge: number;
    maxServiceRadius: number;
  };
  notifications: {
    email: boolean;
    sms: boolean;
    push: boolean;
    bookingAlerts: boolean;
  };
  security: {
    twoFactorAuth: boolean;
    sessionTimeout: number;
  };
  localization: {
    language: string;
    timeZone: string;
    currency: string;
    dateFormat: string;
  };
  seasonal: {
    themeMode: SeasonalThemeMode;
    snowEnabled: boolean;
  };
}

export const SettingsService = {
  async getSettings(): Promise<SystemSettings> {
    const defaultSettings: SystemSettings = {
      company: {
        name: '',
        email: '',
        phone: '',
        address: '',
        businessHours: '9 AM - 6 PM',
      },
      platform: {
        serviceCommission: 15,
        minBookingAmount: 100,
        cancellationCharge: 10,
        maxServiceRadius: 25,
      },
      notifications: {
        email: true,
        sms: true,
        push: true,
        bookingAlerts: true,
      },
      security: {
        twoFactorAuth: false,
        sessionTimeout: 30,
      },
      localization: {
        language: 'English',
        timeZone: 'IST',
        currency: 'INR',
        dateFormat: 'DD/MM/YYYY',
      },
      seasonal: {
        themeMode: 'standard',
        snowEnabled: false,
      },
    };

    if (!db) return defaultSettings;

    try {
      const docRef = doc(db, 'settings', 'system');
      const snapshot = await getDoc(docRef);
      if (snapshot.exists()) {
        const data = snapshot.data();
        return {
          ...defaultSettings,
          ...data,
          seasonal: {
            ...defaultSettings.seasonal,
            ...(data?.seasonal || {}),
          },
        } as SystemSettings;
      }
      return defaultSettings;
    } catch (error) {
      console.error('Error fetching settings:', error);
      return defaultSettings;
    }
  },

  async updateSettings(settings: SystemSettings): Promise<void> {
    if (!db) throw new Error('Firestore not initialized');
    const docRef = doc(db, 'settings', 'system');
    await setDoc(docRef, settings, { merge: true });
  },
};
