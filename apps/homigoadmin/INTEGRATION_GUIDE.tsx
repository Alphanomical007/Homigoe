// INTEGRATION EXAMPLE: How to use the new Prompt 5 components in your existing pages

// ============================================
// 1. PROVIDER VERIFICATION MODAL INTEGRATION
// ============================================

// File: apps/homigoadmin/src/app/providers/page.tsx

// Add these imports at the top:
import ProviderVerificationModal from '@/components/providers/ProviderVerificationModal';

// Add these state variables:
const [verificationModalOpen, setVerificationModalOpen] = useState(false);
const [selectedProviderForVerification, setSelectedProviderForVerification] = useState<Provider | null>(null);

// Replace your existing handleApproveProvider and handleRejectProvider with:

const handleOpenVerificationModal = (provider: Provider) => {
  setSelectedProviderForVerification(provider);
  setVerificationModalOpen(true);
};

const handleApproveProviderWithNotes = async (notes: string) => {
  if (!selectedProviderForVerification) return;
  
  try {
    await ProviderService.approveProvider(selectedProviderForVerification.id, notes);
    setSnackbarMessage('Provider approved successfully!');
    setSnackbarSeverity('success');
    setSnackbarOpen(true);
    
    // Refresh providers list
    const updatedProviders = await ProviderService.getAllProviders();
    setProviders(updatedProviders);
  } catch (error) {
    console.error('Error approving provider:', error);
    setSnackbarMessage('Failed to approve provider');
    setSnackbarSeverity('error');
    setSnackbarOpen(true);
  }
};

const handleRejectProviderWithReason = async (reason: string, details: string) => {
  if (!selectedProviderForVerification) return;
  
  try {
    await ProviderService.rejectProvider(
      selectedProviderForVerification.id, 
      reason, 
      details
    );
    setSnackbarMessage('Provider rejected');
    setSnackbarSeverity('info');
    setSnackbarOpen(true);
    
    // Refresh providers list
    const updatedProviders = await ProviderService.getAllProviders();
    setProviders(updatedProviders);
  } catch (error) {
    console.error('Error rejecting provider:', error);
    setSnackbarMessage('Failed to reject provider');
    setSnackbarSeverity('error');
    setSnackbarOpen(true);
  }
};

// In your JSX, replace the action buttons with:

// For the action menu or button group:
<Button
  size="small"
  variant="contained"
  color="primary"
  onClick={() => handleOpenVerificationModal(provider)}
  disabled={provider.status !== 'Pending'}
>
  Review & Verify
</Button>

// Add this component before the closing </Box> of your page:
<ProviderVerificationModal
  open={verificationModalOpen}
  onClose={() => setVerificationModalOpen(false)}
  provider={selectedProviderForVerification}
  onApprove={handleApproveProviderWithNotes}
  onReject={handleRejectProviderWithReason}
/>

// ============================================
// 2. BOOKING DETAIL DRAWER INTEGRATION
// ============================================

// File: apps/homigoadmin/src/app/bookings/page.tsx

// Add these imports at the top:
import BookingDetailDrawer from '@/components/bookings/BookingDetailDrawer';

// Add these state variables:
const [detailDrawerOpen, setDetailDrawerOpen] = useState(false);
const [selectedBookingForDetails, setSelectedBookingForDetails] = useState<Booking | null>(null);

// Add these handler functions:

const handleOpenBookingDetails = async (booking: Booking) => {
  // Optionally fetch full booking details with timeline, notes, etc.
  try {
    const fullBooking = await BookingService.getBookingDetails(booking.id);
    setSelectedBookingForDetails(fullBooking);
    setDetailDrawerOpen(true);
  } catch (error) {
    console.error('Error fetching booking details:', error);
    // Fallback to the basic booking data
    setSelectedBookingForDetails(booking);
    setDetailDrawerOpen(true);
  }
};

