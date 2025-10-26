import {
  collection,
  getDocs,
  doc,
  updateDoc,
  setDoc,
  query,
  orderBy,
  where,
  Timestamp,
  onSnapshot,
  QuerySnapshot,
  DocumentData,
  FirestoreError,
} from 'firebase/firestore';
import { auth, checkDemoMode, db } from '@/lib/firebase';

const API_BASE = '/api';
const DEFAULT_PAGE_SIZE = 20;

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

const normaliseString = (value?: string): string => (value ?? '').toLowerCase();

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

export interface User {
  id: string;
  name: string;
  email: string;
  signupDate: Date;
  isActive: boolean;
  phone?: string;
  address?: string;
}

interface ApiUserRecord {
  id: string;
  name: string;
  email: string;
  signupDate: string;
  isActive: boolean;
  phone?: string;
  address?: string;
}

const mapUserRecord = (record: ApiUserRecord): User => ({
  id: record.id,
  name: record.name,
  email: record.email,
  signupDate: new Date(record.signupDate),
  isActive: Boolean(record.isActive),
  phone: record.phone,
  address: record.address,
});

const demoUsers: User[] = [
  {
    id: 'user-1',
    name: 'John Doe',
    email: 'john.doe@example.com',
    signupDate: new Date('2024-01-15'),
    isActive: true,
    phone: '+1-555-0123',
  },
  {
    id: 'user-2',
    name: 'Jane Smith',
    email: 'jane.smith@example.com',
    signupDate: new Date('2024-02-20'),
    isActive: true,
    phone: '+1-555-0124',
  },
  {
    id: 'user-3',
    name: 'Bob Johnson',
    email: 'bob.johnson@example.com',
    signupDate: new Date('2024-03-10'),
    isActive: false,
    phone: '+1-555-0125',
  },
  {
    id: 'user-4',
    name: 'Alice Williams',
    email: 'alice.williams@example.com',
    signupDate: new Date('2024-03-25'),
    isActive: true,
    phone: '+1-555-0126',
  },
];

const applyUserListOptions = (items: User[], options: PaginationOptions = {}): PaginatedResult<User> => {
  const page = options.page ?? 0;
  const pageSize = options.pageSize ?? DEFAULT_PAGE_SIZE;
  const searchTerm = normaliseString(options.search);
  const sortField = options.sortField ?? 'signupDate';
  const sortOrder = options.sortOrder ?? 'desc';

  let filtered = [...items];

  if (searchTerm) {
    filtered = filtered.filter((user) =>
      [user.name, user.email, user.phone, user.address]
        .filter(Boolean)
        .some((value) => normaliseString(value).includes(searchTerm)),
    );
  }

  const multiplier = sortOrder === 'asc' ? 1 : -1;

  filtered.sort((a, b) => {
    switch (sortField) {
      case 'name':
        return normaliseString(a.name).localeCompare(normaliseString(b.name)) * multiplier;
      case 'email':
        return normaliseString(a.email).localeCompare(normaliseString(b.email)) * multiplier;
      case 'signupDate':
        return (a.signupDate.getTime() - b.signupDate.getTime()) * multiplier;
      case 'isActive':
        return (Number(a.isActive) - Number(b.isActive)) * multiplier;
      default:
        return a.id.localeCompare(b.id) * multiplier;
    }
  });

  if (options.fetchAll) {
    return { data: filtered, total: filtered.length };
  }

  const start = page * pageSize;
  const paginated = filtered.slice(start, start + pageSize);

  return {
    data: paginated,
    total: filtered.length,
  };
};

