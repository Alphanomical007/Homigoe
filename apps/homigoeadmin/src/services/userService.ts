import {
  collection,
  getDocs,
  doc,
  updateDoc,
  setDoc,
  query,
  where,
  Timestamp,
} from 'firebase/firestore';
import { auth, checkDemoMode, db } from '@/lib/firebase';

const API_BASE = '/api';

// Local cache keys for offline/demo support
const SETTINGS_CACHE_KEY = 'homigo-admin-settings-cache';
const PROFILE_CACHE_KEY = 'homigo-admin-profile-cache';

export interface PaginationOptions {
  page?: number;
  pageSize?: number;
  search?: string;
  sortField?: string;
  sortOrder?: 'asc' | 'desc';
  fetchAll?: boolean;
  status?: string;
}

export interface PaginatedResult<T> {
  data: T[];
  total: number;
}

const buildQueryString = (options: PaginationOptions = {}): string => {
  const params = new URLSearchParams();

  if (typeof options.page === 'number') params.set('page', `${options.page}`);
  if (typeof options.pageSize === 'number') params.set('pageSize', `${options.pageSize}`);
  if (options.search) params.set('search', options.search);
  if (options.sortField) params.set('sortField', options.sortField);
  if (options.sortOrder) params.set('sortOrder', options.sortOrder);
  if (options.fetchAll) params.set('all', 'true');
  if (options.status) params.set('status', options.status);

  const queryString = params.toString();
  return queryString ? `?${queryString}` : '';
};

const parseErrorResponse = async (response: Response): Promise<string> => {
  try {
    const data = await response.json();
    if (data && typeof data.message === 'string') {
      return data.message;
    }
  } catch (error) {
    console.error('Failed to parse error response:', error);
  }

  return response.statusText || 'Unexpected error';
};

const getIdToken = async (forceRefresh = false): Promise<string | null> => {
  if (checkDemoMode()) {
    return 'demo-token';
  }

  const currentUser = auth?.currentUser;
  if (!currentUser) {
    return null;
  }

  try {
    return await currentUser.getIdToken(forceRefresh);
  } catch (error) {
    console.error('Failed to get ID token:', error);
    return null;
  }
};

const fetchWithAuth = async <T>(endpoint: string, init: RequestInit = {}, retry = true): Promise<T> => {
  if (checkDemoMode()) {
    throw new Error('API requests are unavailable in demo mode');
  }

  let token = await getIdToken();

  if (!token) {
    throw new Error('Missing authentication token');
  }

  const headers = new Headers(init.headers ?? undefined);
  headers.set('Authorization', `Bearer ${token}`);

  if (init.body && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json');
  }

  const response = await fetch(endpoint, { ...init, headers });

  if (response.status === 401 && retry) {
    token = await getIdToken(true);
    if (!token) {
      throw new Error('Authentication expired. Please sign in again.');
    }

    headers.set('Authorization', `Bearer ${token}`);
    const retryResponse = await fetch(endpoint, { ...init, headers });

    if (!retryResponse.ok) {
      throw new Error(await parseErrorResponse(retryResponse));
    }

    return retryResponse.json() as Promise<T>;
  }

  if (!response.ok) {
    throw new Error(await parseErrorResponse(response));
  }

  if (response.status === 204) {
    return undefined as T;
  }

  return response.json() as Promise<T>;
};

const readCache = <T>(key: string): T | null => {
  if (typeof window === 'undefined') {
    return null;
  }
  try {
    const raw = window.localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as T) : null;
  } catch (error) {
    console.warn(`Failed to read cache for ${key}:`, error);
    return null;
  }
};

const writeCache = <T>(key: string, value: T): void => {
  if (typeof window === 'undefined') {
    return;
  }
  try {
    window.localStorage.setItem(key, JSON.stringify(value));
  } catch (error) {
    console.warn(`Failed to write cache for ${key}:`, error);
  }
};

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