const handleUpdateBookingStatus = async (bookingId: string, status: string) => {
  try {
    await BookingService.updateStatus(bookingId, status);
    
    setSnackbarMessage(`Booking status updated to ${status}`);
    setSnackbarSeverity('success');
    setSnackbarOpen(true);
    
    // Refresh bookings list
    const updatedBookings = await BookingService.getAllBookings();
    setBookings(updatedBookings);
    
    // Update the selected booking in the drawer
    if (selectedBookingForDetails) {
      const refreshedBooking = await BookingService.getBookingDetails(bookingId);
      setSelectedBookingForDetails(refreshedBooking);
    }
  } catch (error) {
    console.error('Error updating booking status:', error);
    setSnackbarMessage('Failed to update booking status');
    setSnackbarSeverity('error');
    setSnackbarOpen(true);
  }
};

const handleAddAdminNote = async (bookingId: string, note: string) => {
  try {
    await BookingService.addAdminNote(bookingId, note);
    
    setSnackbarMessage('Note added successfully');
    setSnackbarSeverity('success');
    setSnackbarOpen(true);
    
    // Refresh the selected booking to show the new note
    const refreshedBooking = await BookingService.getBookingDetails(bookingId);
    setSelectedBookingForDetails(refreshedBooking);
  } catch (error) {
    console.error('Error adding admin note:', error);
    setSnackbarMessage('Failed to add note');
    setSnackbarSeverity('error');
    setSnackbarOpen(true);
  }
};

const handleResolveDispute = async (bookingId: string, resolution: string) => {
  try {
    await BookingService.resolveDispute(bookingId, resolution);
    
    setSnackbarMessage('Dispute resolved successfully');
    setSnackbarSeverity('success');
    setSnackbarOpen(true);
    
    // Refresh bookings list
    const updatedBookings = await BookingService.getAllBookings();
    setBookings(updatedBookings);
    
    // Update the selected booking in the drawer
    const refreshedBooking = await BookingService.getBookingDetails(bookingId);
    setSelectedBookingForDetails(refreshedBooking);
  } catch (error) {
    console.error('Error resolving dispute:', error);
    setSnackbarMessage('Failed to resolve dispute');
    setSnackbarSeverity('error');
    setSnackbarOpen(true);
  }
};

// In your DataGrid columns definition, add or modify the actions column:

const columns: GridColDef[] = [
  // ... your existing columns ...
  {
    field: 'actions',
    headerName: 'Actions',
    width: 150,
    sortable: false,
    renderCell: (params) => (
      <Button
        size="small"
        variant="outlined"
        onClick={() => handleOpenBookingDetails(params.row)}
      >
        View Details
      </Button>
    ),
  },
];

// Or add a row click handler:
<DataGrid
  rows={bookings}
  columns={columns}
  // ... other props ...
  onRowClick={(params) => handleOpenBookingDetails(params.row)}
  sx={{
    '& .MuiDataGrid-row': {
      cursor: 'pointer',
    },
  }}
/>

// Add this component before the closing </Box> of your page:
<BookingDetailDrawer
  open={detailDrawerOpen}
  onClose={() => setDetailDrawerOpen(false)}
  booking={selectedBookingForDetails}
  onUpdateStatus={handleUpdateBookingStatus}
  onAddNote={handleAddAdminNote}
  onResolveDispute={handleResolveDispute}
/>

// ============================================
// 3. FIREBASE SERVICE UPDATES REQUIRED
// ============================================

// File: apps/homigoadmin/src/services/providerService.ts

// Update approveProvider method:
export const approveProvider = async (
  providerId: string,
  notes?: string
): Promise<void> => {
  const db = getFirestore();
  const providerRef = doc(db, 'providers', providerId);
  
  const adminName = 'Admin User'; // Get from auth context
  
  await updateDoc(providerRef, {
    status: 'Active',
    verifiedAt: new Date(),
    verificationNotes: notes || '',
    verificationHistory: arrayUnion({
      id: Date.now().toString(),
      action: 'approved',
      adminName: adminName,
      notes: notes || '',
      timestamp: new Date(),
    }),
  });
};

