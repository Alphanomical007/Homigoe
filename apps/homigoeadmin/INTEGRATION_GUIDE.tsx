const integrationGuide = String.raw`# Homigoe Admin Integration Guide

This document explains how to wire the Prompt 5 features into the admin app. Follow the sections in order to enable the verification modal, booking drawer, supporting Firestore helpers, and data types.

---

## 1. Provider Verification Modal

File: apps/homigoeadmin/src/app/providers/page.tsx

1. Import the modal component and extend local state:

\`\`\`tsx
import ProviderVerificationModal from '@/components/providers/ProviderVerificationModal';

const [verificationModalOpen, setVerificationModalOpen] = useState(false);
const [selectedProviderForVerification, setSelectedProviderForVerification] = useState<Provider | null>(null);
\`\`\`

2. Replace the approve/reject table actions with handlers that open the modal:

\`\`\`tsx
const handleOpenVerificationModal = (provider: Provider) => {
	setSelectedProviderForVerification(provider);
	setVerificationModalOpen(true);
};

const handleApproveProviderWithNotes = async (notes: string) => {
	if (!selectedProviderForVerification) return;
	await ProviderService.approveProvider(selectedProviderForVerification.id, notes);
	setSnackbar({ message: 'Provider approved successfully!', severity: 'success' });
	refreshProviders();
};

const handleRejectProviderWithReason = async (reason: string, details: string) => {
	if (!selectedProviderForVerification) return;
	await ProviderService.rejectProvider(selectedProviderForVerification.id, reason, details);
	setSnackbar({ message: 'Provider rejected', severity: 'info' });
	refreshProviders();
};
\`\`\`

3. Trigger the modal from the table actions and mount it near the end of the component:

\`\`\`tsx
<Button
	size="small"
	variant="contained"
	color="primary"
	onClick={() => handleOpenVerificationModal(provider)}
	disabled={provider.status !== 'Pending'}
>
	Review & Verify
</Button>

<ProviderVerificationModal
	open={verificationModalOpen}
	onClose={() => setVerificationModalOpen(false)}
	provider={selectedProviderForVerification}
	onApprove={handleApproveProviderWithNotes}
	onReject={handleRejectProviderWithReason}
/>
\`\`\`

---

## 2. Booking Detail Drawer

File: apps/homigoeadmin/src/app/bookings/page.tsx

1. Import the drawer, add local state, and implement the supporting handlers:

\`\`\`tsx
import BookingDetailDrawer from '@/components/bookings/BookingDetailDrawer';

const [detailDrawerOpen, setDetailDrawerOpen] = useState(false);
const [selectedBookingForDetails, setSelectedBookingForDetails] = useState<Booking | null>(null);

const handleOpenBookingDetails = async (booking: Booking) => {
	try {
		const fullBooking = await BookingService.getBookingDetails(booking.id);
		setSelectedBookingForDetails(fullBooking);
	} catch (error) {
		console.error('Error fetching booking details:', error);
		setSelectedBookingForDetails(booking);
	}
	setDetailDrawerOpen(true);
};

const handleUpdateBookingStatus = async (bookingId: string, status: string) => {
	await BookingService.updateStatus(bookingId, status);
	refreshBookings();
	setSnackbar({ message: 'Booking status updated to ' + status, severity: 'success' });
	if (selectedBookingForDetails) {
		const refreshedBooking = await BookingService.getBookingDetails(bookingId);
		setSelectedBookingForDetails(refreshedBooking);
	}
};

const handleAddAdminNote = async (bookingId: string, note: string) => {
	await BookingService.addAdminNote(bookingId, note);
	setSnackbar({ message: 'Note added successfully', severity: 'success' });
	const refreshedBooking = await BookingService.getBookingDetails(bookingId);
	setSelectedBookingForDetails(refreshedBooking);
};

const handleResolveDispute = async (bookingId: string, resolution: string) => {
	await BookingService.resolveDispute(bookingId, resolution);
	refreshBookings();
	setSnackbar({ message: 'Dispute resolved successfully', severity: 'success' });
	const refreshedBooking = await BookingService.getBookingDetails(bookingId);
	setSelectedBookingForDetails(refreshedBooking);
};
\`\`\`

2. Expose the drawer via a column action or row click and mount the component:

\`\`\`tsx
const columns: GridColDef[] = [
	// existing columns,
	{
		field: 'actions',
		headerName: 'Actions',
		width: 150,
		sortable: false,
		renderCell: (params) => (
			<Button size="small" variant="outlined" onClick={() => handleOpenBookingDetails(params.row)}>
				View Details
			</Button>
		),
	},
];

<DataGrid
	rows={bookings}
	columns={columns}
	onRowClick={(params) => handleOpenBookingDetails(params.row)}
	sx={{ '& .MuiDataGrid-row': { cursor: 'pointer' } }}
/>

<BookingDetailDrawer
	open={detailDrawerOpen}
	onClose={() => setDetailDrawerOpen(false)}
	booking={selectedBookingForDetails}
	onUpdateStatus={handleUpdateBookingStatus}
	onAddNote={handleAddAdminNote}
	onResolveDispute={handleResolveDispute}
/>
\`\`\`

---

## 3. Firestore Service Updates

File: apps/homigoeadmin/src/services/providerService.ts

\`\`\`ts
export const approveProvider = async (providerId: string, notes?: string) => {
	const db = getFirestore();
	const providerRef = doc(db, 'users', providerId);
	const adminName = 'Admin User'; // TODO: inject the signed-in admin

	await updateDoc(providerRef, {
		status: 'Active',
		verifiedAt: new Date(),
		verificationNotes: notes ?? '',
		verificationHistory: arrayUnion({
			id: Date.now().toString(),
			action: 'approved',
			adminName,
			notes: notes ?? '',
			timestamp: new Date(),
		}),
	});
};

export const rejectProvider = async (providerId: string, reason: string, details: string) => {
	const db = getFirestore();
	const providerRef = doc(db, 'users', providerId);
	const adminName = 'Admin User';

	await updateDoc(providerRef, {
		status: 'Rejected',
		rejectedAt: new Date(),
		rejectionReason: reason,
		rejectionDetails: details,
		verificationHistory: arrayUnion({
			id: Date.now().toString(),
			action: 'rejected',
			adminName,
			reason,
			notes: details,
			timestamp: new Date(),
		}),
	});
};
\`\`\`

File: apps/homigoeadmin/src/services/bookingService.ts

\`\`\`ts
export const getBookingDetails = async (bookingId: string): Promise<Booking> => {
	const db = getFirestore();
	const bookingRef = doc(db, 'orders', bookingId);
	const bookingSnap = await getDoc(bookingRef);

	if (!bookingSnap.exists()) {
		throw new Error('Booking not found');
	}

	return { id: bookingSnap.id, ...(bookingSnap.data() as Booking) };
};

export const addAdminNote = async (bookingId: string, note: string) => {
	const db = getFirestore();
	const bookingRef = doc(db, 'orders', bookingId);
	const adminName = 'Admin User';

	await updateDoc(bookingRef, {
		adminNotes: arrayUnion({
			id: Date.now().toString(),
			adminName,
			note,
			timestamp: new Date(),
		}),
	});
};

export const resolveDispute = async (bookingId: string, resolution: string) => {
	const db = getFirestore();
	const bookingRef = doc(db, 'orders', bookingId);
	const adminName = 'Admin User';

	await updateDoc(bookingRef, {
		'dispute.status': 'Resolved',
		'dispute.resolution': resolution,
		'dispute.resolvedAt': new Date(),
		'dispute.resolvedBy': adminName,
	});
};
\`\`\`

---

## 4. Supporting Types

Drop these interfaces into apps/homigoeadmin/src/types if they are missing and import them wherever provider or booking state is declared.

\`\`\`ts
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
	documents?: Array<{
		id: string;
		type: 'id' | 'certificate' | 'license';
		name: string;
		url: string;
		uploadedAt: Date;
	}>;
	verificationHistory?: Array<{
		id: string;
		action: 'approved' | 'rejected' | 'requested_changes';
		adminName: string;
		notes?: string;
		reason?: string;
		timestamp: Date;
	}>;
	createdAt: Date;
}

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
	timeline?: Array<{
		id: string;
		status: string;
		description: string;
		timestamp: Date;
		actor?: string;
	}>;
	adminNotes?: Array<{
		id: string;
		adminName: string;
		note: string;
		timestamp: Date;
	}>;
	dispute?: {
		id: string;
		reason: string;
		description: string;
		status: 'Open' | 'Under Review' | 'Resolved';
		filedBy: 'customer' | 'provider';
		filedAt: Date;
	};
}
\`\`\`

---

## 5. Environment & Testing Checklist

- Confirm .env.local still exposes the Firebase keys used by the admin app.
- Remove any unused Google Maps keys now that Leaflet powers every map view.
- Trigger approval/rejection flows, add booking notes, and resolve disputes while watching Firestore for matching history entries.
- Open the live map, booking drawer map, and provider map to confirm the OpenStreetMap tiles load correctly after the migration.

Happy shipping!
`;

export default integrationGuide;

