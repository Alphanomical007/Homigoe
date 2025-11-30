'use client';

import React, { useState, useEffect } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import BookingDetailDrawer from '@/components/bookings/BookingDetailDrawer';
import {
  Box,
  Typography,
  Card,
  CardContent,
  Paper,
  Menu,
  MenuItem,
  Chip,
  Alert,
  Snackbar,
  CircularProgress,
  Tabs,
  Tab,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Button,
  List,
  ListItem,
  ListItemText,
  ListItemAvatar,
  Avatar,
  Rating,
  Badge,
  Divider,
} from '@mui/material';
import {
  DataGrid,
  GridColDef,
  GridActionsCellItem,
  GridRowParams,
} from '@mui/x-data-grid';
import {
  MoreVert as MoreVertIcon,
  Assignment as AssignmentIcon,
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  Person as PersonIcon,
  Schedule as ScheduleIcon,
  Circle as OnlineIcon,
  RadioButtonUnchecked as OfflineIcon,
  Info as InfoIcon,
} from '@mui/icons-material';
import { BookingService, Booking, AvailableProvider } from '@/services/userService';

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

const STATUS_TABS = ['All', 'Pending', 'Active', 'Completed', 'Canceled'] as const;

type StatusTab = (typeof STATUS_TABS)[number];
type StatusChipColor = 'default' | 'primary' | 'secondary' | 'error' | 'info' | 'success' | 'warning';

function TabPanel(props: TabPanelProps) {
  const { children, value, index, ...other } = props;

  return (
    <div
      role="tabpanel"
      hidden={value !== index}
      id={`booking-tabpanel-${index}`}
      aria-labelledby={`booking-tab-${index}`}
      {...other}
    >
      {value === index && (
        <Box>
          {children}
        </Box>
      )}
    </div>
  );
}