export const UserService = {
  async getUsers(options: PaginationOptions = {}): Promise<PaginatedResult<User>> {
    if (checkDemoMode()) {
      return applyUserListOptions(demoUsers, options);
    }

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
      return applyUserListOptions(demoUsers, options);
    }
  },

  async getAllUsers(): Promise<User[]> {
    const { data } = await this.getUsers({ fetchAll: true, page: 0, pageSize: 1000 });
    return data;
  },

  async deactivateUser(userId: string): Promise<void> {
    if (checkDemoMode()) {
      const user = demoUsers.find((item) => item.id === userId);
      if (user) {
        user.isActive = false;
      }
      return;
    }

    await fetchWithAuth(`${API_BASE}/users/${userId}`, {
      method: 'PATCH',
      body: JSON.stringify({ isActive: false }),
    });
  },

  async activateUser(userId: string): Promise<void> {
    if (checkDemoMode()) {
      const user = demoUsers.find((item) => item.id === userId);
      if (user) {
        user.isActive = true;
      }
      return;
    }

    await fetchWithAuth(`${API_BASE}/users/${userId}`, {
      method: 'PATCH',
      body: JSON.stringify({ isActive: true }),
    });
  },

  async updateUser(userId: string, data: Partial<User>): Promise<void> {
    if (checkDemoMode()) {
      const user = demoUsers.find((item) => item.id === userId);
      if (user) {
        Object.assign(user, data);
      }
      console.log(`User ${userId} updated with:`, data);
      return;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    const userRef = doc(db, 'users', userId);
    await updateDoc(userRef, {
      ...data,
      updatedAt: Timestamp.now(),
    });
  },

  async addUserNote(userId: string, note: string): Promise<void> {
    if (checkDemoMode()) {
      console.log(`Admin note added to user ${userId}:`, note);
      return;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    const noteRef = doc(collection(db, 'users', userId, 'adminNotes'));
    await setDoc(noteRef, {
      note,
      adminId: 'current-admin-id', // TODO: Get from auth context
      adminName: 'Admin', // TODO: Get from auth context
      timestamp: Timestamp.now(),
    });

    console.log(`Admin note added to user ${userId}:`, note);
  },
};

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

const demoProviders: Provider[] = [
  {
    id: 'provider-1',
    name: 'CleanPro Services',
    serviceCategory: 'Cleaning',
    averageRating: 4.5,
    status: 'Active',
    email: 'info@cleanpro.com',
    phone: '+1-555-0200',
    description: 'Professional cleaning services',
    joinDate: new Date('2024-01-10'),
  },
  {
    id: 'provider-2',
    name: 'HandyFix Solutions',
    serviceCategory: 'Repair & Maintenance',
    averageRating: 4.2,
    status: 'Pending Approval',
    email: 'contact@handyfix.com',
    phone: '+1-555-0201',
    description: 'Home repair and maintenance',
    joinDate: new Date('2024-03-15'),
  },
  {
    id: 'provider-3',
    name: 'GreenThumb Landscaping',
    serviceCategory: 'Gardening',
    averageRating: 4.8,
    status: 'Active',
    email: 'hello@greenthumb.com',
    phone: '+1-555-0202',
    description: 'Landscaping and garden maintenance',
    joinDate: new Date('2024-02-05'),
  },
  {
    id: 'provider-4',
    name: 'QuickMove Logistics',
    serviceCategory: 'Moving',
    averageRating: 0,
    status: 'Pending Approval',
    email: 'services@quickmove.com',
    phone: '+1-555-0203',
    description: 'Moving and relocation services',
    joinDate: new Date('2024-03-28'),
  },
];

const applyProviderListOptions = (items: Provider[], options: PaginationOptions = {}): PaginatedResult<Provider> => {
  const page = options.page ?? 0;
  const pageSize = options.pageSize ?? DEFAULT_PAGE_SIZE;
  const searchTerm = normaliseString(options.search);
  const sortField = options.sortField ?? 'joinDate';
  const sortOrder = options.sortOrder ?? 'desc';
  const statusFilter = options.status ? normaliseString(options.status) : null;

  let filtered = [...items];

  if (searchTerm) {
    filtered = filtered.filter((provider) =>
      [provider.name, provider.email, provider.serviceCategory]
        .filter(Boolean)
        .some((value) => normaliseString(value).includes(searchTerm)),
    );
  }

  if (statusFilter) {
    filtered = filtered.filter((provider) => normaliseString(provider.status) === statusFilter);
  }

  const multiplier = sortOrder === 'asc' ? 1 : -1;

  filtered.sort((a, b) => {
    switch (sortField) {
      case 'name':
        return normaliseString(a.name).localeCompare(normaliseString(b.name)) * multiplier;
      case 'serviceCategory':
        return normaliseString(a.serviceCategory).localeCompare(normaliseString(b.serviceCategory)) * multiplier;
      case 'status':
        return normaliseString(a.status).localeCompare(normaliseString(b.status)) * multiplier;
      case 'joinDate':
        return (a.joinDate.getTime() - b.joinDate.getTime()) * multiplier;
      case 'averageRating':
        return (a.averageRating - b.averageRating) * multiplier;
      default:
        return a.id.localeCompare(b.id) * multiplier;
    }
  });

  if (options.fetchAll) {
    return { data: filtered, total: filtered.length };
  }

  const start = page * pageSize;
  const paginated = filtered.slice(start, start + pageSize);

  return {
    data: paginated,
    total: filtered.length,
  };
};

const updateDemoProviderStatus = (providerId: string, status: Provider['status']): void => {
  const provider = demoProviders.find((item) => item.id === providerId);
  if (provider) {
    provider.status = status;
    provider.joinDate = provider.joinDate ?? new Date();
  }
};

const patchProviderStatus = async (providerId: string, status: Provider['status']): Promise<void> => {
  await fetchWithAuth(`${API_BASE}/providers/${providerId}`, {
    method: 'PATCH',
    body: JSON.stringify({ status }),
  });
};

export const ProviderService = {
  async getProviders(options: PaginationOptions = {}): Promise<PaginatedResult<Provider>> {
    if (checkDemoMode()) {
      return applyProviderListOptions(demoProviders, options);
    }

    try {
      const response = await fetchWithAuth<{ data: ApiProviderRecord[]; total: number }>(
        `${API_BASE}/providers${buildQueryString(options)}`,
      );

      return {
        data: response.data.map(mapProviderRecord),
        total: response.total,
      };
    } catch (error) {
      console.error('Error fetching providers:', error);
      return applyProviderListOptions(demoProviders, options);
    }
  },

  async getAllProviders(): Promise<Provider[]> {
    const { data } = await this.getProviders({ fetchAll: true, page: 0, pageSize: 1000 });
    return data;
  },

  async approveProvider(providerId: string, notes?: string): Promise<void> {
    if (checkDemoMode()) {
      updateDemoProviderStatus(providerId, 'Active');
      if (notes) {
        console.log(`Provider ${providerId} approved with notes:`, notes);
      }
      return;
    }

    await patchProviderStatus(providerId, 'Active');
    
    // TODO: Send notes to backend when API supports it
    if (notes) {
      console.log(`Provider ${providerId} approved with notes:`, notes);
      // await fetchWithAuth(`${API_BASE}/providers/${providerId}/approval-notes`, {
      //   method: 'POST',
      //   body: JSON.stringify({ notes }),
      // });
    }
  },

  async rejectProvider(providerId: string, reason?: string, details?: string): Promise<void> {
    if (checkDemoMode()) {
      updateDemoProviderStatus(providerId, 'Rejected');
      if (reason || details) {
        console.log(`Provider ${providerId} rejected. Reason:`, reason, 'Details:', details);
      }
      return;
    }

    await patchProviderStatus(providerId, 'Rejected');
    
    // TODO: Send rejection reason to backend when API supports it
    if (reason || details) {
      console.log(`Provider ${providerId} rejected. Reason:`, reason, 'Details:', details);
      // await fetchWithAuth(`${API_BASE}/providers/${providerId}/rejection`, {
      //   method: 'POST',
      //   body: JSON.stringify({ reason, details }),
      // });
    }
  },

  async suspendProvider(providerId: string): Promise<void> {
    if (checkDemoMode()) {
      updateDemoProviderStatus(providerId, 'Suspended');
      return;
    }

    await patchProviderStatus(providerId, 'Suspended');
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

const demoServices: ServiceItem[] = [
  {
    id: 'service-1',
    name: 'House Cleaning',
    description: 'Professional residential cleaning services',
    basePrice: 120,
    icon: '🧹',
    isActive: true,
    category: 'Cleaning',
    createdAt: new Date('2024-01-15'),
  },
  {
    id: 'service-2',
    name: 'Plumbing Repair',
    description: 'Expert plumbing repair and maintenance',
    basePrice: 85,
    icon: '🔧',
    isActive: true,
    category: 'Repair & Maintenance',
    createdAt: new Date('2024-01-20'),
  },
  {
    id: 'service-3',
    name: 'Garden Maintenance',
    description: 'Lawn mowing and garden care services',
    basePrice: 60,
    icon: '🌱',
    isActive: true,
    category: 'Gardening',
    createdAt: new Date('2024-02-01'),
  },
  {
    id: 'service-4',
    name: 'Moving Services',
    description: 'Professional home and office moving',
    basePrice: 250,
    icon: '📦',
    isActive: false,
    category: 'Moving',
    createdAt: new Date('2024-02-10'),
  },
  {
    id: 'service-5',
    name: 'AC Repair',
    description: 'Air conditioning repair and maintenance',
    basePrice: 150,
    icon: '❄️',
    isActive: true,
    category: 'Repair & Maintenance',
    createdAt: new Date('2024-02-15'),
  },
];

const applyServiceListOptions = (
  items: ServiceItem[],
  options: PaginationOptions = {},
): PaginatedResult<ServiceItem> => {
  const page = options.page ?? 0;
  const pageSize = options.pageSize ?? DEFAULT_PAGE_SIZE;
  const searchTerm = normaliseString(options.search);
  const sortField = options.sortField ?? 'createdAt';
  const sortOrder = options.sortOrder ?? 'desc';

  let filtered = [...items];

  if (searchTerm) {
    filtered = filtered.filter((service) =>
      [service.name, service.category, service.description]
        .filter(Boolean)
        .some((value) => normaliseString(value).includes(searchTerm)),
    );
  }

  const multiplier = sortOrder === 'asc' ? 1 : -1;

  filtered.sort((a, b) => {
    switch (sortField) {
      case 'name':
        return normaliseString(a.name).localeCompare(normaliseString(b.name)) * multiplier;
      case 'category':
        return normaliseString(a.category).localeCompare(normaliseString(b.category)) * multiplier;
      case 'basePrice':
        return (a.basePrice - b.basePrice) * multiplier;
      case 'createdAt':
        return (a.createdAt.getTime() - b.createdAt.getTime()) * multiplier;
      case 'updatedAt':
        return (
          (a.updatedAt ?? a.createdAt).getTime() - (b.updatedAt ?? b.createdAt).getTime()
        ) * multiplier;
      default:
        return a.id.localeCompare(b.id) * multiplier;
    }
  });

  if (options.fetchAll) {
    return { data: filtered, total: filtered.length };
  }

  const start = page * pageSize;
  const paginated = filtered.slice(start, start + pageSize);

  return {
    data: paginated,
    total: filtered.length,
  };
};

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
      return applyServiceListOptions(demoServices, options);
    }

    try {
      const response = await fetchWithAuth<{ data: ApiServiceRecord[]; total: number }>(
        `${API_BASE}/services${buildQueryString(options)}`,
      );

      return {
        data: response.data.map(mapServiceRecord),
        total: response.total,
      };
    } catch (error) {
      console.error('Error fetching services:', error);
      return applyServiceListOptions(demoServices, options);
    }
  },

  async createService(payload: ServicePayload): Promise<ServiceItem> {
    if (checkDemoMode()) {
      const newService: ServiceItem = {
        id: `service-${Date.now()}`,
        ...payload,
        isActive: payload.isActive ?? true,
        icon: payload.icon,
        createdAt: new Date(),
        updatedAt: new Date(),
      };

      demoServices.unshift(newService);
      return newService;
    }

    const response = await fetchWithAuth<{ data: ApiServiceRecord }>(`${API_BASE}/services`, {
      method: 'POST',
      body: JSON.stringify(payload),
    });

    return mapServiceRecord(response.data);
  },

  async updateService(serviceId: string, payload: Partial<ServicePayload>): Promise<void> {
    if (checkDemoMode()) {
      const service = demoServices.find((item) => item.id === serviceId);
      if (service) {
        Object.assign(service, payload, { updatedAt: new Date(), id: service.id });
      }
      return;
    }

    await fetchWithAuth(`${API_BASE}/services/${serviceId}`, {
      method: 'PATCH',
      body: JSON.stringify(payload),
    });
  },

  async deleteService(serviceId: string): Promise<void> {
    if (checkDemoMode()) {
      const index = demoServices.findIndex((item) => item.id === serviceId);
      if (index !== -1) {
        demoServices.splice(index, 1);
      }
      return;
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
  status: 'Pending' | 'Active' | 'Completed' | 'Canceled';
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

const demoBookings: Booking[] = [
  {
    id: 'booking-1',
    customerId: 'user-1',
    customerName: 'John Doe',
    providerId: 'provider-1',
    providerName: 'CleanPro Services',
    service: 'House Cleaning',
    serviceCategory: 'Cleaning',
    scheduledDate: new Date('2024-04-15T10:00:00'),
    status: 'Active',
    description: 'Deep cleaning for 3-bedroom apartment',
    address: '123 Main St, New York, NY',
    price: 150,
    createdAt: new Date('2024-04-10T08:30:00'),
  },
  {
    id: 'booking-2',
    customerId: 'user-2',
    customerName: 'Jane Smith',
    service: 'Plumbing Repair',
    serviceCategory: 'Repair & Maintenance',
    scheduledDate: new Date('2024-04-16T14:00:00'),
    status: 'Pending',
    description: 'Fix leaky kitchen faucet',
    address: '456 Oak Ave, Brooklyn, NY',
    price: 85,
    createdAt: new Date('2024-04-12T11:15:00'),
  },
  {
    id: 'booking-3',
    customerId: 'user-3',
    customerName: 'Bob Johnson',
    providerId: 'provider-3',
    providerName: 'GreenThumb Landscaping',
    service: 'Lawn Mowing',
    serviceCategory: 'Gardening',
    scheduledDate: new Date('2024-04-14T09:00:00'),
    status: 'Completed',
    description: 'Weekly lawn maintenance',
    address: '789 Pine Rd, Queens, NY',
    price: 60,
    createdAt: new Date('2024-04-08T16:20:00'),
  },
  {
    id: 'booking-4',
    customerId: 'user-4',
    customerName: 'Alice Williams',
    service: 'Moving Service',
    serviceCategory: 'Moving',
    scheduledDate: new Date('2024-04-20T08:00:00'),
    status: 'Pending',
    description: '2-bedroom apartment move',
    address: '321 Elm St, Manhattan, NY',
    price: 300,
    createdAt: new Date('2024-04-13T13:45:00'),
  },
  {
    id: 'booking-5',
    customerId: 'user-1',
    customerName: 'John Doe',
    providerId: 'provider-1',
    providerName: 'CleanPro Services',
    service: 'Office Cleaning',
    serviceCategory: 'Cleaning',
    scheduledDate: new Date('2024-04-18T18:00:00'),
    status: 'Canceled',
    description: 'Evening office cleaning',
    address: '555 Business Plaza, NYC',
    price: 200,
    createdAt: new Date('2024-04-11T09:00:00'),
  },
];

const demoAvailableProviders: AvailableProvider[] = [
  {
    id: 'provider-1',
    name: 'CleanPro Services',
    serviceCategory: 'Cleaning',
    averageRating: 4.5,
    isOnline: true,
    status: 'Active',
  },
  {
    id: 'provider-3',
    name: 'GreenThumb Landscaping',
    serviceCategory: 'Gardening',
    averageRating: 4.8,
    isOnline: true,
    status: 'Active',
  },
  {
    id: 'provider-5',
    name: 'FixIt Fast',
    serviceCategory: 'Repair & Maintenance',
    averageRating: 4.3,
    isOnline: true,
    status: 'Active',
  },
  {
    id: 'provider-6',
    name: 'SwiftMove Logistics',
    serviceCategory: 'Moving',
    averageRating: 4.1,
    isOnline: false,
    status: 'Active',
  },
];

export const BookingService = {
  async getAllBookings(): Promise<Booking[]> {
    if (checkDemoMode()) {
      return demoBookings;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    const bookingsCollection = collection(db, 'bookings');
    const bookingsQuery = query(bookingsCollection, orderBy('createdAt', 'desc'));
    const querySnapshot = await getDocs(bookingsQuery);

    return querySnapshot.docs.map((snapshot) => {
      const data = snapshot.data();

      return {
        id: snapshot.id,
        customerId: data.customerId,
        customerName: data.customerName,
        providerId: data.providerId ?? undefined,
        providerName: data.providerName ?? undefined,
        service: data.service,
        serviceCategory: data.serviceCategory,
        scheduledDate: data.scheduledDate?.toDate() ?? new Date(),
        status: data.status ?? 'Pending',
        description: data.description ?? undefined,
        address: data.address,
        price: data.price ?? undefined,
        createdAt: data.createdAt?.toDate() ?? new Date(),
        updatedAt: data.updatedAt?.toDate(),
      } satisfies Booking;
    });
  },

  subscribeToBookings(callback: (bookings: Booking[]) => void): (() => void) {
    if (checkDemoMode()) {
      callback([...demoBookings]);

      const interval = setInterval(() => {
        const randomIndex = Math.floor(Math.random() * demoBookings.length);
        const statuses: Booking['status'][] = ['Pending', 'Active', 'Completed', 'Canceled'];
        demoBookings[randomIndex] = {
          ...demoBookings[randomIndex],
          status: statuses[Math.floor(Math.random() * statuses.length)],
          updatedAt: new Date(),
        };

        callback([...demoBookings]);
      }, 30000);

      return () => clearInterval(interval);
    }

    if (!db) {
      console.warn('Firestore not initialized; falling back to demo bookings');
      callback(demoBookings);
      return () => {};
    }

    const bookingsCollection = collection(db, 'bookings');
    const bookingsQuery = query(bookingsCollection, orderBy('createdAt', 'desc'));

    const unsubscribe = onSnapshot(
      bookingsQuery,
      (snapshot: QuerySnapshot<DocumentData>) => {
        const bookings = snapshot.docs.map((docSnapshot) => {
          const data = docSnapshot.data();

          return {
            id: docSnapshot.id,
            customerId: data.customerId,
            customerName: data.customerName,
            providerId: data.providerId ?? undefined,
            providerName: data.providerName ?? undefined,
            service: data.service,
            serviceCategory: data.serviceCategory,
            scheduledDate: data.scheduledDate?.toDate() ?? new Date(),
            status: data.status ?? 'Pending',
            description: data.description ?? undefined,
            address: data.address,
            price: data.price ?? undefined,
            createdAt: data.createdAt?.toDate() ?? new Date(),
            updatedAt: data.updatedAt?.toDate(),
          } satisfies Booking;
        });

        callback(bookings);
      },
      (error: FirestoreError) => {
        console.error('Error in bookings listener:', error);
        callback(demoBookings);
      },
    );

    return unsubscribe;
  },

  async getAvailableProviders(serviceCategory: string): Promise<AvailableProvider[]> {
    if (checkDemoMode()) {
      return demoAvailableProviders.filter(
        (provider) => provider.serviceCategory === serviceCategory && provider.status === 'Active',
      );
    }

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
      const booking = demoBookings.find((item) => item.id === bookingId);
      if (booking) {
        booking.providerId = providerId;
        booking.providerName = providerName;
        booking.status = 'Active';
        booking.updatedAt = new Date();
      }
      return;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    const bookingRef = doc(db, 'bookings', bookingId);
    await updateDoc(bookingRef, {
      providerId,
      providerName,
      status: 'Active',
      assignedAt: Timestamp.now(),
      updatedAt: Timestamp.now(),
    });
  },

  async updateBookingStatus(bookingId: string, status: Booking['status']): Promise<void> {
    if (checkDemoMode()) {
      const booking = demoBookings.find((item) => item.id === bookingId);
      if (booking) {
        booking.status = status;
        booking.updatedAt = new Date();
      }
      return;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    const bookingRef = doc(db, 'bookings', bookingId);
    await updateDoc(bookingRef, {
      status,
      updatedAt: Timestamp.now(),
    });
  },

  async addAdminNote(bookingId: string, note: string): Promise<void> {
    if (checkDemoMode()) {
      console.log(`Admin note added to booking ${bookingId}:`, note);
      // In demo mode, just log the note
      return;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    // TODO: Create adminNotes subcollection when backend structure is ready
    const noteRef = doc(collection(db, 'bookings', bookingId, 'adminNotes'));
    await setDoc(noteRef, {
      note,
      adminId: 'current-admin-id', // TODO: Get from auth context
      adminName: 'Admin', // TODO: Get from auth context
      timestamp: Timestamp.now(),
    });
    
    console.log(`Admin note added to booking ${bookingId}:`, note);
  },

  async resolveDispute(bookingId: string, resolution: string): Promise<void> {
    if (checkDemoMode()) {
      console.log(`Dispute resolved for booking ${bookingId}:`, resolution);
      // In demo mode, just log the resolution
      return;
    }

    if (!db) {
      throw new Error('Firestore not initialized');
    }

    // TODO: Update dispute status when backend structure is ready
    const bookingRef = doc(db, 'bookings', bookingId);
    await updateDoc(bookingRef, {
      'dispute.status': 'Resolved',
      'dispute.resolution': resolution,
      'dispute.resolvedAt': Timestamp.now(),
      'dispute.resolvedBy': 'current-admin-id', // TODO: Get from auth context
      updatedAt: Timestamp.now(),
    });
    
    console.log(`Dispute resolved for booking ${bookingId}:`, resolution);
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

const demoDisputes: Dispute[] = [
  {
    id: 'dispute-1',
    bookingId: 'booking-101',
    customerName: 'Sarah Johnson',
    providerName: 'CleanPro Services',
    issueType: 'Service Quality',
    description: 'Customer reported incomplete cleaning service. Several areas were left untouched including kitchen counters and bathroom tiles.',
    status: 'Resolved',
    requestedAt: new Date('2024-04-12T09:30:00Z'),
    totalAmount: 150,
    evidenceUrls: ['https://example.com/evidence-1.jpg'],
    resolutionNotes: 'Provider agreed to re-clean at no additional cost. Customer satisfied with resolution.',
  },
  {
    id: 'dispute-2',
    bookingId: 'booking-102',
    customerName: 'Michael Lee',
    providerName: 'HandyFix Solutions',
    issueType: 'No-Show',
    description: 'Provider did not arrive for scheduled appointment. No prior notice or communication was received.',
    status: 'Refund Issued',
    requestedAt: new Date('2024-04-10T14:00:00Z'),
    totalAmount: 200,
    refundAmount: 200,
    resolutionNotes: 'Full refund issued. Provider had emergency situation but failed to notify customer.',
  },
  {
    id: 'dispute-3',
    bookingId: 'booking-103',
    customerName: 'Emma Wilson',
    providerName: 'GreenThumb Landscaping',
    issueType: 'Pricing Dispute',
    description: 'Final bill was $85 higher than the quoted price. Additional charges were not discussed beforehand.',
    status: 'In Review',
    requestedAt: new Date('2024-04-15T11:20:00Z'),
    totalAmount: 485,
    evidenceUrls: ['https://example.com/quote.pdf', 'https://example.com/invoice.pdf'],
    resolutionNotes: 'Investigating the discrepancy between quote and final invoice.',
  },
  {
    id: 'dispute-4',
    bookingId: 'booking-104',
    customerName: 'James Parker',
    providerName: 'Elite Plumbing Co.',
    issueType: 'Damage to Property',
    description: 'During pipe repair, the provider damaged the kitchen cabinet and wall tiles. Requesting compensation.',
    status: 'Pending',
    requestedAt: new Date('2024-04-16T08:45:00Z'),
    totalAmount: 320,
    evidenceUrls: ['https://example.com/damage-1.jpg', 'https://example.com/damage-2.jpg'],
  },
  {
    id: 'dispute-5',
    bookingId: 'booking-105',
    customerName: 'Lisa Martinez',
    providerName: 'QuickFix Electricians',
    issueType: 'Service Quality',
    description: 'Electrical issue was not properly fixed. Problem recurred within 24 hours of service completion.',
    status: 'In Review',
    requestedAt: new Date('2024-04-14T15:30:00Z'),
    totalAmount: 180,
    resolutionNotes: 'Provider has been contacted to re-inspect and fix the issue properly.',
  },
  {
    id: 'dispute-6',
    bookingId: 'booking-106',
    customerName: 'David Chen',
    providerName: 'SparkleClean Maids',
    issueType: 'Late Arrival',
    description: 'Provider arrived 2 hours late without any notification. Customer had to reschedule other appointments.',
    status: 'Resolved',
    requestedAt: new Date('2024-04-09T07:15:00Z'),
    totalAmount: 140,
    resolutionNotes: 'Provider offered 20% discount on next booking. Customer accepted resolution.',
  },
  {
    id: 'dispute-7',
    bookingId: 'booking-107',
    customerName: 'Rachel Green',
    providerName: 'HomeGuard Security',
    issueType: 'Service Not Completed',
    description: 'Security system installation was left incomplete. Two cameras and control panel not installed as agreed.',
    status: 'Pending',
    requestedAt: new Date('2024-04-17T10:00:00Z'),
    totalAmount: 850,
    evidenceUrls: ['https://example.com/incomplete-install.jpg'],
  },
  {
    id: 'dispute-8',
    bookingId: 'booking-108',
    customerName: 'Tom Anderson',
    providerName: 'PerfectPaint Pros',
    issueType: 'Service Quality',
    description: 'Paint job has visible streaks, missed spots, and paint drips on floor. Very unprofessional work.',
    status: 'In Review',
    requestedAt: new Date('2024-04-13T13:20:00Z'),
    totalAmount: 650,
    evidenceUrls: ['https://example.com/paint-1.jpg', 'https://example.com/paint-2.jpg', 'https://example.com/paint-3.jpg'],
    resolutionNotes: 'Coordinating re-inspection with independent paint professional.',
  },
  {
    id: 'dispute-9',
    bookingId: 'booking-109',
    customerName: 'Jessica Brown',
    providerName: 'CoolAir HVAC Services',
    issueType: 'Overcharging',
    description: 'Charged for parts that were claimed as "replaced" but were actually just cleaned. Requesting partial refund.',
    status: 'Pending',
    requestedAt: new Date('2024-04-18T09:10:00Z'),
    totalAmount: 420,
    evidenceUrls: ['https://example.com/original-parts.jpg'],
  },
  {
    id: 'dispute-10',
    bookingId: 'booking-110',
    customerName: 'Kevin Murphy',
    providerName: 'FloorCare Specialists',
    issueType: 'Damage to Property',
    description: 'Hardwood floor refinishing resulted in uneven finish and damage to baseboards. Requesting correction or refund.',
    status: 'Refund Issued',
    requestedAt: new Date('2024-04-08T16:30:00Z'),
    totalAmount: 890,
    refundAmount: 445,
    resolutionNotes: 'Partial refund issued (50%). Provider will return to correct baseboards at no charge.',
  },
  {
    id: 'dispute-11',
    bookingId: 'booking-111',
    customerName: 'Amanda Taylor',
    providerName: 'RoofPro Solutions',
    issueType: 'Service Quality',
    description: 'Roof repair completed but leaks still occurring during rain. Service did not resolve the original problem.',
    status: 'In Review',
    requestedAt: new Date('2024-04-11T14:45:00Z'),
    totalAmount: 1250,
    evidenceUrls: ['https://example.com/leak-video.mp4'],
    resolutionNotes: 'Provider claims work was done correctly. Scheduling third-party inspection.',
  },
  {
    id: 'dispute-12',
    bookingId: 'booking-112',
    customerName: 'Christopher White',
    providerName: 'GreenClean Eco Services',
    issueType: 'Allergic Reaction',
    description: 'Cleaning products used caused severe allergic reaction despite request for hypoallergenic products.',
    status: 'Resolved',
    requestedAt: new Date('2024-04-07T11:00:00Z'),
    totalAmount: 125,
    refundAmount: 125,
    resolutionNotes: 'Full refund issued. Medical expenses covered separately. Apology letter sent.',
  },
  {
    id: 'dispute-13',
    bookingId: 'booking-113',
    customerName: 'Sophia Garcia',
    providerName: 'TechHome Automation',
    issueType: 'Service Not Completed',
    description: 'Smart home setup incomplete. Thermostat and lighting controls still not functioning after three visits.',
    status: 'Pending',
    requestedAt: new Date('2024-04-19T08:30:00Z'),
    totalAmount: 780,
    evidenceUrls: ['https://example.com/non-working-system.mp4'],
  },
  {
    id: 'dispute-14',
    bookingId: 'booking-114',
    customerName: 'Daniel Rodriguez',
    providerName: 'PestAway Exterminators',
    issueType: 'Service Quality',
    description: 'Pest problem returned within one week of treatment. Service guarantee was not honored.',
    status: 'In Review',
    requestedAt: new Date('2024-04-16T15:20:00Z'),
    totalAmount: 295,
    resolutionNotes: 'Provider scheduled for re-treatment. Monitoring situation.',
  },
  {
    id: 'dispute-15',
    bookingId: 'booking-115',
    customerName: 'Olivia Thompson',
    providerName: 'WaterWorks Plumbing',
    issueType: 'No-Show',
    description: 'Emergency plumbing service scheduled but provider never arrived. No response to calls or messages.',
    status: 'Refund Issued',
    requestedAt: new Date('2024-04-06T17:45:00Z'),
    totalAmount: 350,
    refundAmount: 350,
    resolutionNotes: 'Full refund processed. Provider removed from platform for repeated no-shows.',
  },
];

const applyDisputeListOptions = (items: Dispute[], options: PaginationOptions = {}): PaginatedResult<Dispute> => {
  const page = options.page ?? 0;
  const pageSize = options.pageSize ?? DEFAULT_PAGE_SIZE;
  const searchTerm = normaliseString(options.search);
  const sortField = options.sortField ?? 'requestedAt';
  const sortOrder = options.sortOrder ?? 'desc';
  const statusFilter = options.status ? normaliseString(options.status) : null;

  let filtered = [...items];

  if (searchTerm) {
    filtered = filtered.filter((dispute) =>
      [dispute.bookingId, dispute.customerName, dispute.providerName, dispute.issueType]
        .filter(Boolean)
        .some((value) => normaliseString(value).includes(searchTerm)),
    );
  }

  if (statusFilter) {
    filtered = filtered.filter((dispute) => normaliseString(dispute.status) === statusFilter);
  }

  const multiplier = sortOrder === 'asc' ? 1 : -1;

  filtered.sort((a, b) => {
    switch (sortField) {
      case 'bookingId':
        return a.bookingId.localeCompare(b.bookingId) * multiplier;
      case 'customerName':
        return normaliseString(a.customerName).localeCompare(normaliseString(b.customerName)) * multiplier;
      case 'providerName':
        return normaliseString(a.providerName).localeCompare(normaliseString(b.providerName)) * multiplier;
      case 'status':
        return normaliseString(a.status).localeCompare(normaliseString(b.status)) * multiplier;
      case 'totalAmount':
        return (a.totalAmount - b.totalAmount) * multiplier;
      case 'requestedAt':
      default:
        return (a.requestedAt.getTime() - b.requestedAt.getTime()) * multiplier;
    }
  });

  if (options.fetchAll) {
    return { data: filtered, total: filtered.length };
  }

  const start = page * pageSize;
  const paginated = filtered.slice(start, start + pageSize);

  return {
    data: paginated,
    total: filtered.length,
  };
};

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
      return applyDisputeListOptions(demoDisputes, options);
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
      return applyDisputeListOptions(demoDisputes, options);
    }
  },

  async updateDispute(disputeId: string, payload: UpdateDisputePayload): Promise<void> {
    if (checkDemoMode()) {
      const dispute = demoDisputes.find((item) => item.id === disputeId);
      if (dispute) {
        dispute.status = payload.status;
        dispute.resolutionNotes = payload.resolutionNotes;
        dispute.updatedAt = new Date();
      }
      return;
    }

    await fetchWithAuth(`${API_BASE}/disputes/${disputeId}`, {
      method: 'PATCH',
      body: JSON.stringify(payload),
    });
  },

  async issueRefund(disputeId: string, payload: IssueRefundPayload): Promise<void> {
    if (checkDemoMode()) {
      const dispute = demoDisputes.find((item) => item.id === disputeId);
      if (dispute) {
        dispute.status = 'Refund Issued';
        dispute.refundAmount = payload.amount;
        dispute.updatedAt = new Date();
      }
      return;
    }

    await fetchWithAuth(`${API_BASE}/disputes/${disputeId}/refund`, {
      method: 'POST',
      body: JSON.stringify(payload),
    });
  },
};