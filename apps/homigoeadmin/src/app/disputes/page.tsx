'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import {
  Alert,
  Box,
  Button,
  Chip,
  Dialog,
  DialogActions,
  DialogContent,
  DialogContentText,
  DialogTitle,
  Divider,
  Drawer,
  IconButton,
  InputAdornment,
  Menu,
  MenuItem,
  Select,
  Snackbar,
  Stack,
  TextField,
  Typography,
} from '@mui/material';
import {
  DataGrid,
  GridActionsCellItem,
  GridColDef,
  GridPaginationModel,
  GridRenderCellParams,
  GridRowParams,
  GridSortModel,
} from '@mui/x-data-grid';
import {
  Check as CheckIcon,
  Delete as DeleteIcon,
  Description as DescriptionIcon,
  MoreVert as MoreVertIcon,
  Paid as PaidIcon,
  Refresh as RefreshIcon,
  Restore as RestoreIcon,
  Search as SearchIcon,
  Warning as WarningIcon,
  Close as CloseIcon,
} from '@mui/icons-material';
import {
  Dispute,
  DisputeService,
  DisputeStatus,
  IssueRefundPayload,
  UpdateDisputePayload,
} from '@/services/userService';
import { ParticleCard } from '@/components/react-bits/MagicBento';
import { CustomNoRowsOverlay } from '@/components/ui/CustomNoRowsOverlay';
import { CustomLoadingOverlay } from '@/components/ui/CustomLoadingOverlay';

const formatCurrency = (value?: number | null) => {
  const amount = typeof value === 'number' && Number.isFinite(value) ? value : 0;
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    maximumFractionDigits: 2,
  }).format(amount);
};

const statusOptions: Array<{ label: string; value: DisputeStatus | 'all' }> = [
  { label: 'All statuses', value: 'all' },
  { label: 'Pending', value: 'Pending' },
  { label: 'In Review', value: 'In Review' },
  { label: 'Resolved', value: 'Resolved' },
  { label: 'Refund Issued', value: 'Refund Issued' },
];

