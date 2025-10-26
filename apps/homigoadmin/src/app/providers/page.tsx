'use client';

import React, { ComponentProps, Suspense, useCallback, useEffect, useMemo, useState } from 'react';
import { useSearchParams } from 'next/navigation';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import ProviderVerificationModal from '@/components/providers/ProviderVerificationModal';
import { useAuth } from '@/contexts/AuthContext';
import {
  Alert,
  Box,
  Button,
  Card,
  CardContent,
  Chip,
  CircularProgress,
  Dialog,
  DialogActions,
  DialogContent,
  DialogContentText,
  DialogTitle,
  InputAdornment,
  Menu,
  MenuItem,
  Paper,
  Snackbar,
  TextField,
  Typography,
  ToggleButtonGroup,
  ToggleButton,
} from '@mui/material';
import {
  DataGrid,
  GridActionsCellItem,
  GridColDef,
  GridPaginationModel,
  GridRowParams,
  GridSortModel,
} from '@mui/x-data-grid';
import {
  Block as BlockIcon,
  Cancel as CancelIcon,
  CheckCircle as CheckCircleIcon,
  MoreVert as MoreVertIcon,
  Search as SearchIcon,
} from '@mui/icons-material';
import { Provider, ProviderDetail, ProviderService } from '@/services/userService';

interface ConfirmDialogState {
  open: boolean;
  title: string;
  message: string;
  action: (() => Promise<void>) | null;
}

type ProviderStatus = Provider['status'];

type ProviderModalData = NonNullable<ComponentProps<typeof ProviderVerificationModal>['provider']>;

type ChipColor = 'default' | 'primary' | 'secondary' | 'success' | 'info' | 'warning' | 'error';

const mapProviderStatusToModal = (status: ProviderStatus | 'Pending'): ProviderModalData['status'] => {
  switch (status) {
    case 'Pending Approval':
    case 'Pending':
      return 'Pending';
    case 'Active':
    case 'Rejected':
    case 'Suspended':
      return status;
    default:
      return 'Pending';
  }
};

const mapProviderForModal = (provider: Provider): ProviderModalData => ({
  id: provider.id,
  name: provider.name,
  email: provider.email,
  phone: provider.phone ?? '',
  serviceType: provider.serviceCategory,
  bio: provider.description,
  rating: provider.averageRating,
  status: mapProviderStatusToModal(provider.status),
  documents: [],
  verificationHistory: [],
  createdAt: provider.joinDate,
});

const toDate = (value: string | Date): Date => {
  if (value instanceof Date) {
    return value;
  }

  const parsed = new Date(value);
  return Number.isNaN(parsed.getTime()) ? new Date() : parsed;
};

const mapProviderDetailToModal = (detail: ProviderDetail): ProviderModalData => ({
  id: detail.id,
  name: detail.name,
  email: detail.email,
  phone: detail.phone ?? '',
  photoURL: detail.photoURL,
  serviceType: detail.serviceType ?? detail.serviceCategory,
  experience: detail.experience,
  bio: detail.bio,
  rating: detail.rating,
  status: mapProviderStatusToModal(detail.status),
  documents: detail.documents.map((doc) => ({
    ...doc,
    uploadedAt: toDate(doc.uploadedAt),
  })),
  verificationHistory: detail.verificationHistory.map((entry) => ({
    ...entry,
    timestamp: toDate(entry.timestamp),
  })),
  createdAt: toDate(detail.createdAt),
});

