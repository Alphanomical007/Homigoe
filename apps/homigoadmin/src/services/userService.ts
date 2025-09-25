import { 
  collection, 
  getDocs, 
  doc, 
  updateDoc, 
  query, 
  orderBy, 
  where,
  Timestamp,
  onSnapshot,
  QuerySnapshot,
  DocumentData,
  FirestoreError
} from 'firebase/firestore';
import { db, checkDemoMode } from '@/lib/firebase';

// User interface
export interface User {
  id: string;
  name: string;
  email: string;
  signupDate: Date;
  isActive: boolean;
  phone?: string;
  address?: string;
}

// Provider interface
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

// Demo data for users
const demoUsers: User[] = [
  {
    id: 'user-1',
    name: 'John Doe',
    email: 'john.doe@example.com',
    signupDate: new Date('2024-01-15'),
    isActive: true,
    phone: '+1-555-0123'
  },
  {
    id: 'user-2',
    name: 'Jane Smith',
    email: 'jane.smith@example.com',
    signupDate: new Date('2024-02-20'),
    isActive: true,
    phone: '+1-555-0124'
  },
  {
    id: 'user-3',
    name: 'Bob Johnson',
    email: 'bob.johnson@example.com',
    signupDate: new Date('2024-03-10'),
    isActive: false,
    phone: '+1-555-0125'
  },
  {
    id: 'user-4',
    name: 'Alice Williams',
    email: 'alice.williams@example.com',
    signupDate: new Date('2024-03-25'),
    isActive: true,
    phone: '+1-555-0126'
  }
];

// Demo data for providers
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
    joinDate: new Date('2024-01-10')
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
    joinDate: new Date('2024-03-15')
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
    joinDate: new Date('2024-02-05')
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
    joinDate: new Date('2024-03-28')
  }
];

// User service functions
export const UserService = {
  // Get all users
  getAllUsers: async (): Promise<User[]> => {
    if (checkDemoMode()) {
      console.log('🚀 Demo mode: Returning demo users');
      return demoUsers;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const usersCollection = collection(db, 'users');
      const usersQuery = query(usersCollection, orderBy('signupDate', 'desc'));
      const querySnapshot = await getDocs(usersQuery);
      
      return querySnapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data(),
        signupDate: doc.data().signupDate?.toDate() || new Date(),
      })) as User[];
    } catch (error) {
      console.error('Error fetching users:', error);
      // Fallback to demo data on error
      return demoUsers;
    }
  },

  // Deactivate user
  deactivateUser: async (userId: string): Promise<void> => {
    if (checkDemoMode()) {
      console.log(`🚀 Demo mode: Deactivating user ${userId}`);
      const user = demoUsers.find(u => u.id === userId);
      if (user) {
        user.isActive = false;
      }
      return;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const userRef = doc(db, 'users', userId);
      await updateDoc(userRef, {
        isActive: false,
        updatedAt: Timestamp.now()
      });
    } catch (error) {
      console.error('Error deactivating user:', error);
      throw error;
    }
  },

  // Activate user
  activateUser: async (userId: string): Promise<void> => {
    if (checkDemoMode()) {
      console.log(`🚀 Demo mode: Activating user ${userId}`);
      const user = demoUsers.find(u => u.id === userId);
      if (user) {
        user.isActive = true;
      }
      return;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const userRef = doc(db, 'users', userId);
      await updateDoc(userRef, {
        isActive: true,
        updatedAt: Timestamp.now()
      });
    } catch (error) {
      console.error('Error activating user:', error);
      throw error;
    }
  }
};

// Booking interface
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

// Available Provider interface (for assignment)
export interface AvailableProvider {
  id: string;
  name: string;
  serviceCategory: string;
  averageRating: number;
  isOnline: boolean;
  status: string;
}

// Demo data for bookings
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

// Demo available providers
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