const DisputesPage: React.FC = () => {
  const [disputes, setDisputes] = useState<Dispute[]>([]);
  const [rowCount, setRowCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<DisputeStatus | 'all'>('all');
  const [paginationModel, setPaginationModel] = useState<GridPaginationModel>({ page: 0, pageSize: 10 });
  const [sortModel, setSortModel] = useState<GridSortModel>([
    { field: 'requestedAt', sort: 'desc' },
  ]);
  const [anchorEl, setAnchorEl] = useState<HTMLElement | null>(null);
  const [selectedDisputeId, setSelectedDisputeId] = useState<string | null>(null);
  const [drawerDisputeId, setDrawerDisputeId] = useState<string | null>(null);
  const [menuDisputeId, setMenuDisputeId] = useState<string | null>(null);
  const [actionLoading, setActionLoading] = useState(false);
  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');
  const [refundDialogOpen, setRefundDialogOpen] = useState(false);
  const [refundAmount, setRefundAmount] = useState('');
  const [refundNotes, setRefundNotes] = useState('');
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false);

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
      sortField: sort?.field ?? 'requestedAt',
      sortOrder: (sort?.sort ?? 'desc') as 'asc' | 'desc',
    };
  }, [sortModel]);

  const statusColor = useCallback((status: DisputeStatus) => {
    switch (status) {
      case 'Pending':
        return 'default'; // Gray for unresolved
      case 'In Review':
        return 'default'; // Gray for unresolved
      case 'Resolved':
        return 'success'; // Green for resolved
      case 'Refund Issued':
        return 'success'; // Green for resolved
      default:
        return 'default';
    }
  }, []);

  const loadDisputes = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);

      const { data, total } = await DisputeService.getDisputes({
        page,
        pageSize,
        search: debouncedSearch || undefined,
        sortField,
        sortOrder,
        status: statusFilter !== 'all' ? statusFilter : undefined,
      });

      setDisputes(data);
      setRowCount(total);
    } catch (err) {
      console.error('Error loading disputes:', err);
      setError('Failed to load disputes. Please try again.');
    } finally {
      setLoading(false);
    }
  }, [page, pageSize, debouncedSearch, sortField, sortOrder, statusFilter]);

  useEffect(() => {
    loadDisputes();
  }, [loadDisputes]);

  const openMenu = (event: React.MouseEvent<HTMLElement>, disputeId: string) => {
    setAnchorEl(event.currentTarget);
    setMenuDisputeId(disputeId);
    setSelectedDisputeId(disputeId);
  };

  const closeMenu = () => {
    setAnchorEl(null);
    setMenuDisputeId(null);
  };

  const handleStatusUpdate = async (payload: UpdateDisputePayload, successMessage: string) => {
    if (!selectedDisputeId) return;

    try {
      setActionLoading(true);
      await DisputeService.updateDispute(selectedDisputeId, payload);
      await loadDisputes();
      setSnackbarMessage(successMessage);
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Dispute status update failed:', err);
      setSnackbarMessage('Failed to update dispute status');
      setSnackbarOpen(true);
    } finally {
      setActionLoading(false);
      closeMenu();
    }
  };

  const handleRefundSubmit = async () => {
    if (!selectedDisputeId) return;

    const amountValue = Number(refundAmount);
    if (!amountValue || Number.isNaN(amountValue) || amountValue <= 0) {
      setSnackbarMessage('Enter a valid refund amount');
      setSnackbarOpen(true);
      return;
    }

    try {
      setActionLoading(true);
      const payload: IssueRefundPayload = {
        amount: amountValue,
        notes: refundNotes.trim() || undefined,
      };
      await DisputeService.issueRefund(selectedDisputeId, payload);
      await loadDisputes();
      setSnackbarMessage('Refund request queued');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Dispute refund failed:', err);
      setSnackbarMessage('Failed to issue refund');
      setSnackbarOpen(true);
    } finally {
      setActionLoading(false);
      setRefundDialogOpen(false);
      setRefundAmount('');
      setRefundNotes('');
      closeMenu();
    }
  };

  const handleDeleteDispute = async () => {
    if (!selectedDisputeId) return;

    try {
      setActionLoading(true);
      await DisputeService.deleteDispute(selectedDisputeId);
      await loadDisputes();
      setSnackbarMessage('Dispute deleted successfully');
      setSnackbarOpen(true);
      setDrawerDisputeId(null);
      setSelectedDisputeId(null);
    } catch (err) {
      console.error('Dispute deletion failed:', err);
      setSnackbarMessage('Failed to delete dispute');
      setSnackbarOpen(true);
    } finally {
      setActionLoading(false);
      setDeleteDialogOpen(false);
      closeMenu();
    }
  };

  const handleRowClick = (params: GridRowParams, event: React.MouseEvent) => {
    const target = event.target as HTMLElement;
    if (
      target.closest('[data-field="actions"]') ||
      target.closest('.MuiDataGrid-actionsCell') ||
      target.closest('button')
    ) {
      event.stopPropagation();
      return;
    }

    const id = String(params.id);
    const dispute = disputes.find((item) => item.id === id);
    if (dispute) {
      setDrawerDisputeId(id);
      setSelectedDisputeId(id);
    }
  };

  const columns: GridColDef[] = [
    {
      field: 'bookingId',
      headerName: 'Booking',
      width: 140,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'customerName',
      headerName: 'Customer',
      width: 190,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'providerName',
      headerName: 'Provider',
      width: 190,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'issueType',
      headerName: 'Issue',
      width: 180,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'status',
      headerName: 'Status',
      width: 150,
      headerAlign: 'center',
      align: 'center',
      renderCell: (params: GridRenderCellParams) => {
        const value = params.value as DisputeStatus;
        return (
          <Chip
            label={value}
            color={statusColor(value)}
            size="small"
            variant="filled"
          />
        );
      },
      sortable: false,
    },
    {
      field: 'totalAmount',
      headerName: 'Booking Amount',
      width: 160,
      headerAlign: 'right',
      align: 'right',
      valueFormatter: (value: number | string | null | undefined) => {
        const amount = Number(value);
        return Number.isFinite(amount) ? formatCurrency(amount) : '—';
      },
    },
    {
      field: 'requestedAt',
      headerName: 'Submitted',
      width: 180,
      headerAlign: 'left',
      align: 'left',
      valueFormatter: (value: Date | string | number | null | undefined) => {
        if (!value) return '—';
        try {
          const date = value instanceof Date ? value : new Date(value as string | number);
          if (Number.isNaN(date.getTime())) return '—';

          // Format: "Apr 12, 2024 09:30 AM"
          const options: Intl.DateTimeFormatOptions = {
            month: 'short',
            day: 'numeric',
            year: 'numeric',
            hour: 'numeric',
            minute: '2-digit',
            hour12: true,
          };
          return date.toLocaleString('en-US', options);
        } catch (err) {
          console.warn('Failed to format dispute timestamp', err);
          return '—';
        }
      },
    },
    {
      field: 'actions',
      type: 'actions',
      headerName: 'Action',
      width: 80,
      headerAlign: 'center',
      align: 'center',
      sortable: false,
      filterable: false,
      disableColumnMenu: true,
      getActions: (params: GridRowParams) => [
        <GridActionsCellItem
          key="actions"
          icon={<MoreVertIcon />}
          label="More actions"
          onClick={(event: React.MouseEvent<HTMLButtonElement>) => {
            event.stopPropagation();
            event.preventDefault();
            openMenu(event, params.id as string);
          }}
        />,
      ],
    },
  ];



  const activeDispute = drawerDisputeId ? disputes.find((item) => item.id === drawerDisputeId) ?? null : null;
  const menuDispute = menuDisputeId ? disputes.find((item) => item.id === menuDisputeId) ?? null : null;

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <Box>
          <Box sx={{ mb: 4, display: 'flex', flexDirection: { xs: 'column', md: 'row' }, justifyContent: 'space-between', alignItems: { xs: 'flex-start', md: 'center' }, gap: 2 }}>
            <Box>
              <Typography
                variant="h4"
                sx={{
                  fontWeight: 800,
                  background: 'linear-gradient(45deg, #3b82f6 30%, #ec4899 90%)',
                  WebkitBackgroundClip: 'text',
                  WebkitTextFillColor: 'transparent',
                  mb: 1,
                }}
              >
                Disputes & Refunds
              </Typography>
              <Typography variant="body1" color="text.secondary">
                Review dispute submissions, coordinate resolutions, and dispatch refunds.
              </Typography>
            </Box>
            <Stack direction={{ xs: 'column', sm: 'row' }} spacing={1.5} width={{ xs: '100%', sm: 'auto' }}>
              <TextField
                value={search}
                onChange={(event: React.ChangeEvent<HTMLInputElement>) => setSearch(event.target.value)}
                placeholder="Search..."
                size="small"
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start">
                      <SearchIcon fontSize="small" />
                    </InputAdornment>
                  ),
                }}
                sx={{ minWidth: { xs: '100%', sm: 280 } }}
              />
              <Select
                size="small"
                value={statusFilter}
                onChange={(event) => setStatusFilter(event.target.value as DisputeStatus | 'all')}
                sx={{ minWidth: 180 }}
              >
                {statusOptions.map((option) => (
                  <MenuItem key={option.value} value={option.value}>
                    {option.label}
                  </MenuItem>
                ))}
              </Select>
              <Button variant="outlined" startIcon={<RefreshIcon />} onClick={loadDisputes} disabled={loading}>
                Refresh
              </Button>
            </Stack>
          </Box>

          {error && (
            <Alert severity="error" sx={{ mb: 3 }}>
              {error}
            </Alert>
          )}

          <ParticleCard style={{ padding: 0 }}>
            <Box sx={{ width: '100%', overflowX: 'auto' }}>
              <DataGrid
                rows={disputes}
                columns={columns}
                rowCount={rowCount}
                paginationMode="server"
                paginationModel={paginationModel}
                onPaginationModelChange={setPaginationModel}
                pageSizeOptions={[10, 25, 50]}
                sortingMode="server"
                sortModel={sortModel}
                onSortModelChange={(model: GridSortModel) =>
                  setSortModel(model.length ? model : [{ field: 'requestedAt', sort: 'desc' }])
                }
                loading={loading}
                slots={{
                  noRowsOverlay: CustomNoRowsOverlay,
                  loadingOverlay: CustomLoadingOverlay,
                }}
                disableRowSelectionOnClick
                onRowClick={handleRowClick}
                sx={{
                  minHeight: 520,
                  border: 0,
                  '& .MuiDataGrid-cell:focus': { outline: 'none' },
                  '& .MuiDataGrid-row': {
                    cursor: 'pointer',
                  },
                  '& .MuiDataGrid-cell[data-field="actions"]': {
                    cursor: 'default',
                  },
                }}
              />
            </Box>
          </ParticleCard>

          <Menu
            anchorEl={anchorEl}
            open={Boolean(anchorEl)}
            onClose={closeMenu}
            anchorOrigin={{ vertical: 'bottom', horizontal: 'right' }}
            transformOrigin={{ vertical: 'top', horizontal: 'right' }}
          >
            <MenuItem
              onClick={() => handleStatusUpdate({ status: 'In Review' }, 'Marked as in review')}
              disabled={
                actionLoading ||
                menuDispute?.status === 'In Review' ||
                menuDispute?.status === 'Resolved' ||
                menuDispute?.status === 'Refund Issued'
              }
            >
              <RestoreIcon fontSize="small" sx={{ mr: 1 }} />
              Move to In Review
            </MenuItem>
            <MenuItem
              onClick={() => handleStatusUpdate({ status: 'Resolved' }, 'Dispute marked as resolved')}
              disabled={actionLoading || menuDispute?.status === 'Resolved' || menuDispute?.status === 'Refund Issued'}
            >
              <CheckIcon fontSize="small" sx={{ mr: 1 }} />
              Resolve Dispute
            </MenuItem>
            <MenuItem
              onClick={() => {
                if (menuDispute) {
                  setRefundAmount(menuDispute.totalAmount ? menuDispute.totalAmount.toFixed(2) : '');
                  setRefundNotes(menuDispute.resolutionNotes ?? '');
                }
                setRefundDialogOpen(true);
                closeMenu();
              }}
              disabled={actionLoading || menuDispute?.status === 'Refund Issued'}
            >
              <PaidIcon fontSize="small" sx={{ mr: 1 }} />
              Issue Refund
            </MenuItem>
            <Divider />
            <MenuItem
              onClick={() => {
                setDeleteDialogOpen(true);
                closeMenu();
              }}
              disabled={actionLoading}
              sx={{ color: 'error.main' }}
            >
              <DeleteIcon fontSize="small" sx={{ mr: 1 }} />
              Delete Dispute
            </MenuItem>
          </Menu>

          <Drawer
            anchor="right"
            open={Boolean(activeDispute)}
            onClose={() => {
              setDrawerDisputeId(null);
              setSelectedDisputeId(null);
            }}
            PaperProps={{ sx: { width: { xs: '100%', sm: 420 } } }}
          >
            <Box sx={{ p: 3 }}>
              <Stack direction="row" justifyContent="space-between" alignItems="center" mb={2}>
                <Stack>
                  <Typography variant="h6" fontWeight={700}>
                    Dispute Details
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    Booking {activeDispute?.bookingId}
                  </Typography>
                </Stack>
                <IconButton
                  onClick={() => {
                    setDrawerDisputeId(null);
                    setSelectedDisputeId(null);
                  }}
                >
                  <CloseIcon />
                </IconButton>
              </Stack>

              {activeDispute ? (
                <Stack spacing={2}>
                  <Stack direction="row" spacing={1} alignItems="center">
                    <WarningIcon color="error" />
                    <Typography variant="subtitle1" fontWeight={600}>
                      {activeDispute.issueType}
                    </Typography>
                  </Stack>

                  <Chip
                    label={activeDispute.status}
                    color={statusColor(activeDispute.status)}
                    size="small"
                    sx={{ alignSelf: 'flex-start' }}
                  />

                  <Divider />

                  <Stack spacing={1}>
                    <Typography variant="subtitle2" color="text.secondary">
                      Customer
                    </Typography>
                    <Typography variant="body1">{activeDispute.customerName}</Typography>
                    <Typography variant="subtitle2" color="text.secondary">
                      Provider
                    </Typography>
                    <Typography variant="body1">{activeDispute.providerName}</Typography>
                  </Stack>

                  <Divider />

                  <Stack spacing={1}>
                    <Typography variant="subtitle2" color="text.secondary">
                      Description
                    </Typography>
                    <Typography variant="body2" color="text.secondary">
                      {activeDispute.description || 'No description provided.'}
                    </Typography>
                  </Stack>

                  {activeDispute.resolutionNotes && (
                    <>
                      <Divider />
                      <Stack spacing={1}>
                        <Typography variant="subtitle2" color="text.secondary">
                          Resolution Notes
                        </Typography>
                        <Typography variant="body2" color="text.secondary">
                          {activeDispute.resolutionNotes}
                        </Typography>
                      </Stack>
                    </>
                  )}

                  {activeDispute.evidenceUrls && activeDispute.evidenceUrls.length > 0 && (
                    <>
                      <Divider />
                      <Stack spacing={1}>
                        <Typography variant="subtitle2" color="text.secondary">
                          Evidence
                        </Typography>
                        <Stack spacing={1}>
                          {activeDispute.evidenceUrls.map((url) => (
                            <Button
                              key={url}
                              href={url}
                              target="_blank"
                              rel="noopener noreferrer"
                              size="small"
                              startIcon={<DescriptionIcon />}
                            >
                              View attachment
                            </Button>
                          ))}
                        </Stack>
                      </Stack>
                    </>
                  )}

                  <Divider />

                  <Stack spacing={1}>
                    <Typography variant="subtitle2" color="text.secondary">
                      Financials
                    </Typography>
                    <Typography variant="body2">
                      Booking Amount: <strong>{formatCurrency(activeDispute.totalAmount)}</strong>
                    </Typography>
                    {typeof activeDispute.refundAmount === 'number' && (
                      <Typography variant="body2">
                        Refund Issued: <strong>{formatCurrency(activeDispute.refundAmount)}</strong>
                      </Typography>
                    )}
                  </Stack>

                  <Divider />

                  <Stack spacing={2}>
                    <Typography variant="subtitle2" color="text.secondary">
                      Actions
                    </Typography>
                    <Stack spacing={2}>
                      <Button
                        variant="outlined"
                        size="medium"
                        fullWidth
                        startIcon={<RestoreIcon />}
                        onClick={() => {
                          setSelectedDisputeId(activeDispute.id);
                          handleStatusUpdate({ status: 'In Review' }, 'Marked as in review');
                        }}
                        disabled={
                          actionLoading ||
                          activeDispute.status === 'In Review' ||
                          activeDispute.status === 'Resolved' ||
                          activeDispute.status === 'Refund Issued'
                        }
                        sx={{ justifyContent: 'flex-start' }}
                      >
                        Mark for Review
                      </Button>
                      <Button
                        variant="outlined"
                        size="medium"
                        fullWidth
                        color="success"
                        startIcon={<CheckIcon />}
                        onClick={() => {
                          setSelectedDisputeId(activeDispute.id);
                          handleStatusUpdate({ status: 'Resolved' }, 'Dispute marked as resolved');
                        }}
                        disabled={
                          actionLoading ||
                          activeDispute.status === 'Resolved' ||
                          activeDispute.status === 'Refund Issued'
                        }
                        sx={{ justifyContent: 'flex-start' }}
                      >
                        Resolve Dispute
                      </Button>
                      <Button
                        variant="outlined"
                        size="medium"
                        fullWidth
                        color="primary"
                        startIcon={<PaidIcon />}
                        onClick={() => {
                          setSelectedDisputeId(activeDispute.id);
                          setRefundAmount(activeDispute.totalAmount ? activeDispute.totalAmount.toFixed(2) : '');
                          setRefundNotes(activeDispute.resolutionNotes ?? '');
                          setRefundDialogOpen(true);
                        }}
                        disabled={actionLoading || activeDispute.status === 'Refund Issued'}
                        sx={{ justifyContent: 'flex-start' }}
                      >
                        Issue Refund
                      </Button>
                    </Stack>
                  </Stack>
                </Stack>
              ) : (
                <Typography variant="body2">Select a dispute to view its details.</Typography>
              )}
            </Box>
          </Drawer>

          <Dialog
            open={refundDialogOpen}
            onClose={() => {
              setRefundDialogOpen(false);
              setRefundAmount('');
              setRefundNotes('');
            }}
            aria-labelledby="refund-dialog-title"
            aria-describedby="refund-dialog-description"
          >
            <DialogTitle id="refund-dialog-title">Issue Refund</DialogTitle>
            <DialogContent sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
              <DialogContentText id="refund-dialog-description">
                Specify the refund amount that should be sent to the customer. A Cloud Function will
                process the payout after this request.
              </DialogContentText>
              <TextField
                label="Refund amount"
                type="number"
                value={refundAmount}
                onChange={(event: React.ChangeEvent<HTMLInputElement>) => setRefundAmount(event.target.value)}
                InputProps={{ startAdornment: <InputAdornment position="start">₹</InputAdornment> }}
                autoFocus
              />
              <TextField
                label="Internal notes"
                multiline
                minRows={3}
                placeholder="Add any context for the refund request"
                value={refundNotes}
                onChange={(event: React.ChangeEvent<HTMLInputElement>) => setRefundNotes(event.target.value)}
              />
            </DialogContent>
            <DialogActions>
              <Button
                onClick={() => {
                  setRefundDialogOpen(false);
                  setRefundAmount('');
                  setRefundNotes('');
                }}
              >
                Cancel
              </Button>
              <Button onClick={handleRefundSubmit} disabled={actionLoading} autoFocus>
                Issue Refund
              </Button>
            </DialogActions>
          </Dialog>

          <Dialog
            open={deleteDialogOpen}
            onClose={() => setDeleteDialogOpen(false)}
            aria-labelledby="delete-dialog-title"
            aria-describedby="delete-dialog-description"
          >
            <DialogTitle id="delete-dialog-title">Delete Dispute</DialogTitle>
            <DialogContent>
              <DialogContentText id="delete-dialog-description">
                Are you sure you want to delete this dispute? This action cannot be undone. The dispute
                record for booking {disputes.find((d) => d.id === selectedDisputeId)?.bookingId} will be
                permanently removed.
              </DialogContentText>
            </DialogContent>
            <DialogActions>
              <Button onClick={() => setDeleteDialogOpen(false)}>Cancel</Button>
              <Button onClick={handleDeleteDispute} disabled={actionLoading} color="error" autoFocus>
                Delete
              </Button>
            </DialogActions>
          </Dialog>

          <Snackbar
            open={snackbarOpen}
            autoHideDuration={6000}
            onClose={() => setSnackbarOpen(false)}
            message={snackbarMessage}
          />
        </Box>
      </DashboardLayout>
    </ProtectedRoute >
  );
};

export default DisputesPage;
