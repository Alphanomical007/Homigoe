'use client';

import React, { useState, useEffect, useCallback, useRef } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import BookingDetailDrawer from '@/components/bookings/BookingDetailDrawer';
import BookingNoteDialog from '@/components/bookings/BookingNoteDialog';
import { BookingService, Booking } from '@/services/userService';
import {
  Box,
  Typography,
  CardContent,
  Menu,
  MenuItem,
  Chip,
  Alert,
  Snackbar,
  ToggleButton,
  ToggleButtonGroup,
  useTheme,
  alpha,
  TextField,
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
import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';
import { CustomNoRowsOverlay } from '@/components/ui/CustomNoRowsOverlay';
import { CustomLoadingOverlay } from '@/components/ui/CustomLoadingOverlay';

const BookingsPage = () => {
  const theme = useTheme();
  const containerRef = useRef<HTMLDivElement>(null);
  const [bookings, setBookings] = useState<Booking[]>([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState<string>('All');
  const [dateRange, setDateRange] = useState<{ start: string; end: string }>({ start: '', end: '' });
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
      const status = statusFilter !== 'All' ? statusFilter : undefined;
      const result = await BookingService.getBookings({ // eslint-disable-line @typescript-eslint/no-explicit-any
        status,
        startDate: dateRange.start ? new Date(dateRange.start) : undefined,
        endDate: dateRange.end ? new Date(dateRange.end) : undefined,
      });
      setBookings(result.data);
    } catch {
      console.error('Failed to fetch bookings');
    } finally {
      setLoading(false);
    }
  }, [statusFilter, dateRange]);

  useEffect(() => {
    fetchBookings();
  }, [fetchBookings]);

  const handleFilterChange = (event: React.MouseEvent<HTMLElement>, newStatus: string | null) => {
    if (newStatus !== null) {
      setStatusFilter(newStatus);
    }
  };

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, booking: Booking) => {
    setAnchorEl(event.currentTarget);
    setSelectedBooking(booking);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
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
      await BookingService.updateStatus(selectedBooking.id, status as Booking['status']);
      setSnackbar({ open: true, message: `Booking status updated to ${status}`, severity: 'success' });
      fetchBookings();
    } catch {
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
    { field: 'service', headerName: 'Service', width: 200, renderCell: (params) => <Typography variant="body2" fontWeight={600}>{params.value}</Typography> },
    { field: 'customerName', headerName: 'Customer', width: 150 },
    { field: 'providerName', headerName: 'Provider', width: 150 },
    {
      field: 'status',
      headerName: 'Status',
      width: 140,
      renderCell: (params) => {
        let color: 'default' | 'primary' | 'secondary' | 'error' | 'info' | 'success' | 'warning' = 'default';
        switch (params.value) {
          case 'Pending': color = 'warning'; break;
          case 'Active': color = 'info'; break;
          case 'In Progress': color = 'primary'; break;
          case 'Completed': color = 'success'; break;
          case 'Cancelled': color = 'error'; break;
        }
        return <Chip label={params.value} color={color} size="small" variant="filled" />;
      }
    },
    {
      field: 'price',
      headerName: 'Price',
      width: 100,
      valueFormatter: (value: number) => `₹${value || 0}`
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
          onClick={(e) => handleMenuOpen(e, params.row)}
        />,
      ],
    },
  ];

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <div ref={containerRef} style={{ position: 'relative', minHeight: '100%' }} className="bento-section">
          <GlobalSpotlight gridRef={containerRef} />

          <Box sx={{ mb: 4, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <Box>
              <Typography variant="h4" sx={{ fontWeight: 800, mb: 1, background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
                Bookings Management
              </Typography>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Typography variant="body1" color="text.secondary">
                  Track and manage all service requests
                </Typography>
                <InfoTooltip label="Live view of orders from Firestore." />
              </Box>
            </Box>
          </Box>

          <Box sx={{ mb: 3 }}>
            <ShadcnCallout
              title="Order Pipeline"
              description="Filter by status to manage lifecycle stages from Pending to Completed."
              badge="Live Data"
              tone="info"
              icon={<AssignmentIcon fontSize="small" />}
            />
          </Box>

          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ borderRadius: 12, overflow: 'hidden' }}
          >
            <CardContent sx={{ p: 0 }}>
              <Box sx={{ p: 2, borderBottom: `1px solid ${alpha(theme.palette.divider, 0.1)}` }}>
                <ToggleButtonGroup
                  value={statusFilter}
                  exclusive
                  onChange={handleFilterChange}
                  aria-label="booking status filter"
                  size="small"
                  sx={{ flexWrap: 'wrap', gap: 1 }}
                >
                  {['All', 'Pending', 'Active', 'In Progress', 'Completed', 'Canceled'].map((status) => (
                    <ToggleButton
                      key={status}
                      value={status}
                      sx={{
                        borderRadius: '8px !important',
                        border: '1px solid transparent',
                        '&.Mui-selected': {
                          bgcolor: alpha(theme.palette.primary.main, 0.1),
                          color: theme.palette.primary.main,
                          borderColor: alpha(theme.palette.primary.main, 0.2)
                        }
                      }}
                    >
                      {status}
                    </ToggleButton>
                  ))}
                </ToggleButtonGroup>

                <Box sx={{ display: 'flex', gap: 2, alignItems: 'center', mt: 2 }}>
                  <TextField
                    label="Start Date"
                    type="date"
                    size="small"
                    InputLabelProps={{ shrink: true }}
                    value={dateRange.start}
                    onChange={(e) => setDateRange(prev => ({ ...prev, start: e.target.value }))}
                    sx={{ width: 150 }}
                  />
                  <TextField
                    label="End Date"
                    type="date"
                    size="small"
                    InputLabelProps={{ shrink: true }}
                    value={dateRange.end}
                    onChange={(e) => setDateRange(prev => ({ ...prev, end: e.target.value }))}
                    sx={{ width: 150 }}
                  />
                  {(dateRange.start || dateRange.end) && (
                    <ToggleButton
                      value="clear"
                      size="small"
                      onClick={() => setDateRange({ start: '', end: '' })}
                      sx={{ border: 'none' }}
                    >
                      Clear Dates
                    </ToggleButton>
                  )}
                </Box>
              </Box>

              <Box sx={{ height: 600, width: '100%' }}>
                <DataGrid
                  rows={bookings}
                  columns={columns}
                  loading={loading}
                  slots={{
                    noRowsOverlay: CustomNoRowsOverlay,
                    loadingOverlay: CustomLoadingOverlay,
                  }}
                  paginationModel={paginationModel}
                  onPaginationModelChange={setPaginationModel}
                  pageSizeOptions={[10, 25, 50]}
                  disableRowSelectionOnClick
                  sx={{
                    border: 'none',
                    '& .MuiDataGrid-columnHeaders': {
                      backgroundColor: 'background.default',
                      color: 'text.primary',
                      fontWeight: 600,
                    },
                    '& .MuiDataGrid-cell': {
                      color: 'text.primary',
                    },
                    '& .MuiDataGrid-cell:focus': {
                      outline: 'none',
                    },
                    '& .MuiDataGrid-row.Mui-selected': {
                      backgroundColor: (t) => t.palette.action.selected,
                    },
                  }}
                />
              </Box>
            </CardContent>
          </ParticleCard>

          <Menu
            anchorEl={anchorEl}
            open={Boolean(anchorEl)}
            onClose={handleMenuClose}
            transformOrigin={{ horizontal: 'right', vertical: 'top' }}
            anchorOrigin={{ horizontal: 'right', vertical: 'bottom' }}
          >
            <MenuItem onClick={handleOpenDrawer}>
              <InfoIcon sx={{ mr: 1, fontSize: 20 }} /> View Details
            </MenuItem>
            <MenuItem onClick={handleOpenNoteDialog}>
              <AssignmentIcon sx={{ mr: 1, fontSize: 20 }} /> Add Note
            </MenuItem>
            {selectedBooking?.status === 'Pending' && (
              <MenuItem onClick={() => handleUpdateStatus('Active')}>
                <CheckCircleIcon sx={{ mr: 1, color: 'success.main', fontSize: 20 }} /> Confirm Booking
              </MenuItem>
            )}
            {selectedBooking?.status === 'Active' && (
              <MenuItem onClick={() => handleUpdateStatus('In Progress')}>
                <CheckCircleIcon sx={{ mr: 1, color: 'info.main', fontSize: 20 }} /> Start Job
              </MenuItem>
            )}
            {selectedBooking?.status === 'In Progress' && (
              <MenuItem onClick={() => handleUpdateStatus('Completed')}>
                <CheckCircleIcon sx={{ mr: 1, color: 'success.main', fontSize: 20 }} /> Mark Completed
              </MenuItem>
            )}
            {selectedBooking?.status !== 'Canceled' && selectedBooking?.status !== 'Completed' && (
              <MenuItem onClick={() => handleUpdateStatus('Canceled')}>
                <CancelIcon sx={{ mr: 1, color: 'error.main', fontSize: 20 }} /> Cancel Booking
              </MenuItem>
            )}
          </Menu>

          {selectedBooking && (
            <>
              <BookingDetailDrawer
                open={drawerOpen}
                // eslint-disable-next-line @typescript-eslint/no-explicit-any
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
                onSave={handleAddNoteSubmit}
                bookingId={selectedBooking.id}
              />
            </>
          )}

          <Snackbar
            open={snackbar.open}
            autoHideDuration={6000}
            onClose={() => setSnackbar({ ...snackbar, open: false })}
            anchorOrigin={{ vertical: 'bottom', horizontal: 'center' }}
          >
            <Alert severity={snackbar.severity} onClose={() => setSnackbar({ ...snackbar, open: false })}>
              {snackbar.message}
            </Alert>
          </Snackbar>
        </div>
      </DashboardLayout>
    </ProtectedRoute>
  );
};

export default BookingsPage;