// Booking service functions
export const BookingService = {
  // Get all bookings with real-time updates
  getAllBookings: async (): Promise<Booking[]> => {
    if (checkDemoMode()) {
      console.log('🚀 Demo mode: Returning demo bookings');
      return demoBookings;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const bookingsCollection = collection(db, 'bookings');
      const bookingsQuery = query(bookingsCollection, orderBy('createdAt', 'desc'));
      const querySnapshot = await getDocs(bookingsQuery);
      
      return querySnapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data(),
        scheduledDate: doc.data().scheduledDate?.toDate() || new Date(),
        createdAt: doc.data().createdAt?.toDate() || new Date(),
        updatedAt: doc.data().updatedAt?.toDate(),
      })) as Booking[];
    } catch (error) {
      console.error('Error fetching bookings:', error);
      // Fallback to demo data on error
      return demoBookings;
    }
  },

  // Set up real-time listener for bookings
  subscribeToBookings: (callback: (bookings: Booking[]) => void): (() => void) => {
    if (checkDemoMode()) {
      console.log('🚀 Demo mode: Setting up mock real-time listener');
      // Simulate real-time updates in demo mode
      callback(demoBookings);
      
      // Simulate periodic updates
      const interval = setInterval(() => {
        // Randomly update a booking status for demo purposes
        const randomIndex = Math.floor(Math.random() * demoBookings.length);
        const statuses: Booking['status'][] = ['Pending', 'Active', 'Completed', 'Canceled'];
        const randomStatus = statuses[Math.floor(Math.random() * statuses.length)];
        
        demoBookings[randomIndex] = {
          ...demoBookings[randomIndex],
          status: randomStatus,
          updatedAt: new Date(),
        };
        
        callback([...demoBookings]);
      }, 30000); // Update every 30 seconds in demo mode
      
      return () => clearInterval(interval);
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const bookingsCollection = collection(db, 'bookings');
      const bookingsQuery = query(bookingsCollection, orderBy('createdAt', 'desc'));
      
      // Set up real-time listener
      const unsubscribe = onSnapshot(bookingsQuery, (snapshot: QuerySnapshot<DocumentData>) => {
        const bookings = snapshot.docs.map(doc => ({
          id: doc.id,
          ...doc.data(),
          scheduledDate: doc.data().scheduledDate?.toDate() || new Date(),
          createdAt: doc.data().createdAt?.toDate() || new Date(),
          updatedAt: doc.data().updatedAt?.toDate(),
        })) as Booking[];
        
        callback(bookings);
  }, (error: FirestoreError) => {
        console.error('Error in bookings listener:', error);
        // Fallback to demo data on error
        callback(demoBookings);
      });

      return unsubscribe;
    } catch (error) {
      console.error('Error setting up bookings listener:', error);
      // Fallback to demo data
      callback(demoBookings);
      return () => {};
    }
  },

  // Get available providers for a service category
  getAvailableProviders: async (serviceCategory: string): Promise<AvailableProvider[]> => {
    if (checkDemoMode()) {
      console.log(`🚀 Demo mode: Getting available providers for ${serviceCategory}`);
      return demoAvailableProviders.filter(p => 
        p.serviceCategory === serviceCategory && p.status === 'Active'
      );
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const providersCollection = collection(db, 'providers');
      const providersQuery = query(
        providersCollection, 
        where('serviceCategory', '==', serviceCategory),
        where('status', '==', 'Active'),
        where('isOnline', '==', true)
      );
      const querySnapshot = await getDocs(providersQuery);
      
      return querySnapshot.docs.map(doc => ({
        id: doc.id,
        name: doc.data().name,
        serviceCategory: doc.data().serviceCategory,
        averageRating: doc.data().averageRating || 0,
        isOnline: doc.data().isOnline || false,
        status: doc.data().status,
      })) as AvailableProvider[];
    } catch (error) {
      console.error('Error fetching available providers:', error);
      // Fallback to demo data
      return demoAvailableProviders.filter(p => 
        p.serviceCategory === serviceCategory && p.status === 'Active'
      );
    }
  },

  // Assign provider to booking
  assignProvider: async (bookingId: string, providerId: string, providerName: string): Promise<void> => {
    if (checkDemoMode()) {
      console.log(`🚀 Demo mode: Assigning provider ${providerId} to booking ${bookingId}`);
      const booking = demoBookings.find(b => b.id === bookingId);
      if (booking) {
        booking.providerId = providerId;
        booking.providerName = providerName;
        booking.status = 'Active';
        booking.updatedAt = new Date();
      }
      return;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const bookingRef = doc(db, 'bookings', bookingId);
      await updateDoc(bookingRef, {
        providerId,
        providerName,
        status: 'Active',
        assignedAt: Timestamp.now(),
        updatedAt: Timestamp.now()
      });
    } catch (error) {
      console.error('Error assigning provider to booking:', error);
      throw error;
    }
  },

  // Update booking status
  updateBookingStatus: async (bookingId: string, status: Booking['status']): Promise<void> => {
    if (checkDemoMode()) {
      console.log(`🚀 Demo mode: Updating booking ${bookingId} status to ${status}`);
      const booking = demoBookings.find(b => b.id === bookingId);
      if (booking) {
        booking.status = status;
        booking.updatedAt = new Date();
      }
      return;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const bookingRef = doc(db, 'bookings', bookingId);
      await updateDoc(bookingRef, {
        status,
        updatedAt: Timestamp.now()
      });
    } catch (error) {
      console.error('Error updating booking status:', error);
      throw error;
    }
  },
};