const ProvidersPageContent: React.FC = () => {
  const searchParams = useSearchParams();
  const statusParam = searchParams?.get('status');
  
  const [providers, setProviders] = useState<Provider[]>([]);
  const [rowCount, setRowCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedProviderId, setSelectedProviderId] = useState<string | null>(null);
  const [menuProvider, setMenuProvider] = useState<Provider | null>(null);
  const [modalProvider, setModalProvider] = useState<ProviderModalData | null>(null);
  const [modalLoading, setModalLoading] = useState(false);
  const [verificationModalOpen, setVerificationModalOpen] = useState(false);
  const [confirmDialog, setConfirmDialog] = useState<ConfirmDialogState>({
    open: false,
    title: '',
    message: '',
    action: null,
  });
  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');
  const [paginationModel, setPaginationModel] = useState<GridPaginationModel>({ page: 0, pageSize: 10 });
  const [sortModel, setSortModel] = useState<GridSortModel>([
    { field: 'joinDate', sort: 'desc' },
  ]);
  const [search, setSearch] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<string>('all');

  const { user } = useAuth();
  const adminName = useMemo(
    () => (user?.displayName && user.displayName.trim() ? user.displayName : user?.email) || 'Admin User',
    [user],
  );

  // Set initial filter from URL parameter
  useEffect(() => {
    if (statusParam === 'pending') {
      setStatusFilter('Pending Approval');
    } else if (statusParam === 'active') {
      setStatusFilter('Active');
    }
  }, [statusParam]);

  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedSearch(search.trim());
    }, 400);

    return () => clearTimeout(handler);
  }, [search]);

  const { page, pageSize } = paginationModel;

  const { sortField, sortOrder } = useMemo(() => {
    const sort = sortModel[0];
    return {
      sortField: sort?.field ?? 'joinDate',
      sortOrder: (sort?.sort ?? 'desc') as 'asc' | 'desc',
    };
  }, [sortModel]);

  const loadProviders = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);

      const { data, total } = await ProviderService.getProviders({
        page,
        pageSize,
        search: debouncedSearch || undefined,
        sortField,
        sortOrder,
      });

      // Apply client-side status filtering
      let filteredData = data;
      if (statusFilter !== 'all') {
        filteredData = data.filter(provider => provider.status === statusFilter);
      }

      setProviders(filteredData);
      setRowCount(statusFilter !== 'all' ? filteredData.length : total);
    } catch (err) {
      console.error('Error loading providers:', err);
      setError('Failed to load providers. Please try again.');
    } finally {
      setLoading(false);
    }
  }, [page, pageSize, debouncedSearch, sortField, sortOrder, statusFilter]);

  useEffect(() => {
    loadProviders();
  }, [loadProviders]);

  const loadProviderDetails = useCallback(async (providerId: string) => {
    setModalLoading(true);
    try {
      const detail = await ProviderService.getProviderDetails(providerId);
      setModalProvider(mapProviderDetailToModal(detail));
    } catch (err) {
      console.error('Error loading provider details:', err);
      setSnackbarMessage('Failed to load provider details.');
      setSnackbarOpen(true);
    } finally {
      setModalLoading(false);
    }
  }, []);

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, providerId: string) => {
    setAnchorEl(event.currentTarget);
    setSelectedProviderId(providerId);
    const provider = providers.find((p) => p.id === providerId) ?? null;
    setMenuProvider(provider);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
  };

  const handleOpenVerificationModal = () => {
    if (!menuProvider) {
      return;
    }

    setModalProvider(mapProviderForModal(menuProvider));
    setVerificationModalOpen(true);
    loadProviderDetails(menuProvider.id);
    handleMenuClose();
  };

  const handleCloseVerificationModal = () => {
    setVerificationModalOpen(false);
    setModalProvider(null);
    setModalLoading(false);
    setMenuProvider(null);
    setSelectedProviderId(null);
  };

  const handleApproveProviderWithNotes = async (notes: string) => {
    const providerId = modalProvider?.id;
    if (!providerId) return;

    try {
      await ProviderService.approveProvider(providerId, { notes, adminName });
      await loadProviders();
      setSnackbarMessage('Provider approved successfully');
      setSnackbarOpen(true);
      handleCloseVerificationModal();
    } catch (err) {
      console.error('Error approving provider:', err);
      setSnackbarMessage('Failed to approve provider');
      setSnackbarOpen(true);
    }
  };

  const handleRejectProviderWithReason = async (reason: string, details: string) => {
    const providerId = modalProvider?.id;
    if (!providerId) return;

    try {
      await ProviderService.rejectProvider(providerId, reason, details, { adminName });
      await loadProviders();
      setSnackbarMessage('Provider rejected successfully');
      setSnackbarOpen(true);
      handleCloseVerificationModal();
    } catch (err) {
      console.error('Error rejecting provider:', err);
      setSnackbarMessage('Failed to reject provider');
      setSnackbarOpen(true);
    }
  };

  const showConfirmDialog = (title: string, message: string, action: () => Promise<void>) => {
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

  const handleConfirmAction = async () => {
    if (confirmDialog.action) {
      await confirmDialog.action();
    }
    handleConfirmClose();
  };

  const handleApproveProvider = async () => {
    const providerId = menuProvider?.id ?? selectedProviderId;
    if (!providerId) return;

    try {
      await ProviderService.approveProvider(providerId, { adminName });
      await loadProviders();
      setSnackbarMessage('Provider approved successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error approving provider:', err);
      setSnackbarMessage('Failed to approve provider');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
      setMenuProvider(null);
      setSelectedProviderId(null);
    }
  };

  const handleRejectProvider = async () => {
    const providerId = menuProvider?.id ?? selectedProviderId;
    if (!providerId) return;

    try {
      await ProviderService.rejectProvider(providerId, 'Other', 'Rejected via quick action', { adminName });
      await loadProviders();
      setSnackbarMessage('Provider rejected successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error rejecting provider:', err);
      setSnackbarMessage('Failed to reject provider');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
      setMenuProvider(null);
      setSelectedProviderId(null);
    }
  };

  const handleSuspendProvider = async () => {
    const providerId = menuProvider?.id ?? selectedProviderId;
    if (!providerId) return;

    try {
      await ProviderService.suspendProvider(providerId, { adminName });
      await loadProviders();
      setSnackbarMessage('Provider suspended successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error suspending provider:', err);
      setSnackbarMessage('Failed to suspend provider');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
      setMenuProvider(null);
      setSelectedProviderId(null);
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
      valueFormatter: ({ value }) => {
        if (typeof value !== 'number') {
          return 'N/A';
        }

        return value > 0 ? (value as number).toFixed(1) : 'N/A';
      },
    },
    {
      field: 'status',
      headerName: 'Status',
      width: 160,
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
      field: 'joinDate',
      headerName: 'Join Date',
      width: 150,
      headerAlign: 'left',
      align: 'left',
      valueFormatter: ({ value }) => {
        if (!value) {
          return '';
        }

        const raw = value as unknown;
        const date = raw instanceof Date ? raw : new Date(raw as string | number);

        return Number.isNaN(date.getTime()) ? '' : date.toLocaleDateString();
      },
    },
    {
      field: 'email',
      headerName: 'Email',
      width: 240,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'phone',
      headerName: 'Phone',
      width: 160,
      headerAlign: 'left',
      align: 'left',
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
  if (loading && providers.length === 0 && !error) {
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
              {/* Status Filter */}
              <Box sx={{ mb: 3 }}>
                <Typography variant="subtitle2" sx={{ mb: 1, fontWeight: 600 }}>
                  Filter by Status
                </Typography>
                <ToggleButtonGroup
                  value={statusFilter}
                  exclusive
                  onChange={(e, newValue) => {
                    if (newValue !== null) {
                      setStatusFilter(newValue);
                      setPaginationModel({ page: 0, pageSize: paginationModel.pageSize });
                    }
                  }}
                  size="small"
                  sx={{ flexWrap: 'wrap' }}
                >
                  <ToggleButton value="all">All</ToggleButton>
                  <ToggleButton value="Pending Approval">Pending Approval</ToggleButton>
                  <ToggleButton value="Active">Active</ToggleButton>
                  <ToggleButton value="Suspended">Suspended</ToggleButton>
                  <ToggleButton value="Rejected">Rejected</ToggleButton>
                </ToggleButtonGroup>
              </Box>

              <Box
                sx={{
                  display: 'flex',
                  flexDirection: { xs: 'column', sm: 'row' },
                  alignItems: { xs: 'stretch', sm: 'center' },
                  justifyContent: 'space-between',
                  gap: 2,
                  mb: 3,
                }}
              >
                <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold' }}>
                  Providers Overview ({rowCount} total)
                </Typography>
                <TextField
                  value={search}
                  onChange={(event) => setSearch(event.target.value)}
                  placeholder="Search by name, email or category"
                  size="small"
                  InputProps={{
                    startAdornment: (
                      <InputAdornment position="start">
                        <SearchIcon fontSize="small" />
                      </InputAdornment>
                    ),
                  }}
                  sx={{ width: { xs: '100%', sm: 320 } }}
                />
              </Box>

              <Box sx={{ height: 600, width: '100%' }}>
                <DataGrid
                  rows={providers}
                  columns={columns}
                  rowCount={rowCount}
                  paginationMode="server"
                  paginationModel={paginationModel}
                  onPaginationModelChange={setPaginationModel}
                  pageSizeOptions={[10, 25, 50]}
                  sortingMode="server"
                  sortModel={sortModel}
                  onSortModelChange={(model) =>
                    setSortModel(model.length ? model : [{ field: 'joinDate', sort: 'desc' }])
                  }
                  loading={loading}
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
            {menuProvider?.status === 'Pending Approval' && [
              <MenuItem key="review" onClick={handleOpenVerificationModal}>
                <CheckCircleIcon sx={{ mr: 1, color: 'primary.main' }} />
                Review & Verify
              </MenuItem>,
              <MenuItem
                key="approve"
                onClick={() => {
                  handleMenuClose();
                  showConfirmDialog(
                    'Approve Provider',
                    `Are you sure you want to approve "${menuProvider?.name ?? 'this provider'}"? This will allow them to start offering services on the platform.`,
                    handleApproveProvider,
                  );
                }}
              >
                <CheckCircleIcon sx={{ mr: 1, color: 'success.main' }} />
                Quick Approve
              </MenuItem>,
              <MenuItem
                key="reject"
                onClick={() => {
                  handleMenuClose();
                  showConfirmDialog(
                    'Reject Provider',
                    `Are you sure you want to reject "${menuProvider?.name ?? 'this provider'}"? This action cannot be easily undone.`,
                    handleRejectProvider,
                  );
                }}
              >
                <CancelIcon sx={{ mr: 1, color: 'error.main' }} />
                Quick Reject
              </MenuItem>
            ]}
            {menuProvider?.status === 'Active' && (
              <MenuItem
                onClick={() => {
                  handleMenuClose();
                  showConfirmDialog(
                    'Suspend Provider',
                    `Are you sure you want to suspend "${menuProvider?.name ?? 'this provider'}"? They will no longer be able to offer services until reactivated.`,
                    handleSuspendProvider,
                  );
                }}
              >
                <BlockIcon sx={{ mr: 1, color: 'warning.main' }} />
                Suspend
              </MenuItem>
            )}
          </Menu>

          {/* Confirmation Dialog */}
          <Dialog
            open={confirmDialog.open}
            onClose={handleConfirmClose}
            aria-labelledby="provider-confirm-dialog-title"
            aria-describedby="provider-confirm-dialog-description"
          >
            <DialogTitle id="provider-confirm-dialog-title">{confirmDialog.title}</DialogTitle>
            <DialogContent>
              <DialogContentText id="provider-confirm-dialog-description">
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

          {/* Provider Verification Modal */}
          {modalProvider && (
            <ProviderVerificationModal
              open={verificationModalOpen}
              provider={modalProvider}
              isLoadingDetails={modalLoading}
              onClose={handleCloseVerificationModal}
              onApprove={handleApproveProviderWithNotes}
              onReject={handleRejectProviderWithReason}
            />
          )}
        </Box>
      </DashboardLayout>
    </ProtectedRoute>
  );
};

const ProvidersPage: React.FC = () => (
  <Suspense fallback={<div />}> 
    <ProvidersPageContent />
  </Suspense>
);

export default ProvidersPage;