interface ApiUserRecord {
  id: string;
  name: string;
  email: string;
  signupDate: string;
  isActive: boolean;
  phone?: string;
  address?: string;
  photoURL?: string;
  totalBookings?: number;
  totalSpent?: number;
  lastBooking?: string;
}

const mapUserRecord = (record: ApiUserRecord): User => ({
  id: record.id,
  name: record.name,
  email: record.email,
  signupDate: new Date(record.signupDate),
  isActive: Boolean(record.isActive),
  phone: record.phone,
  address: record.address,
  photoURL: record.photoURL,
  totalBookings: record.totalBookings,
  totalSpent: record.totalSpent,
  lastBooking: record.lastBooking ? new Date(record.lastBooking) : undefined,
});

export const UserService = {
  async getUsers(options: PaginationOptions = {}): Promise<PaginatedResult<User>> {
    try {
      const response = await fetchWithAuth<{ data: ApiUserRecord[]; total: number }>(
        `${API_BASE}/users${buildQueryString(options)}`,
      );

      return {
        data: response.data.map(mapUserRecord),
        total: response.total,
      };
    } catch (error) {
      console.error('Error fetching users:', error);
      throw error;
    }
  },

  async getAllUsers(): Promise<User[]> {
    const { data } = await this.getUsers({ fetchAll: true, page: 0, pageSize: 1000 });
    return data;
  },

  async deactivateUser(userId: string): Promise<void> {
    await fetchWithAuth(`${API_BASE}/users/${userId}`, {
      method: 'PATCH',
      body: JSON.stringify({ isActive: false }),
    });
  },

  async activateUser(userId: string): Promise<void> {
    await fetchWithAuth(`${API_BASE}/users/${userId}`, {
      method: 'PATCH',
      body: JSON.stringify({ isActive: true }),
    });
  },

  async updateUser(userId: string, data: Partial<User>): Promise<void> {
    await fetchWithAuth(`${API_BASE}/users/${userId}`, {
      method: 'PATCH',
      body: JSON.stringify({ ...data }),
    });
  },

  async addUserNote(userId: string, note: string): Promise<void> {
    await fetchWithAuth(`${API_BASE}/users/${userId}/notes`, {
      method: 'POST',
      body: JSON.stringify({ note }),
    });
  },

  async getUserNotes(userId: string): Promise<AdminNote[]> {
    const response = await fetchWithAuth<{ data: ApiAdminNoteRecord[] }>(`${API_BASE}/users/${userId}/notes`);
    return response.data.map((note) => ({
      id: note.id,
      adminName: note.adminName,
      note: note.note,
      timestamp: new Date(note.timestamp),
    }));
  },

  async bulkActivateUsers(userIds: string[]): Promise<void> {
    const promises = userIds.map(id => this.activateUser(id));
    await Promise.all(promises);
  },

  async bulkDeactivateUsers(userIds: string[]): Promise<void> {
    const promises = userIds.map(id => this.deactivateUser(id));
    await Promise.all(promises);
  },
};

export interface AdminNote {
  id: string;
  adminName: string;
  note: string;
  timestamp: Date;
}

interface ApiAdminNoteRecord {
  id: string;
  adminName: string;
  note: string;
  timestamp: string;
}

export interface Provider {
  id: string;
  name: string;
  serviceCategory: string;
  averageRating: number;
  status: 'Pending Approval' | 'Active' | 'Rejected' | 'Suspended';
  email: string;
  phone?: string;
  description?: string;
  joinDate: Date;
}

interface ApiProviderRecord {
  id: string;
  name: string;
  serviceCategory: string;
  averageRating: number;
  status: Provider['status'];
  email: string;
  phone?: string;
  description?: string;
  joinDate: string;
}

const mapProviderRecord = (record: ApiProviderRecord): Provider => ({
  id: record.id,
  name: record.name,
  serviceCategory: record.serviceCategory,
  averageRating: typeof record.averageRating === 'number' ? record.averageRating : 0,
  status: record.status,
  email: record.email,
  phone: record.phone,
  description: record.description,
  joinDate: new Date(record.joinDate),
});