// Provider service functions
export const ProviderService = {
  // Get all providers
  getAllProviders: async (): Promise<Provider[]> => {
    if (checkDemoMode()) {
      console.log('🚀 Demo mode: Returning demo providers');
      return demoProviders;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const providersCollection = collection(db, 'providers');
      const providersQuery = query(providersCollection, orderBy('joinDate', 'desc'));
      const querySnapshot = await getDocs(providersQuery);
      
      return querySnapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data(),
        joinDate: doc.data().joinDate?.toDate() || new Date(),
      })) as Provider[];
    } catch (error) {
      console.error('Error fetching providers:', error);
      // Fallback to demo data on error
      return demoProviders;
    }
  },

  // Approve provider
  approveProvider: async (providerId: string): Promise<void> => {
    if (checkDemoMode()) {
      console.log(`🚀 Demo mode: Approving provider ${providerId}`);
      const provider = demoProviders.find(p => p.id === providerId);
      if (provider) {
        provider.status = 'Active';
      }
      return;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const providerRef = doc(db, 'providers', providerId);
      await updateDoc(providerRef, {
        status: 'Active',
        approvedAt: Timestamp.now(),
        updatedAt: Timestamp.now()
      });
    } catch (error) {
      console.error('Error approving provider:', error);
      throw error;
    }
  },

  // Reject provider
  rejectProvider: async (providerId: string): Promise<void> => {
    if (checkDemoMode()) {
      console.log(`🚀 Demo mode: Rejecting provider ${providerId}`);
      const provider = demoProviders.find(p => p.id === providerId);
      if (provider) {
        provider.status = 'Rejected';
      }
      return;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const providerRef = doc(db, 'providers', providerId);
      await updateDoc(providerRef, {
        status: 'Rejected',
        rejectedAt: Timestamp.now(),
        updatedAt: Timestamp.now()
      });
    } catch (error) {
      console.error('Error rejecting provider:', error);
      throw error;
    }
  },

  // Suspend provider
  suspendProvider: async (providerId: string): Promise<void> => {
    if (checkDemoMode()) {
      console.log(`🚀 Demo mode: Suspending provider ${providerId}`);
      const provider = demoProviders.find(p => p.id === providerId);
      if (provider) {
        provider.status = 'Suspended';
      }
      return;
    }

    try {
      if (!db) {
        throw new Error('Firestore not initialized');
      }

      const providerRef = doc(db, 'providers', providerId);
      await updateDoc(providerRef, {
        status: 'Suspended',
        suspendedAt: Timestamp.now(),
        updatedAt: Timestamp.now()
      });
    } catch (error) {
      console.error('Error suspending provider:', error);
      throw error;
    }
  }
};