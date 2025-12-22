'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import { PaymentService, PayoutRequest } from '@/services/paymentService';
import {
  Alert,
  Box,
  Button,
  Dialog,
  DialogActions,
  DialogContent,
  DialogContentText,
  DialogTitle,
  Snackbar,
  TextField,
  Typography,
} from '@mui/material';
import { DataGrid, GridColDef } from '@mui/x-data-grid';

function formatDate(value?: Date | null) {
  if (!value) return '—';
  try {
    return value.toLocaleString();
  } catch {
    return '—';
  }
}

export default function PaymentsPage() {
  return (
    <ProtectedRoute>
      <DashboardLayout>
        <PaymentsPageContent />
      </DashboardLayout>
    </ProtectedRoute>
  );
}

const PaymentsPageContent: React.FC = () => {
  const [rows, setRows] = useState<PayoutRequest[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');

  const [confirmOpen, setConfirmOpen] = useState(false);
  const [confirmAction, setConfirmAction] = useState<'approve' | 'reject'>('approve');
  const [confirmRequest, setConfirmRequest] = useState<PayoutRequest | null>(null);
  const [rejectReason, setRejectReason] = useState('');

  const load = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await PaymentService.listPayoutRequests(100);
      setRows(data);
    } catch (e) {
      console.error('Failed to load payout requests', e);
      setError('Failed to load payout requests.');
      setRows([]);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  const openApprove = (request: PayoutRequest) => {
    setConfirmRequest(request);
    setConfirmAction('approve');
    setRejectReason('');
    setConfirmOpen(true);
  };

  const openReject = (request: PayoutRequest) => {
    setConfirmRequest(request);
    setConfirmAction('reject');
    setRejectReason('');
    setConfirmOpen(true);
  };

  const runConfirm = async () => {
    if (!confirmRequest) return;

    try {
      setLoading(true);
      if (confirmAction === 'approve') {
        await PaymentService.approvePayoutRequest(confirmRequest.id);
        setSnackbarMessage('Payout approved');
      } else {
        await PaymentService.rejectPayoutRequest(confirmRequest.id, rejectReason.trim() || 'Rejected by admin');
        setSnackbarMessage('Payout rejected');
      }
      setSnackbarOpen(true);
      setConfirmOpen(false);
      setConfirmRequest(null);
      await load();
    } catch (e) {
      console.error('Payment action failed', e);
      setError('Action failed. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const columns = useMemo<GridColDef<PayoutRequest>[]>(
    () => [
      { field: 'id', headerName: 'Request ID', minWidth: 200, flex: 1 },
      { field: 'providerId', headerName: 'Provider', minWidth: 160, flex: 1 },
      {
        field: 'amount',
        headerName: 'Amount',
        minWidth: 120,
        valueGetter: (_, row) => row.amount,
        valueFormatter: (value, row) => `${row.currency} ${Number(value ?? 0).toFixed(0)}`,
      },
      { field: 'status', headerName: 'Status', minWidth: 120 },
      {
        field: 'createdAt',
        headerName: 'Created',
        minWidth: 180,
        valueGetter: (_, row) => row.createdAt ?? null,
        valueFormatter: (value) => formatDate(value as Date | null),
      },
      {
        field: 'processedAt',
        headerName: 'Processed',
        minWidth: 180,
        valueGetter: (_, row) => row.processedAt ?? null,
        valueFormatter: (value) => formatDate(value as Date | null),
      },
      {
        field: 'payoutMethod',
        headerName: 'Method',
        minWidth: 140,
        valueGetter: (_, row) => row.payoutMethod ?? '—',
      },
      {
        field: 'payoutAccount',
        headerName: 'Account',
        minWidth: 220,
        flex: 1,
        valueGetter: (_, row) => {
          const acct = row.payoutAccount;
          if (!acct) return '—';
          if (acct.type === 'upi' && acct.upiId) return `UPI • ${acct.upiId}`;
          if (acct.type === 'bank') {
            const last4 = acct.accountLast4 ? `•••• ${acct.accountLast4}` : '';
            const bank = acct.bankName ?? 'Bank';
            return `${bank} ${last4}`.trim();
          }
          return row.payoutAccountId ?? '—';
        },
      },
      {
        field: 'actions',
        headerName: 'Actions',
        minWidth: 220,
        sortable: false,
        filterable: false,
        renderCell: (params) => {
          const request = params.row;
          const status = (request.status || '').toLowerCase();
          const disabled = status !== 'pending';
          return (
            <Box sx={{ display: 'flex', gap: 1 }}>
              <Button
                size="small"
                variant="contained"
                onClick={() => openApprove(request)}
                disabled={disabled}
              >
                Approve
              </Button>
              <Button
                size="small"
                variant="outlined"
                color="error"
                onClick={() => openReject(request)}
                disabled={disabled}
              >
                Reject
              </Button>
            </Box>
          );
        },
      },
    ],
    [],
  );

  return (
    <Box sx={{ p: 3 }}>
      <Box sx={{ mb: 2 }}>
        <Typography variant="h5" fontWeight={800}>
          Payments
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Approve or reject provider withdrawal requests.
        </Typography>
      </Box>

      {error && (
        <Alert severity="error" sx={{ mb: 2 }}>
          {error}
        </Alert>
      )}

      <Box sx={{ height: 640, width: '100%', backgroundColor: 'background.paper', borderRadius: 2 }}>
        <DataGrid
          rows={rows}
          columns={columns}
          loading={loading}
          getRowId={(row) => row.id}
          disableRowSelectionOnClick
          initialState={{
            pagination: { paginationModel: { page: 0, pageSize: 10 } },
          }}
          pageSizeOptions={[10, 25, 50]}
        />
      </Box>

      <Dialog open={confirmOpen} onClose={() => setConfirmOpen(false)} maxWidth="sm" fullWidth>
        <DialogTitle>
          {confirmAction === 'approve' ? 'Approve payout request?' : 'Reject payout request?'}
        </DialogTitle>
        <DialogContent>
          <DialogContentText sx={{ mb: 2 }}>
            {confirmRequest
              ? `Provider: ${confirmRequest.providerId} • Amount: ${confirmRequest.currency} ${confirmRequest.amount}`
              : ''}
          </DialogContentText>
          {confirmAction === 'reject' && (
            <TextField
              label="Rejection reason"
              value={rejectReason}
              onChange={(e) => setRejectReason(e.target.value)}
              fullWidth
              multiline
              minRows={2}
            />
          )}
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setConfirmOpen(false)} disabled={loading}>
            Cancel
          </Button>
          <Button
            onClick={runConfirm}
            disabled={loading || (confirmAction === 'reject' && rejectReason.trim().length === 0)}
            color={confirmAction === 'approve' ? 'primary' : 'error'}
            variant="contained"
          >
            {confirmAction === 'approve' ? 'Approve' : 'Reject'}
          </Button>
        </DialogActions>
      </Dialog>

      <Snackbar
        open={snackbarOpen}
        autoHideDuration={2500}
        onClose={() => setSnackbarOpen(false)}
        message={snackbarMessage}
      />
    </Box>
  );
};