export const ProviderService = {
  async getProviders(options: PaginationOptions = {}): Promise<PaginatedResult<Provider>> {
    const response = await fetchWithAuth<{ data: ApiProviderRecord[]; total: number }>(
      `${API_BASE}/providers${buildQueryString(options)}`
    );
    return {
      data: response.data.map(mapProviderRecord),
      total: response.total,
    };
  },

  async approveProvider(providerId: string, notes?: string): Promise<void> {
    await fetchWithAuth(`${API_BASE}/providers/${providerId}`, {
      method: 'PATCH',
      body: JSON.stringify({ status: 'Active', notes }),
    });
  },

  async rejectProvider(providerId: string, reason: string, details?: string): Promise<void> {
    await fetchWithAuth(`${API_BASE}/providers/${providerId}`, {
      method: 'PATCH',
      body: JSON.stringify({ status: 'Rejected', rejectionReason: reason, rejectionDetails: details }),
    });
  },

  async suspendProvider(providerId: string): Promise<void> {
    await fetchWithAuth(`${API_BASE}/providers/${providerId}`, {
      method: 'PATCH',
      body: JSON.stringify({ status: 'Suspended' }),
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

interface ApiServiceRecord {
  id: string;
  name: string;
  description: string;
  basePrice: number;
  icon?: string | null;
  isActive: boolean;
  category: string;
  createdAt: string;
  updatedAt?: string;
}

const mapServiceRecord = (record: ApiServiceRecord): ServiceItem => ({
  id: record.id,
  name: record.name,
  description: record.description,
  basePrice: Number(record.basePrice) || 0,
  icon: record.icon ?? undefined,
  isActive: Boolean(record.isActive),
  category: record.category,
  createdAt: new Date(record.createdAt),
  updatedAt: record.updatedAt ? new Date(record.updatedAt) : undefined,
});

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
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    const response = await fetchWithAuth<{ data: ApiServiceRecord[]; total: number }>(
      `${API_BASE}/services${buildQueryString(options)}`,
    );

    return {
      data: response.data.map(mapServiceRecord),
      total: response.total,
    };
  },

  async createService(payload: ServicePayload): Promise<ServiceItem> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    const response = await fetchWithAuth<{ data: ApiServiceRecord }>(`${API_BASE}/services`, {
      method: 'POST',
      body: JSON.stringify(payload),
    });

    return mapServiceRecord(response.data);
  },

  async updateService(serviceId: string, payload: Partial<ServicePayload>): Promise<void> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    await fetchWithAuth(`${API_BASE}/services/${serviceId}`, {
      method: 'PATCH',
      body: JSON.stringify(payload),
    });
  },

  async deleteService(serviceId: string): Promise<void> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    await fetchWithAuth(`${API_BASE}/services/${serviceId}`, {
      method: 'DELETE',
    });
  },
};

export interface Booking {
  id: string;
  customerId: string;
  customerName: string;
  providerId?: string;
  providerName?: string;
  service: string;
  serviceCategory: string;
  scheduledDate: Date;
  status: 'Pending' | 'Active' | 'In Progress' | 'Completed' | 'Canceled';
  description?: string;
  address: string;
  price?: number;
  createdAt: Date;
  updatedAt?: Date;
}

export interface AvailableProvider {
  id: string;
  name: string;
  serviceCategory: string;
  averageRating: number;
  isOnline: boolean;
  status: string;
}

type ApiBookingStatus = 'pending' | 'confirmed' | 'in_progress' | 'completed' | 'cancelled';

