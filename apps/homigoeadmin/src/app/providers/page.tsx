'use client';

import React, { Suspense, useCallback, useEffect, useMemo, useState } from 'react';
import { useSearchParams } from 'next/navigation';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import ProviderVerificationModal from '@/components/providers/ProviderVerificationModal';
import ProviderActionDialog from '@/components/providers/ProviderActionDialog';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';
import {
  Alert,
  Box,
  Button,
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
import { Provider, ProviderService } from '@/services/userService';
import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';

interface ConfirmDialogState {
  open: boolean;
  title: string;
  message: string;
  action: (() => Promise<void>) | null;
}

type ProviderStatus = Provider['status'];

type ChipColor = 'default' | 'primary' | 'secondary' | 'success' | 'info' | 'warning' | 'error';

const ProvidersPageContent: React.FC = () => {
  const searchParams = useSearchParams();
  const statusParam = searchParams?.get('status');
  const containerRef = React.useRef<HTMLDivElement>(null);

  const [providers, setProviders] = useState<Provider[]>([]);
  const [rowCount, setRowCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedProviderId, setSelectedProviderId] = useState<string | null>(null);
  const [selectedProvider, setSelectedProvider] = useState<Provider | null>(null);
  const [verificationModalOpen, setVerificationModalOpen] = useState(false);
  const [confirmDialog, setConfirmDialog] = useState<ConfirmDialogState>({
    open: false,
    title: '',
    message: '',
    action: null,
  });
  const [actionDialog, setActionDialog] = useState<{
    open: boolean;
    type: 'approve' | 'reject';
    provider: Provider | null;
  }>({
    open: false,
    type: 'approve',
    provider: null,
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
  const syncDescription = 'Server-side pagination, filtering, and verification actions stay in sync with the API.';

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
        status: statusFilter !== 'all' ? statusFilter : undefined,
      });

      setProviders(data);
      setRowCount(total);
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

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, providerId: string) => {
    setAnchorEl(event.currentTarget);
    setSelectedProviderId(providerId);
    // Set selectedProvider so the Menu can check the status
    const provider = providers.find(p => p.id === providerId);
    if (provider) {
      setSelectedProvider(provider);
    }
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedProviderId(null);
  };

  const handleOpenVerificationModal = () => {
    if (selectedProviderId) {
      const provider = providers.find(p => p.id === selectedProviderId);
      if (provider) {
        setSelectedProvider(provider);
        setVerificationModalOpen(true);
        handleMenuClose();
      }
    }
  };

  const handleCloseVerificationModal = () => {
    setVerificationModalOpen(false);
    setSelectedProvider(null);
  };

  const handleApproveProviderWithNotes = async (notes: string) => {
    if (!selectedProvider) return;

    try {
      await ProviderService.approveProvider(selectedProvider.id, notes);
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
    if (!selectedProvider) return;

    try {
      await ProviderService.rejectProvider(selectedProvider.id, reason, details);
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

  const handleOpenActionDialog = (type: 'approve' | 'reject') => {
    if (selectedProvider) {
      setActionDialog({
        open: true,
        type,
        provider: selectedProvider,
      });
      handleMenuClose();
    }
  };

  const handleActionSubmit = async (data: { notes?: string; reason?: string; details?: string }) => {
    const { provider, type } = actionDialog;
    if (!provider) return;

    try {
      if (type === 'approve') {
        await ProviderService.approveProvider(provider.id, data.notes);
        setSnackbarMessage('Provider approved successfully');
      } else {
        await ProviderService.rejectProvider(provider.id, data.reason || 'Other', data.details);
        setSnackbarMessage('Provider rejected successfully');
      }
      await loadProviders();
      setSnackbarOpen(true);
    } catch (err) {
      console.error(`Error ${type}ing provider:`, err);
      setSnackbarMessage(`Failed to ${type} provider`);
      setSnackbarOpen(true);
    }
  };

  const handleSuspendProvider = async () => {
    if (!selectedProviderId) return;

    try {
      await ProviderService.suspendProvider(selectedProviderId);
      await loadProviders();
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
                Providers Management
              </Typography>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Typography variant="body2" sx={{ opacity: 0.9 }}>
                  Manage service providers and their offerings.
                </Typography>
                <InfoTooltip label="Grid fetches from ProviderService with server filters; actions refetch after completion." />
              </Box>
            </ParticleCard>

            <Box sx={{ mb: 2 }}>
              <ShadcnCallout
                title="Live verification pipeline"
                description={syncDescription}
                badge="API sync"
                tone="info"
              />
            </Box>

            {/* Error Alert */}
            {error && (
              <Alert severity="error" sx={{ mb: 2 }}>
                {error}
              </Alert>
            )}

            {/* Content */}
            <ParticleCard
              className="magic-bento-card magic-bento-card--border-glow"
              enableTilt={false}
              style={{ borderRadius: 12 }}
            >
              <CardContent sx={{ p: 2 }}>
                {/* Status Filter */}
                <Box sx={{ mb: 2 }}>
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
                    <ToggleButton value="all" size="small">All</ToggleButton>
                    <ToggleButton value="Pending Approval" size="small">Pending Approval</ToggleButton>
                    <ToggleButton value="Active" size="small">Active</ToggleButton>
                    <ToggleButton value="Suspended" size="small">Suspended</ToggleButton>
                    <ToggleButton value="Rejected" size="small">Rejected</ToggleButton>
                  </ToggleButtonGroup>
                </Box>

                <Box
                  sx={{
                    display: 'flex',
                    flexDirection: { xs: 'column', sm: 'row' },
                    alignItems: { xs: 'stretch', sm: 'center' },
                    justifyContent: 'space-between',
                    gap: 2,
                    mb: 2,
                  }}
                >
                  <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold', fontSize: '1.1rem' }}>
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

                <Box sx={{ height: 600, width: '100%', overflowX: 'auto' }}>
                  <Box sx={{ minWidth: 1000, height: '100%' }}>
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
                </Box>
              </CardContent>
            </ParticleCard>
          </div>

          {/* Action Menu */}
          <Menu
            anchorEl={anchorEl}
            open={Boolean(anchorEl)}
            onClose={handleMenuClose}
            anchorOrigin={{ vertical: 'bottom', horizontal: 'right' }}
            transformOrigin={{ vertical: 'top', horizontal: 'right' }}
          >
            {selectedProvider?.status === 'Pending Approval' && [
              <MenuItem key="review" onClick={handleOpenVerificationModal}>
                <CheckCircleIcon sx={{ mr: 1, color: 'primary.main' }} />
                Review & Verify
              </MenuItem>,
              <MenuItem
                key="approve"
                onClick={() => handleOpenActionDialog('approve')}
              >
                <CheckCircleIcon sx={{ mr: 1, color: 'success.main' }} />
                Approve
              </MenuItem>,
              <MenuItem
                key="reject"
                onClick={() => handleOpenActionDialog('reject')}
              >
                <CancelIcon sx={{ mr: 1, color: 'error.main' }} />
                Reject
              </MenuItem>
            ]}
            {selectedProvider?.status === 'Active' && (
              <MenuItem
                onClick={() => {
                  handleMenuClose();
                  showConfirmDialog(
                    'Suspend Provider',
                    `Are you sure you want to suspend "${selectedProvider.name}"? They will no longer be able to offer services until reactivated.`,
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
          {selectedProvider && (
            <ProviderVerificationModal
              open={verificationModalOpen}
              provider={{
                ...selectedProvider,
                phone: selectedProvider.phone || '',
                status: selectedProvider.status as 'Pending' | 'Active' | 'Rejected' | 'Suspended',
                createdAt: selectedProvider.joinDate || new Date(),
                documents: [],
                verificationHistory: [],
              }}
              onClose={handleCloseVerificationModal}
              onApprove={handleApproveProviderWithNotes}
              onReject={handleRejectProviderWithReason}
            />
          )}

          {/* Provider Action Dialog */}
          {actionDialog.open && actionDialog.provider && (
            <ProviderActionDialog
              open={actionDialog.open}
              onClose={() => setActionDialog({ ...actionDialog, open: false })}
              type={actionDialog.type}
              providerName={actionDialog.provider.name}
              onSubmit={handleActionSubmit}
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