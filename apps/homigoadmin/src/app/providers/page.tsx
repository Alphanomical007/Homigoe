'use client';

import React, { useState, useEffect } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/DashboardLayout';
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
  Rating,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogContentText,
  DialogActions,
  Button,
} from '@mui/material';
import {
  DataGrid,
  GridColDef,
  GridActionsCellItem,
  GridRowParams,
} from '@mui/x-data-grid';
import {
  MoreVert as MoreVertIcon,
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  Block as BlockIcon,
} from '@mui/icons-material';
import { ProviderService, Provider } from '@/services/userService';

type ProviderStatus = Provider['status'];

type ChipColor = 'default' | 'primary' | 'secondary' | 'error' | 'info' | 'success' | 'warning';

const ProvidersPage: React.FC = () => {
  const [providers, setProviders] = useState<Provider[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedProviderId, setSelectedProviderId] = useState<string | null>(null);
  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');
  const [confirmDialog, setConfirmDialog] = useState<{
    open: boolean;
    title: string;
    message: string;
    action: (() => void) | null;
  }>({
    open: false,
    title: '',
    message: '',
    action: null,
  });

  // Fetch providers on component mount
  useEffect(() => {
    loadProviders();
  }, []);

  const loadProviders = async () => {
    try {
      setLoading(true);
      setError(null);
      const fetchedProviders = await ProviderService.getAllProviders();
      setProviders(fetchedProviders);
    } catch (err) {
      console.error('Error loading providers:', err);
      setError('Failed to load providers. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, providerId: string) => {
    setAnchorEl(event.currentTarget);
    setSelectedProviderId(providerId);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedProviderId(null);
  };

  const showConfirmDialog = (title: string, message: string, action: () => void) => {
    setConfirmDialog({
      open: true,
      title,
      message,
      action,
    });
  };

  const handleConfirmClose = () => {
    setConfirmDialog({
      open: false,
      title: '',
      message: '',
      action: null,
    });
  };

  const handleConfirmAction = () => {
    if (confirmDialog.action) {
      confirmDialog.action();
    }
    handleConfirmClose();
  };

  const handleApproveProvider = async () => {
    if (!selectedProviderId) return;

    try {
      await ProviderService.approveProvider(selectedProviderId);
      setProviders(prevProviders =>
        prevProviders.map(provider =>
          provider.id === selectedProviderId ? { ...provider, status: 'Active' } : provider
        )
      );
      setSnackbarMessage('Provider approved successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error approving provider:', err);
      setSnackbarMessage('Failed to approve provider');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
    }
  };

  const handleRejectProvider = async () => {
    if (!selectedProviderId) return;

    try {
      await ProviderService.rejectProvider(selectedProviderId);
      setProviders(prevProviders =>
        prevProviders.map(provider =>
          provider.id === selectedProviderId ? { ...provider, status: 'Rejected' } : provider
        )
      );
      setSnackbarMessage('Provider rejected successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error rejecting provider:', err);
      setSnackbarMessage('Failed to reject provider');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
    }
  };

  const handleSuspendProvider = async () => {
    if (!selectedProviderId) return;

    try {
      await ProviderService.suspendProvider(selectedProviderId);
      setProviders(prevProviders =>
        prevProviders.map(provider =>
          provider.id === selectedProviderId ? { ...provider, status: 'Suspended' } : provider
        )
      );
      setSnackbarMessage('Provider suspended successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error suspending provider:', err);
      setSnackbarMessage('Failed to suspend provider');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
    }
  };

  const getStatusColor = (status: ProviderStatus): ChipColor => {
    switch (status) {
      case 'Active':
        return 'success';
      case 'Pending Approval':
        return 'warning';
      case 'Rejected':
        return 'error';
      case 'Suspended':
        return 'default';
      default:
        return 'default';
    }
  };

  const columns: GridColDef[] = [
    {
      field: 'id',
      headerName: 'Provider ID',
      width: 150,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'name',
      headerName: 'Name',
      width: 200,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'serviceCategory',
      headerName: 'Service Category',
      width: 180,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'averageRating',
      headerName: 'Average Rating',
      width: 150,
      headerAlign: 'center',
      align: 'center',
      renderCell: (params) => (
        <Box display="flex" alignItems="center" gap={1}>
          <Rating value={params.value} readOnly size="small" precision={0.1} />
          <Typography variant="caption">
            {params.value > 0 ? params.value.toFixed(1) : 'N/A'}
          </Typography>
        </Box>
      ),
    },
    {
      field: 'status',
      headerName: 'Status',
      width: 150,
      headerAlign: 'center',
      align: 'center',
      renderCell: (params) => (
        <Chip
          label={params.value}
          color={getStatusColor(params.value as ProviderStatus)}
          size="small"
          variant="filled"
        />
      ),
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

  const selectedProvider = selectedProviderId ? providers.find(p => p.id === selectedProviderId) : null;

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
              background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
              color: 'white',
              borderRadius: 2,
            }}
          >
            <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', mb: 1 }}>
              Providers Management
            </Typography>
            <Typography variant="body1" sx={{ opacity: 0.9 }}>
              Manage service providers and their offerings.
            </Typography>
          </Paper>

          {/* Error Alert */}
          {error && (
            <Alert severity="error" sx={{ mb: 2 }}>
              {error}
            </Alert>
          )}

          {/* Content */}
          <Card elevation={3}>
            <CardContent sx={{ p: 3 }}>
              <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold', mb: 3 }}>
                Providers Overview ({providers.length} total)
              </Typography>
              
              <Box sx={{ height: 600, width: '100%' }}>
                <DataGrid
                  rows={providers}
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
            {selectedProvider?.status === 'Pending Approval' && (
              <>
                <MenuItem onClick={() => {
                  handleMenuClose();
                  showConfirmDialog(
                    'Approve Provider',
                    `Are you sure you want to approve "${selectedProvider.name}"? This will allow them to start offering services on the platform.`,
                    handleApproveProvider
                  );
                }}>
                  <CheckCircleIcon sx={{ mr: 1, color: 'success.main' }} />
                  Approve
                </MenuItem>
                <MenuItem onClick={() => {
                  handleMenuClose();
                  showConfirmDialog(
                    'Reject Provider',
                    `Are you sure you want to reject "${selectedProvider.name}"? This action cannot be easily undone.`,
                    handleRejectProvider
                  );
                }}>
                  <CancelIcon sx={{ mr: 1, color: 'error.main' }} />
                  Reject
                </MenuItem>
              </>
            )}
            {selectedProvider?.status === 'Active' && (
              <MenuItem onClick={() => {
                handleMenuClose();
                showConfirmDialog(
                  'Suspend Provider',
                  `Are you sure you want to suspend "${selectedProvider.name}"? They will no longer be able to offer services until reactivated.`,
                  handleSuspendProvider
                );
              }}>
                <BlockIcon sx={{ mr: 1, color: 'warning.main' }} />
                Suspend
              </MenuItem>
            )}
          </Menu>

          {/* Confirmation Dialog */}
          <Dialog
            open={confirmDialog.open}
            onClose={handleConfirmClose}
            aria-labelledby="alert-dialog-title"
            aria-describedby="alert-dialog-description"
          >
            <DialogTitle id="alert-dialog-title">
              {confirmDialog.title}
            </DialogTitle>
            <DialogContent>
              <DialogContentText id="alert-dialog-description">
                {confirmDialog.message}
              </DialogContentText>
            </DialogContent>
            <DialogActions>
              <Button onClick={handleConfirmClose} color="inherit">
                Cancel
              </Button>
              <Button onClick={handleConfirmAction} color="primary" autoFocus>
                Confirm
              </Button>
            </DialogActions>
          </Dialog>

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

export default ProvidersPage;