interface ApiBookingRecord {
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
  status: ApiBookingStatus;
  paymentStatus: 'pending' | 'paid' | 'refunded';
  scheduledDate: string;
  scheduledTimeSlot?: string;
  completedAt?: string | null;
  address?: {
    street?: string;
    city?: string;
    state?: string;
    zipCode?: string;
    country?: string;
  };
  pricing?: {
    basePrice?: number;
    additionalCharges?: Array<{ name: string; amount: number }>;
    subtotal?: number;
    tax?: number;
    discount?: number;
    total?: number;
    currency?: string;
  };
  requirements?: string;
  specialInstructions?: string;
  createdAt: string;
  updatedAt: string;
}

const apiStatusToBookingStatus: Record<ApiBookingStatus, Booking['status']> = {
  pending: 'Pending',
  confirmed: 'Active',
  in_progress: 'In Progress',
  completed: 'Completed',
  cancelled: 'Canceled',
};

const bookingStatusToApiStatus: Record<Booking['status'], ApiBookingStatus> = {
  Pending: 'pending',
  Active: 'confirmed',
  'In Progress': 'in_progress',
  Completed: 'completed',
  Canceled: 'cancelled',
};

const formatAddress = (address?: ApiBookingRecord['address']): string => {
  if (!address) {
    return '';
  }

  const parts = [address.street, address.city, address.state, address.zipCode, address.country]
    .map((part) => (part ?? '').trim())
    .filter(Boolean);

  return parts.join(', ');
};

const mapBookingRecord = (record: ApiBookingRecord): Booking => ({
  id: record.id,
  customerId: record.customerId,
  customerName: record.customerName,
  providerId: record.providerId || undefined,
  providerName: record.providerName || undefined,
  service: record.serviceName,
  serviceCategory: record.serviceCategory,
  scheduledDate: new Date(record.scheduledDate),
  status: apiStatusToBookingStatus[record.status] ?? 'Pending',
  description: record.requirements || record.specialInstructions || undefined,
  address: formatAddress(record.address),
  price: record.pricing?.total ?? record.pricing?.subtotal ?? undefined,
  createdAt: new Date(record.createdAt),
  updatedAt: record.updatedAt ? new Date(record.updatedAt) : undefined,
});