const BookingsPage: React.FC = () => {
  const [bookings, setBookings] = useState<Booking[]>([]);
  const [filteredBookings, setFilteredBookings] = useState<Booking[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedBookingId, setSelectedBookingId] = useState<string | null>(null);
  const [selectedBooking, setSelectedBooking] = useState<Booking | null>(null);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');
  const [tabValue, setTabValue] = useState(0);
  
  // Provider assignment dialog state
  const [assignDialogOpen, setAssignDialogOpen] = useState(false);
  const [availableProviders, setAvailableProviders] = useState<AvailableProvider[]>([]);
  const [selectedProvider, setSelectedProvider] = useState<AvailableProvider | null>(null);
  const [assignLoading, setAssignLoading] = useState(false);

  const statusTabs = STATUS_TABS;

  // Real-time subscription
  useEffect(() => {
    let unsubscribe: (() => void) | undefined;

    const setupRealtimeListener = () => {
      try {
        setLoading(true);
        setError(null);
        
        unsubscribe = BookingService.subscribeToBookings((fetchedBookings) => {
          setBookings(fetchedBookings);
          setLoading(false);
        });
      } catch (err) {
        console.error('Error setting up real-time listener:', err);
        setError('Failed to load bookings. Please refresh the page.');
        setLoading(false);
      }
    };

    setupRealtimeListener();

    // Cleanup function
    return () => {
      if (unsubscribe) {
        unsubscribe();
      }
    };
  }, []);

  // Filter bookings based on selected tab
  useEffect(() => {
    if (tabValue === 0) {
      setFilteredBookings(bookings);
      return;
    }

    const statusFilter = statusTabs[tabValue];
    if (statusFilter && statusFilter !== 'All') {
      setFilteredBookings(bookings.filter(booking => booking.status === statusFilter));
      return;
    }

    setFilteredBookings(bookings);
  }, [bookings, tabValue, statusTabs]);

  const handleTabChange = (event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, bookingId: string) => {
    setAnchorEl(event.currentTarget);
    setSelectedBookingId(bookingId);
    const booking = bookings.find(b => b.id === bookingId);
    setSelectedBooking(booking || null);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedBookingId(null);
  };

  const handleOpenDrawer = () => {
    setDrawerOpen(true);
    handleMenuClose();
  };

  const handleCloseDrawer = () => {
    setDrawerOpen(false);
    setSelectedBooking(null);
  };

  const handleUpdateBookingStatus = async (bookingId: string, status: 'Pending' | 'Active' | 'Completed' | 'Canceled') => {
    try {
      await BookingService.updateBookingStatus(bookingId, status);
      setBookings((previous) =>
        previous.map((booking) =>
          booking.id === bookingId
            ? { ...booking, status, updatedAt: new Date() }
            : booking,
        ),
      );
      setSelectedBooking((current) =>
        current && current.id === bookingId ? { ...current, status, updatedAt: new Date() } : current,
      );
      setSnackbarMessage('Booking status updated successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error updating booking status:', err);
      setSnackbarMessage('Failed to update booking status');
      setSnackbarOpen(true);
    }
  };

  const handleAddAdminNote = async (bookingId: string, note: string) => {
    try {
      await BookingService.addAdminNote(bookingId, note);
      setBookings((previous) =>
        previous.map((booking) =>
          booking.id === bookingId
            ? {
                ...booking,
                updatedAt: new Date(),
              }
            : booking,
        ),
      );
      setSnackbarMessage('Admin note added successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error adding admin note:', err);
      setSnackbarMessage('Failed to add admin note');
      setSnackbarOpen(true);
    }
  };

  const handleResolveDispute = async (bookingId: string, resolution: string) => {
    try {
      await BookingService.resolveDispute(bookingId, resolution);
      setBookings((previous) =>
        previous.map((booking) =>
          booking.id === bookingId
            ? {
                ...booking,
                updatedAt: new Date(),
              }
            : booking,
        ),
      );
      setSnackbarMessage('Dispute resolved successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error resolving dispute:', err);
      setSnackbarMessage('Failed to resolve dispute');
      setSnackbarOpen(true);
    }
  };

  const handleAssignProvider = async () => {
    const booking = bookings.find(b => b.id === selectedBookingId);
    if (!booking) return;

    try {
      setAssignLoading(true);
      const providers = await BookingService.getAvailableProviders(booking.serviceCategory);
      setAvailableProviders(providers);
      setAssignDialogOpen(true);
    } catch (err) {
      console.error('Error fetching available providers:', err);
      setSnackbarMessage('Failed to fetch available providers');
      setSnackbarOpen(true);
    } finally {
      setAssignLoading(false);
      handleMenuClose();
    }
  };

  const handleProviderSelect = (provider: AvailableProvider) => {
    setSelectedProvider(provider);
  };

  const handleConfirmAssignment = async () => {
    if (!selectedBookingId || !selectedProvider) return;

    try {
      setAssignLoading(true);
      await BookingService.assignProvider(
        selectedBookingId, 
        selectedProvider.id, 
        selectedProvider.name
      );
      setBookings((previous) =>
        previous.map((booking) =>
          booking.id === selectedBookingId
            ? {
                ...booking,
                providerId: selectedProvider.id,
                providerName: selectedProvider.name,
                status: 'Active',
                updatedAt: new Date(),
              }
            : booking,
        ),
      );
      setSelectedBooking((current) =>
        current && current.id === selectedBookingId
          ? {
              ...current,
              providerId: selectedProvider.id,
              providerName: selectedProvider.name,
              status: 'Active',
              updatedAt: new Date(),
            }
          : current,
      );
      setSnackbarMessage('Provider assigned successfully!');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error assigning provider:', err);
      setSnackbarMessage('Failed to assign provider');
      setSnackbarOpen(true);
    } finally {
      setAssignLoading(false);
      setAssignDialogOpen(false);
      setSelectedProvider(null);
    }
  };

  const handleUpdateStatus = async (status: Booking['status']) => {
    if (!selectedBookingId) return;

    try {
      await BookingService.updateBookingStatus(selectedBookingId, status);
      setBookings((previous) =>
        previous.map((booking) =>
          booking.id === selectedBookingId
            ? { ...booking, status, updatedAt: new Date() }
            : booking,
        ),
      );
      setSelectedBooking((current) =>
        current && current.id === selectedBookingId ? { ...current, status, updatedAt: new Date() } : current,
      );
      setSnackbarMessage(`Booking ${status.toLowerCase()} successfully`);
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error updating booking status:', err);
      setSnackbarMessage('Failed to update booking status');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
    }
  };

  const getStatusColor = (status: Booking['status'] | 'All'): StatusChipColor => {
    switch (status) {
      case 'Active':
        return 'success';
      case 'Pending':
        return 'warning';
      case 'Completed':
        return 'info';
      case 'Canceled':
        return 'error';
      default:
        return 'default';
    }
  };

  const getStatusCount = (status: StatusTab) => {
    if (status === 'All') return bookings.length;
    return bookings.filter(b => b.status === status).length;
  };

  const formatCurrency = (amount: number | null | undefined) => {
    if (amount === null || amount === undefined) {
      return 'TBD';
    }

    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(amount);
  };

  const columns: GridColDef[] = [
    {
      field: 'id',
      headerName: 'Booking ID',
      width: 120,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'customerName',
      headerName: 'Customer Name',
      width: 160,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'providerName',
      headerName: 'Provider Name',
      width: 160,
      headerAlign: 'left',
      align: 'left',
      renderCell: (params) => (
        params.value ? params.value : <Typography variant="caption" color="text.secondary">Not assigned</Typography>
      ),
    },
    {
      field: 'service',
      headerName: 'Service',
      width: 150,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'scheduledDate',
      headerName: 'Scheduled Date',
      width: 150,
      headerAlign: 'center',
      align: 'center',
      renderCell: (params) => (
        <Box>
          <Typography variant="body2">
            {new Date(params.value).toLocaleDateString()}
          </Typography>
          <Typography variant="caption" color="text.secondary">
            {new Date(params.value).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
          </Typography>
        </Box>
      ),
    },
    {
      field: 'status',
      headerName: 'Status',
      width: 120,
      headerAlign: 'center',
      align: 'center',
      renderCell: (params) => (
        <Chip
          label={params.value}
          color={getStatusColor(params.value as Booking['status'])}
          size="small"
          variant="filled"
        />
      ),
    },
    {
      field: 'price',
      headerName: 'Price',
      width: 100,
      headerAlign: 'center',
      align: 'center',
      renderCell: (params) => formatCurrency(params.value as number | undefined),
    },
    {
      field: 'actions',
      type: 'actions',
      headerName: 'Actions',
      width: 100,
      headerAlign: 'center',
      align: 'center',
      getActions: (params: GridRowParams) => [
        <GridActionsCellItem
          key="more"
          icon={<MoreVertIcon />}
          label="More actions"
          onClick={(event) => handleMenuOpen(event, params.id as string)}
        />,
      ],
    },
  ];

  // selectedBooking is now managed in state above

  if (loading) {
    return (
      <ProtectedRoute>
        <DashboardLayout>
          <Box display="flex" justifyContent="center" alignItems="center" height="400px">
            <CircularProgress size={60} />
          </Box>
        </DashboardLayout>
      </ProtectedRoute>
    );
  }

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <Box>
          {/* Header */}
          <Paper
            elevation={0}
            sx={{
              p: 3,
              mb: 4,
              background: 'linear-gradient(135deg, #1e293b 0%, #0c1220ff 100%)',
              color: 'white',
              borderRadius: 2,
            }}
          >
            <Box display="flex" justifyContent="space-between" alignItems="center">
              <Box>
                <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', mb: 1 }}>
                  Bookings Management
                </Typography>
                <Typography variant="body1" sx={{ opacity: 0.9 }}>
                  Real-time booking management and provider assignment.
                </Typography>
              </Box>
              <Box display="flex" alignItems="center" gap={2}>
                <Badge badgeContent={getStatusCount('Pending')} color="warning">
                  <ScheduleIcon />
                </Badge>
                <Typography variant="body2" sx={{ opacity: 0.9 }}>
                  Live Updates
                </Typography>
              </Box>
            </Box>
          </Paper>

          {/* Error Alert */}
          {error && (
            <Alert severity="error" sx={{ mb: 2 }}>
              {error}
            </Alert>
          )}

          {/* Content */}
          <Card elevation={3}>
            <CardContent sx={{ p: 0 }}>
              {/* Status Tabs */}
              <Box sx={{ borderBottom: 1, borderColor: 'divider', px: 3, pt: 3 }}>
                <Tabs value={tabValue} onChange={handleTabChange} aria-label="booking status tabs">
                  {statusTabs.map((status, index) => (
                    <Tab
                      key={status}
                      label={
                        <Badge badgeContent={getStatusCount(status)} color="primary" showZero>
                          {status}
                        </Badge>
                      }
                      id={`booking-tab-${index}`}
                      aria-controls={`booking-tabpanel-${index}`}
                    />
                  ))}
                </Tabs>
              </Box>

              {/* Data Grid */}
              <TabPanel value={tabValue} index={tabValue}>
                <Box sx={{ p: 3 }}>
                  <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold', mb: 3 }}>
                    {statusTabs[tabValue]} Bookings ({filteredBookings.length})
                  </Typography>
                  
                  <Box sx={{ height: 600, width: '100%' }}>
                    <DataGrid
                      rows={filteredBookings}
                      columns={columns}
                      pageSizeOptions={[10, 25, 50]}
                      initialState={{
                        pagination: {
                          paginationModel: { page: 0, pageSize: 10 },
                        },
                      }}
                      disableRowSelectionOnClick
                      sx={{
                        border: 0,
                        '& .MuiDataGrid-cell:focus': {
                          outline: 'none',
                        },
                        '& .MuiDataGrid-row:hover': {
                          backgroundColor: 'rgba(0, 0, 0, 0.04)',
                        },
                      }}
                    />
                  </Box>
                </Box>
              </TabPanel>
            </CardContent>
          </Card>

          {/* Action Menu */}
          <Menu
            anchorEl={anchorEl}
            open={Boolean(anchorEl)}
            onClose={handleMenuClose}
            anchorOrigin={{ vertical: 'bottom', horizontal: 'right' }}
            transformOrigin={{ vertical: 'top', horizontal: 'right' }}
          >
            <MenuItem onClick={handleOpenDrawer}>
              <InfoIcon sx={{ mr: 1, color: 'primary.main' }} />
              View Details
            </MenuItem>
            
            {selectedBooking?.status === 'Pending' && !selectedBooking.providerId && (
              <MenuItem onClick={handleAssignProvider} disabled={assignLoading}>
                <AssignmentIcon sx={{ mr: 1, color: 'primary.main' }} />
                Assign Provider
              </MenuItem>
            )}
            
            {selectedBooking?.status === 'Active' && (
              <MenuItem onClick={() => handleUpdateStatus('Completed')}>
                <CheckCircleIcon sx={{ mr: 1, color: 'success.main' }} />
                Mark Completed
              </MenuItem>
            )}
            
            {(selectedBooking?.status === 'Pending' || selectedBooking?.status === 'Active') && (
              <MenuItem onClick={() => handleUpdateStatus('Canceled')}>
                <CancelIcon sx={{ mr: 1, color: 'error.main' }} />
                Cancel Booking
              </MenuItem>
            )}
          </Menu>

          {/* Provider Assignment Dialog */}
          <Dialog
            open={assignDialogOpen}
            onClose={() => setAssignDialogOpen(false)}
            maxWidth="sm"
            fullWidth
            aria-labelledby="assign-provider-dialog-title"
          >
            <DialogTitle id="assign-provider-dialog-title">
              Assign Provider
              {selectedBooking && (
                <Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>
                  Service: {selectedBooking.service} | Category: {selectedBooking.serviceCategory}
                </Typography>
              )}
            </DialogTitle>
            <DialogContent>
              {assignLoading ? (
                <Box display="flex" justifyContent="center" py={3}>
                  <CircularProgress />
                </Box>
              ) : availableProviders.length > 0 ? (
                <List>
                  {availableProviders.map((provider, index) => (
                    <React.Fragment key={provider.id}>
                      <ListItem
                        component="div"
                        onClick={() => handleProviderSelect(provider)}
                        sx={{
                          borderRadius: 1,
                          mb: 1,
                          border: selectedProvider?.id === provider.id ? 2 : 1,
                          borderColor: selectedProvider?.id === provider.id ? 'primary.main' : 'grey.300',
                          cursor: 'pointer',
                          '&:hover': {
                            backgroundColor: 'action.hover',
                          },
                        }}
                      >
                        <ListItemAvatar>
                          <Avatar>
                            <PersonIcon />
                          </Avatar>
                        </ListItemAvatar>
                        <ListItemText
                          primary={
                            <Box display="flex" alignItems="center" gap={1}>
                              {provider.name}
                              {provider.isOnline ? (
                                <OnlineIcon color="success" fontSize="small" />
                              ) : (
                                <OfflineIcon color="disabled" fontSize="small" />
                              )}
                            </Box>
                          }
                          secondary={
                            <Box>
                              <Box display="flex" alignItems="center" gap={1} mt={0.5}>
                                <Rating value={provider.averageRating} readOnly size="small" precision={0.1} />
                                <Typography variant="caption">
                                  {provider.averageRating.toFixed(1)}
                                </Typography>
                              </Box>
                              <Typography variant="caption" color="text.secondary">
                                {provider.serviceCategory}
                              </Typography>
                            </Box>
                          }
                        />
                      </ListItem>
                      {index < availableProviders.length - 1 && <Divider />}
                    </React.Fragment>
                  ))}
                </List>
              ) : (
                <Alert severity="info">
                  No available providers found for this service category.
                </Alert>
              )}
            </DialogContent>
            <DialogActions>
              <Button onClick={() => setAssignDialogOpen(false)} color="inherit">
                Cancel
              </Button>
              <Button
                onClick={handleConfirmAssignment}
                color="primary"
                disabled={!selectedProvider || assignLoading}
                variant="contained"
              >
                {assignLoading ? <CircularProgress size={20} /> : 'Assign Provider'}
              </Button>
            </DialogActions>
          </Dialog>

          {/* Booking Detail Drawer */}
          {selectedBooking && (
            <BookingDetailDrawer
              open={drawerOpen}
              booking={{
                id: selectedBooking.id,
                serviceType: selectedBooking.service || 'Service',
                status: selectedBooking.status as 'Pending' | 'Confirmed' | 'In Progress' | 'Completed' | 'Cancelled',
                scheduledDate: selectedBooking.scheduledDate,
                scheduledTime: selectedBooking.scheduledDate.toLocaleTimeString(),
                totalAmount: selectedBooking.price || 0,
                customer: {
                  id: selectedBooking.customerId || '',
                  name: selectedBooking.customerName || 'Unknown',
                  email: '',
                  phone: '',
                },
                provider: selectedBooking.providerId ? {
                  id: selectedBooking.providerId,
                  name: selectedBooking.providerName || 'Unassigned',
                  email: '',
                  phone: '',
                } : undefined,
                location: {
                  address: selectedBooking.address || 'No address',
                  latitude: 0,
                  longitude: 0,
                },
                timeline: [],
                adminNotes: [],
              }}
              onClose={handleCloseDrawer}
              onUpdateStatus={async (bookingId, status) => {
                await handleUpdateBookingStatus(bookingId, status as 'Pending' | 'Active' | 'Completed' | 'Canceled');
              }}
              onAddNote={handleAddAdminNote}
              onResolveDispute={handleResolveDispute}
            />
          )}

          {/* Snackbar for notifications */}
          <Snackbar
            open={snackbarOpen}
            autoHideDuration={6000}
            onClose={() => setSnackbarOpen(false)}
            message={snackbarMessage}
          />
        </Box>
      </DashboardLayout>
    </ProtectedRoute>
  );
};

export default BookingsPage;
