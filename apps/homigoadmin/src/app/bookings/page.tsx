'use client';

import React, { useState, useEffect, useCallback } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import BookingDetailDrawer from '@/components/bookings/BookingDetailDrawer';
import BookingNoteDialog from '@/components/bookings/BookingNoteDialog';
import { BookingService, Booking } from '@/services/userService';
import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';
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
  IconButton,
} from '@mui/material';
import {
  DataGrid,
  GridColDef,
  GridActionsCellItem,
  GridRowParams,
  GridPaginationModel,
} from '@mui/x-data-grid';
import {
  MoreVert as MoreVertIcon,
  Assignment as AssignmentIcon,
  CheckCircle as CheckCircleIcon,
  Info as InfoIcon,
  Cancel as CancelIcon,
} from '@mui/icons-material';

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

function TabPanel(props: TabPanelProps) {
  const { children, value, index, ...other } = props;

  return (
    <div
      role="tabpanel"
      hidden={value !== index}
      id={`simple-tabpanel-${index}`}
      aria-labelledby={`simple-tab-${index}`}
      {...other}
    >
      {value === index && (
        <Box sx={{ p: 3 }}>
          {children}
        </Box>
      )}
    </div>
  );
}

const BookingsPage = () => {
  const containerRef = React.useRef<HTMLDivElement>(null);
  const [bookings, setBookings] = useState<Booking[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [tabValue, setTabValue] = useState(0);
  const [paginationModel, setPaginationModel] = useState<GridPaginationModel>({
    page: 0,
    pageSize: 10,
  });

  // Action Menu State
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedBooking, setSelectedBooking] = useState<Booking | null>(null);

  // Drawer State
  const [drawerOpen, setDrawerOpen] = useState(false);

  // Note Dialog State
  const [noteDialogOpen, setNoteDialogOpen] = useState(false);

  // Snackbar State
  const [snackbar, setSnackbar] = useState<{ open: boolean; message: string; severity: 'success' | 'error' }>({
    open: false,
    message: '',
    severity: 'success',
  });

  const fetchBookings = useCallback(async () => {
    setLoading(true);
    try {
      let status: string | undefined;
      switch (tabValue) {
        case 1: status = 'Pending'; break;
        case 2: status = 'Confirmed'; break;
        case 3: status = 'In Progress'; break;
        case 4: status = 'Completed'; break;
        case 5: status = 'Canceled'; break;
      }

      const result = await BookingService.getBookings({ status });
      setBookings(result.data);
    } catch (err) {
      console.error(err);
      setError('Failed to fetch bookings');
    } finally {
      setLoading(false);
    }
  }, [tabValue]);

  useEffect(() => {
    fetchBookings();
  }, [fetchBookings]);

  const handleTabChange = (event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, booking: Booking) => {
    setAnchorEl(event.currentTarget);
    setSelectedBooking(booking);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedBooking(null);
  };

  const handleOpenDrawer = () => {
    setDrawerOpen(true);
    handleMenuClose();
  };

  const handleCloseDrawer = () => {
    setDrawerOpen(false);
    setSelectedBooking(null);
  };

  const handleOpenNoteDialog = () => {
    setNoteDialogOpen(true);
    handleMenuClose();
  };

  const handleUpdateStatus = async (status: string) => {
    if (!selectedBooking) return;
    try {
      await BookingService.updateStatus(selectedBooking.id, status);
      setSnackbar({ open: true, message: `Booking status updated to ${status}`, severity: 'success' });
      fetchBookings();
    } catch (err) {
      setSnackbar({ open: true, message: 'Failed to update status', severity: 'error' });
    } finally {
      handleMenuClose();
    }
  };

  const handleAddNoteSubmit = async (note: string) => {
    if (!selectedBooking) return;
    try {
      await BookingService.addAdminNote(selectedBooking.id, note);
      setSnackbar({ open: true, message: 'Note added successfully', severity: 'success' });
      // We don't necessarily need to re-fetch all bookings, but if we want to update the local state we could.
      // For now, just close dialog and show success.
    } catch (err) {
      console.error(err);
      setSnackbar({ open: true, message: 'Failed to add note', severity: 'error' });
      throw err;
    }
  };

  const handleResolveDispute = async (bookingId: string, resolution: string) => {
    try {
      await BookingService.resolveDispute(bookingId, resolution);
      setSnackbar({ open: true, message: 'Dispute resolved successfully', severity: 'success' });
      fetchBookings();
    } catch (err) {
      console.error(err);
      setSnackbar({ open: true, message: 'Failed to resolve dispute', severity: 'error' });
      throw err;
    }
  };

  const columns: GridColDef[] = [
    { field: 'id', headerName: 'ID', width: 90 },
    { field: 'serviceName', headerName: 'Service', width: 200 },
    { field: 'customerName', headerName: 'Customer', width: 150 },
    { field: 'providerName', headerName: 'Provider', width: 150 },
    {
      field: 'status',
      headerName: 'Status',
      width: 120,
      renderCell: (params) => {
        let color: 'default' | 'primary' | 'secondary' | 'error' | 'info' | 'success' | 'warning' = 'default';
        switch (params.value) {
          case 'Pending': color = 'warning'; break;
          case 'Confirmed': color = 'info'; break;
          case 'In Progress': color = 'primary'; break;
          case 'Completed': color = 'success'; break;
          case 'Canceled': color = 'error'; break;
        }
        return <Chip label={params.value} color={color} size="small" />;
      }
    },
    {
      field: 'totalPrice',
      headerName: 'Price',
      width: 100,
      valueFormatter: (params: any) => `₹${params || 0}`
    },
    {
      field: 'actions',
      type: 'actions',
      headerName: 'Actions',
      width: 80,
      getActions: (params: GridRowParams) => [
        <GridActionsCellItem
          key="view"
          icon={<MoreVertIcon />}
          label="Actions"
          onClick={(e) => handleMenuOpen(e as any, params.row)}
        />,
      ],
    },
  ];

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <Box sx={{ p: 3 }}>
          <div ref={containerRef} className="bento-section">
            <GlobalSpotlight gridRef={containerRef} />
            <ParticleCard
              className="magic-bento-card magic-bento-card--border-glow"
              enableTilt={false}
              style={{
                padding: '16px',
                marginBottom: '16px',
                background: 'linear-gradient(135deg, #1e293b 0%, #0c1220ff 100%)',
                color: 'white',
                borderRadius: 8,
              }}
            >
              <Typography variant="h5" component="h1" sx={{ fontWeight: 'bold', mb: 0.5 }}>
                Bookings Management
              </Typography>
              <Typography variant="body2" sx={{ opacity: 0.9 }}>
                Manage and track all service bookings.
              </Typography>
            </ParticleCard>

            <ParticleCard
              className="magic-bento-card magic-bento-card--border-glow"
              enableTilt={false}
              style={{ width: '100%', marginBottom: '16px', borderRadius: 12, padding: 0 }}
            >
              <Tabs value={tabValue} onChange={handleTabChange} indicatorColor="primary" textColor="primary" sx={{ p: 1 }}>
                <Tab label="All" />
                <Tab label="Pending" />
                <Tab label="Confirmed" />
                <Tab label="In Progress" />
                <Tab label="Completed" />
                <Tab label="Cancelled" />
              </Tabs>
            </ParticleCard>

            <ParticleCard
              className="magic-bento-card magic-bento-card--border-glow"
              enableTilt={false}
              style={{ borderRadius: 12 }}
            >
              <CardContent sx={{ p: 2 }}>
                <Box sx={{ width: '100%', overflowX: 'auto' }}>
                  <Box sx={{ minWidth: 1000 }}>
                    <DataGrid
                      rows={bookings}
                      columns={columns}
                      loading={loading}
                      paginationModel={paginationModel}
                      onPaginationModelChange={setPaginationModel}
                      pageSizeOptions={[10, 25, 50]}
                      autoHeight
                      disableRowSelectionOnClick
                      sx={{
                        border: 0,
                        color: 'text.primary',
                        '& .MuiDataGrid-cell:focus': {
                          outline: 'none',
                        },
                        '& .MuiDataGrid-row:hover': {
                          backgroundColor: (theme) => theme.palette.action.hover,
                        },
                        '& .MuiDataGrid-columnHeaders': {
                          color: 'text.primary',
                          fontWeight: 600,
                        },
                      }}
                    />
                  </Box>
                </Box>
              </CardContent>
            </ParticleCard>
          </div>

          <Menu
            anchorEl={anchorEl}
            open={Boolean(anchorEl)}
            onClose={handleMenuClose}
          >
            <MenuItem onClick={handleOpenDrawer}>
              <InfoIcon sx={{ mr: 1 }} /> View Details
            </MenuItem>
            <MenuItem onClick={handleOpenNoteDialog}>
              <AssignmentIcon sx={{ mr: 1 }} /> Add Note
            </MenuItem>
            {selectedBooking?.status === 'Pending' && (
              <MenuItem onClick={() => handleUpdateStatus('Confirmed')}>
                <CheckCircleIcon sx={{ mr: 1, color: 'success.main' }} /> Confirm Booking
              </MenuItem>
            )}
            {selectedBooking?.status === 'In Progress' && (
              <MenuItem onClick={() => handleUpdateStatus('Completed')}>
                <CheckCircleIcon sx={{ mr: 1, color: 'success.main' }} /> Mark Completed
              </MenuItem>
            )}
            {selectedBooking?.status !== 'Canceled' && (
              <MenuItem onClick={() => handleUpdateStatus('Canceled')}>
                <CancelIcon sx={{ mr: 1, color: 'error.main' }} /> Cancel Booking
              </MenuItem>
            )}
          </Menu>

          {selectedBooking && (
            <>
              <BookingDetailDrawer
                open={drawerOpen}
                booking={selectedBooking}
                onClose={handleCloseDrawer}
                onUpdateStatus={(id, status) => handleUpdateStatus(status)}
                onAddNote={async (id, note) => {
                  await BookingService.addAdminNote(id, note);
                  setSnackbar({ open: true, message: 'Note added successfully', severity: 'success' });
                }}
                onResolveDispute={handleResolveDispute}
              />
              <BookingNoteDialog
                open={noteDialogOpen}
                onClose={() => setNoteDialogOpen(false)}
                onSubmit={handleAddNoteSubmit}
                title={`Add Note for Booking #${selectedBooking.id}`}
              />
            </>
          )}

          <Snackbar
            open={snackbar.open}
            autoHideDuration={6000}
            onClose={() => setSnackbar({ ...snackbar, open: false })}
          >
            <Alert severity={snackbar.severity} onClose={() => setSnackbar({ ...snackbar, open: false })}>
              {snackbar.message}
            </Alert>
          </Snackbar>
        </Box>
      </DashboardLayout>
    </ProtectedRoute>
  );
};

export default BookingsPage;