export const BookingService = {
  async getBookings(options: PaginationOptions = {}): Promise<PaginatedResult<Booking>> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    const response = await fetchWithAuth<{ data: ApiBookingRecord[]; total: number }>(
      `${API_BASE}/bookings${buildQueryString(options)}`,
    );

    return {
      data: response.data.map(mapBookingRecord),
      total: response.total,
    };
  },

  async getAllBookings(): Promise<Booking[]> {
    const { data } = await this.getBookings({ fetchAll: true, page: 0, pageSize: 500 });
    return data;
  },

  subscribeToBookings(callback: (bookings: Booking[]) => void): (() => void) {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    let isActive = true;

    const fetchAndNotify = async () => {
      try {
        const { data } = await BookingService.getBookings({ fetchAll: true, page: 0, pageSize: 500 });
        if (isActive) {
          callback(data);
        }
      } catch (error) {
        console.error('Failed to refresh bookings:', error);
      }
    };

    fetchAndNotify();
    const interval = setInterval(fetchAndNotify, 30000);

    return () => {
      isActive = false;
      clearInterval(interval);
    };
  },

  async getAvailableProviders(serviceCategory: string): Promise<AvailableProvider[]> {
    if (!db) {
      throw new Error('Firestore not initialized');
    }

    const providersCollection = collection(db, 'providers');
    const providersQuery = query(
      providersCollection,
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
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    await fetchWithAuth(`${API_BASE}/bookings`, {
      method: 'PATCH',
      body: JSON.stringify({
        id: bookingId,
        providerId,
        providerName,
        status: 'confirmed',
      }),
    });
  },

  async updateStatus(bookingId: string, status: Booking['status']): Promise<void> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    const apiStatus = bookingStatusToApiStatus[status] ?? 'pending';

    await fetchWithAuth(`${API_BASE}/bookings`, {
      method: 'PATCH',
      body: JSON.stringify({
        id: bookingId,
        status: apiStatus,
      }),
    });
  },

  async addAdminNote(bookingId: string, note: string): Promise<void> {
    if (checkDemoMode()) {

      // In demo mode, just log the note
      return;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    // TODO: Replace with secure backend API when available
    const noteRef = doc(collection(db, 'orders', bookingId, 'adminNotes'));
    await setDoc(noteRef, {
      note,
      adminId: 'current-admin-id', // TODO: Get from auth context
      adminName: 'Admin', // TODO: Get from auth context
      timestamp: Timestamp.now(),
    });


  },

  async resolveDispute(bookingId: string, resolution: string): Promise<void> {
    if (checkDemoMode()) {

      // In demo mode, just log the resolution
      return;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    // TODO: Update dispute status when backend structure is ready
    const bookingRef = doc(db, 'orders', bookingId);
    await updateDoc(bookingRef, {
      'dispute.status': 'Resolved',
      'dispute.resolution': resolution,
      'dispute.resolvedAt': Timestamp.now(),
      'dispute.resolvedBy': 'current-admin-id', // TODO: Get from auth context
      updatedAt: Timestamp.now(),
    });


  },
};

export type DisputeStatus = 'Pending' | 'In Review' | 'Resolved' | 'Refund Issued';

export interface Dispute {
  id: string;
  bookingId: string;
  customerName: string;
  providerName: string;
  issueType: string;
  description: string;
  status: DisputeStatus;
  requestedAt: Date;
  totalAmount: number;
  refundAmount?: number;
  resolutionNotes?: string;
  evidenceUrls?: string[];
  updatedAt?: Date;
}

interface ApiDisputeRecord {
  id: string;
  bookingId: string;
  customerName: string;
  providerName: string;
  issueType?: string;
  description?: string;
  status: DisputeStatus;
  requestedAt: string;
  totalAmount?: number;
  refundAmount?: number;
  resolutionNotes?: string;
  evidenceUrls?: string[];
  updatedAt?: string;
}

const mapDisputeRecord = (record: ApiDisputeRecord): Dispute => ({
  id: record.id,
  bookingId: record.bookingId,
  customerName: record.customerName,
  providerName: record.providerName,
  issueType: record.issueType ?? 'General',
  description: record.description ?? '',
  status: record.status,
  requestedAt: new Date(record.requestedAt),
  totalAmount: Number(record.totalAmount ?? 0),
  refundAmount: typeof record.refundAmount === 'number' ? record.refundAmount : undefined,
  resolutionNotes: record.resolutionNotes,
  evidenceUrls: Array.isArray(record.evidenceUrls) ? record.evidenceUrls : undefined,
  updatedAt: record.updatedAt ? new Date(record.updatedAt) : undefined,
});

export interface UpdateDisputePayload {
  status: DisputeStatus;
  resolutionNotes?: string;
}

export interface IssueRefundPayload {
  amount: number;
  notes?: string;
}

export const DisputeService = {
  async getDisputes(options: PaginationOptions = {}): Promise<PaginatedResult<Dispute>> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    try {
      const response = await fetchWithAuth<{ data: ApiDisputeRecord[]; total: number }>(
        `${API_BASE}/disputes${buildQueryString(options)}`,
      );

      return {
        data: response.data.map(mapDisputeRecord),
        total: response.total,
      };
    } catch (error) {
      console.error('Error fetching disputes:', error);
      throw error;
    }
  },

  async updateDispute(disputeId: string, payload: UpdateDisputePayload): Promise<void> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    await fetchWithAuth(`${API_BASE}/disputes/${disputeId}`, {
      method: 'PATCH',
      body: JSON.stringify(payload),
    });
  },

  async issueRefund(disputeId: string, payload: IssueRefundPayload): Promise<void> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    await fetchWithAuth(`${API_BASE}/disputes/${disputeId}/refund`, {
      method: 'POST',
      body: JSON.stringify(payload),
    });
  },

  async deleteDispute(disputeId: string): Promise<void> {
    if (checkDemoMode()) {
      throw new Error('Demo mode is not supported. Please configure Firebase.');
    }

    await fetchWithAuth(`${API_BASE}/disputes/${disputeId}`, {
      method: 'DELETE',
    });
  },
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
}