// Update rejectProvider method:
export const rejectProvider = async (
  providerId: string,
  reason: string,
  details: string
): Promise<void> => {
  const db = getFirestore();
  const providerRef = doc(db, 'providers', providerId);
  
  const adminName = 'Admin User'; // Get from auth context
  
  await updateDoc(providerRef, {
    status: 'Rejected',
    rejectedAt: new Date(),
    rejectionReason: reason,
    rejectionDetails: details,
    verificationHistory: arrayUnion({
      id: Date.now().toString(),
      action: 'rejected',
      adminName: adminName,
      reason: reason,
      notes: details,
      timestamp: new Date(),
    }),
  });
};

// File: apps/homigoadmin/src/services/bookingService.ts

// Add new methods:
export const getBookingDetails = async (bookingId: string): Promise<Booking> => {
  const db = getFirestore();
  const bookingRef = doc(db, 'bookings', bookingId);
  const bookingSnap = await getDoc(bookingRef);
  
  if (!bookingSnap.exists()) {
    throw new Error('Booking not found');
  }
  
  return {
    id: bookingSnap.id,
    ...bookingSnap.data(),
  } as Booking;
};

export const addAdminNote = async (
  bookingId: string,
  note: string
): Promise<void> => {
  const db = getFirestore();
  const bookingRef = doc(db, 'bookings', bookingId);
  
  const adminName = 'Admin User'; // Get from auth context
  
  await updateDoc(bookingRef, {
    adminNotes: arrayUnion({
      id: Date.now().toString(),
      adminName: adminName,
      note: note,
      timestamp: new Date(),
    }),
  });
};

export const resolveDispute = async (
  bookingId: string,
  resolution: string
): Promise<void> => {
  const db = getFirestore();
  const bookingRef = doc(db, 'bookings', bookingId);
  
  const adminName = 'Admin User'; // Get from auth context
  
  await updateDoc(bookingRef, {
    'dispute.status': 'Resolved',
    'dispute.resolution': resolution,
    'dispute.resolvedAt': new Date(),
    'dispute.resolvedBy': adminName,
  });
};

// ============================================
// 4. ENVIRONMENT VARIABLES CHECK
// ============================================

// Ensure your .env.local file has:
// NEXT_PUBLIC_GOOGLE_MAPS_API_KEY=your_google_maps_api_key_here

// Get it from: https://console.cloud.google.com/google/maps-apis
// Enable: Maps JavaScript API and Geocoding API

// ============================================
// 5. TYPE DEFINITIONS (if needed)
// ============================================

// Create: apps/homigoadmin/src/types/provider.ts
export interface Provider {
  id: string;
  name: string;
  email: string;
  phone: string;
  photoURL?: string;
  serviceType?: string;
  experience?: string;
  bio?: string;
  rating?: number;
  status: 'Pending' | 'Active' | 'Rejected' | 'Suspended';
  documents?: {
    id: string;
    type: 'id' | 'certificate' | 'license';
    name: string;
    url: string;
    uploadedAt: Date;
  }[];
  verificationHistory?: {
    id: string;
    action: 'approved' | 'rejected' | 'requested_changes';
    adminName: string;
    notes?: string;
    reason?: string;
    timestamp: Date;
  }[];
  createdAt: Date;
}

// Create: apps/homigoadmin/src/types/booking.ts
export interface Booking {
  id: string;
  serviceType: string;
  status: 'Pending' | 'Confirmed' | 'In Progress' | 'Completed' | 'Cancelled';
  scheduledDate: Date;
  scheduledTime: string;
  totalAmount: number;
  customer: {
    id: string;
    name: string;
    email: string;
    phone: string;
    photoURL?: string;
    address?: string;
  };
  provider?: {
    id: string;
    name: string;
    email: string;
    phone: string;
    photoURL?: string;
    rating?: number;
    serviceType?: string;
  };
  location: {
    address: string;
    latitude: number;
    longitude: number;
  };
  timeline?: {
    id: string;
    status: string;
    description: string;
    timestamp: Date;
    actor?: string;
  }[];
  adminNotes?: {
    id: string;
    adminName: string;
    note: string;
    timestamp: Date;
  }[];
  dispute?: {
    id: string;
    reason: string;
    description: string;
    status: 'Open' | 'Under Review' | 'Resolved';
    filedBy: 'customer' | 'provider';
    filedAt: Date;
  };
}