type SettingsWithSource = SystemSettings & { __source?: 'remote' | 'cache' | 'demo' };

const DEFAULT_SYSTEM_SETTINGS: SystemSettings = {
  company: {
    name: 'Homigoe Services',
    email: 'admin@homigoe.com',
    phone: '+1 (555) 123-4567',
    address: '123 Admin St, Tech City',
    businessHours: 'Mon-Fri 9AM-6PM',
  },
  platform: {
    serviceCommission: 15,
    minBookingAmount: 25,
    cancellationCharge: 10,
    maxServiceRadius: 50,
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
    language: 'en',
    timeZone: 'UTC',
    currency: 'USD',
    dateFormat: 'MM/DD/YYYY',
  },
};

const mergeSettings = (base: SystemSettings, override?: Partial<SystemSettings>): SystemSettings => ({
  company: { ...base.company, ...(override?.company ?? {}) },
  platform: { ...base.platform, ...(override?.platform ?? {}) },
  notifications: { ...base.notifications, ...(override?.notifications ?? {}) },
  security: { ...base.security, ...(override?.security ?? {}) },
  localization: { ...base.localization, ...(override?.localization ?? {}) },
});

export const SettingsService = {
  async getSettings(): Promise<SettingsWithSource> {
    const cached = readCache<SystemSettings>(SETTINGS_CACHE_KEY);

    if (checkDemoMode()) {
      const merged = mergeSettings(DEFAULT_SYSTEM_SETTINGS, cached ?? undefined);
      writeCache(SETTINGS_CACHE_KEY, merged);
      return { ...merged, __source: cached ? 'cache' : 'demo' };
    }

    try {
      const response = await fetchWithAuth<{ data: SystemSettings }>(`${API_BASE}/settings`);
      const normalized = mergeSettings(DEFAULT_SYSTEM_SETTINGS, response.data);
      writeCache(SETTINGS_CACHE_KEY, normalized);
      return { ...normalized, __source: 'remote' };
    } catch (error) {
      console.error('Falling back to cached settings:', error);
      const fallback = mergeSettings(DEFAULT_SYSTEM_SETTINGS, cached ?? undefined);
      if (!cached) {
        writeCache(SETTINGS_CACHE_KEY, fallback);
      }
      return { ...fallback, __source: cached ? 'cache' : 'demo' };
    }
  },

  async updateSettings(settings: Partial<SystemSettings>): Promise<void> {
    const cached = readCache<SystemSettings>(SETTINGS_CACHE_KEY);

    if (checkDemoMode()) {
      const merged = mergeSettings(DEFAULT_SYSTEM_SETTINGS, mergeSettings(cached ?? DEFAULT_SYSTEM_SETTINGS, settings));
      writeCache(SETTINGS_CACHE_KEY, merged);
      return;
    }

    try {
      await fetchWithAuth(`${API_BASE}/settings`, {
        method: 'PATCH',
        body: JSON.stringify(settings),
      });
      const merged = mergeSettings(DEFAULT_SYSTEM_SETTINGS, mergeSettings(cached ?? DEFAULT_SYSTEM_SETTINGS, settings));
      writeCache(SETTINGS_CACHE_KEY, merged);
    } catch (error) {
      console.error('Failed to update settings remotely. Saving to cache instead:', error);
      const merged = mergeSettings(DEFAULT_SYSTEM_SETTINGS, mergeSettings(cached ?? DEFAULT_SYSTEM_SETTINGS, settings));
      writeCache(SETTINGS_CACHE_KEY, merged);
    }
  },
};

export interface AdminProfile {
  displayName: string;
  title: string;
  email: string;
  phone: string;
  location: string;
  bio: string;
  photoUrl?: string;
  availability: string;
  links: {
    website?: string;
    linkedin?: string;
    twitter?: string;
  };
  preferences: {
    notifications: {
      email: boolean;
      sms: boolean;
      push: boolean;
      digest: boolean;
    };
    language: string;
    timezone: string;
    digestSchedule: 'daily' | 'weekly' | 'monthly';
  };
  lastUpdated?: string;
  updatedBy?: string;
}

type AdminProfileWithSource = AdminProfile & { __source?: 'remote' | 'cache' | 'demo' };

const DEFAULT_ADMIN_PROFILE: AdminProfile = {
  displayName: 'Demo Admin',
  title: 'Operations Lead',
  email: 'admin@homigoe.com',
  phone: '+1 (555) 000-1111',
  location: 'Remote',
  bio: 'Keep the platform humming and providers supported.',
  photoUrl: undefined,
  availability: 'online',
  links: {
    website: 'https://homigoe.com',
    linkedin: 'https://linkedin.com/in/demo-admin',
    twitter: 'https://twitter.com/homigoe',
  },
  preferences: {
    notifications: {
      email: true,
      sms: true,
      push: true,
      digest: true,
    },
    language: 'en',
    timezone: 'UTC',
    digestSchedule: 'weekly',
  },
  lastUpdated: new Date().toISOString(),
  updatedBy: 'local-cache',
};

export const AdminProfileService = {
  async getProfile(): Promise<AdminProfileWithSource> {
    const cached = readCache<AdminProfile>(PROFILE_CACHE_KEY);

    if (checkDemoMode()) {
      const merged = { ...DEFAULT_ADMIN_PROFILE, ...(cached ?? {}) };
      writeCache(PROFILE_CACHE_KEY, merged);
      return { ...merged, __source: cached ? 'cache' : 'demo' };
    }

    try {
      const response = await fetchWithAuth<{ data: AdminProfile }>(`${API_BASE}/profile`);
      const profile = { ...DEFAULT_ADMIN_PROFILE, ...response.data };
      writeCache(PROFILE_CACHE_KEY, profile);
      return { ...profile, __source: 'remote' };
    } catch (error) {
      console.error('Falling back to cached profile:', error);
      const profile = { ...DEFAULT_ADMIN_PROFILE, ...(cached ?? {}) };
      if (!cached) {
        writeCache(PROFILE_CACHE_KEY, profile);
      }
      return { ...profile, __source: cached ? 'cache' : 'demo' };
    }
  },

  async updateProfile(payload: Partial<AdminProfile>): Promise<AdminProfileWithSource> {
    const cached = readCache<AdminProfile>(PROFILE_CACHE_KEY);

    if (checkDemoMode()) {
      const merged = { ...DEFAULT_ADMIN_PROFILE, ...(cached ?? {}), ...payload, lastUpdated: new Date().toISOString(), updatedBy: 'demo-admin' };
      writeCache(PROFILE_CACHE_KEY, merged);
      return { ...merged, __source: cached ? 'cache' : 'demo' };
    }

    try {
      const response = await fetchWithAuth<{ data: AdminProfile }>(`${API_BASE}/profile`, {
        method: 'PATCH',
        body: JSON.stringify(payload),
      });
      const profile = { ...DEFAULT_ADMIN_PROFILE, ...response.data };
      writeCache(PROFILE_CACHE_KEY, profile);
      return { ...profile, __source: 'remote' };
    } catch (error) {
      console.error('Failed to update profile remotely. Saving to cache instead:', error);
      const profile = { ...DEFAULT_ADMIN_PROFILE, ...(cached ?? {}), ...payload, lastUpdated: new Date().toISOString(), updatedBy: 'cache-write' };
      writeCache(PROFILE_CACHE_KEY, profile);
      return { ...profile, __source: cached ? 'cache' : 'demo' };
    }
  },
};
