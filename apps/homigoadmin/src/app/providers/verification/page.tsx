'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import PendingProviderCard from '@/components/providers/PendingProviderCard';
import {
  Alert,
  Box,
  Button,
  Card,
  CardContent,
  CircularProgress,
  InputAdornment,
  Snackbar,
  Stack,
  TextField,
  Typography,
} from '@mui/material';
import { Refresh as RefreshIcon, Search as SearchIcon } from '@mui/icons-material';
import { useAuth } from '@/contexts/AuthContext';
import { Provider, ProviderService } from '@/services/userService';

const ProvidersVerificationPage: React.FC = () => {
  const { user } = useAuth();
  const [pendingProviders, setPendingProviders] = useState<Provider[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');
  const [actioningProviderId, setActioningProviderId] = useState<string | null>(null);

  const adminName = useMemo(
    () => (user?.displayName && user.displayName.trim() ? user.displayName : user?.email) || 'Admin User',
    [user],
  );

  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedSearch(search.trim());
    }, 350);

    return () => clearTimeout(handler);
  }, [search]);

  const loadPendingProviders = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);

      const { data } = await ProviderService.getProviders({
        status: 'Pending Approval',
        search: debouncedSearch || undefined,
        fetchAll: true,
        sortField: 'joinDate',
        sortOrder: 'asc',
      });

      setPendingProviders(data);
    } catch (err) {
      console.error('Error loading pending providers:', err);
      setError('Failed to load pending providers. Please try again.');
    } finally {
      setLoading(false);
    }
  }, [debouncedSearch]);

  useEffect(() => {
    loadPendingProviders();
  }, [loadPendingProviders]);

  const handleActionWrapper = useCallback(
    async (providerId: string, action: () => Promise<void>, successMessage: string) => {
      setActioningProviderId(providerId);
      try {
        await action();
        await loadPendingProviders();
        setSnackbarMessage(successMessage);
        setSnackbarOpen(true);
      } catch (err) {
        console.error('Provider verification action failed:', err);
        setSnackbarMessage('Failed to update provider status');
        setSnackbarOpen(true);
      } finally {
        setActioningProviderId(null);
      }
    },
    [loadPendingProviders],
  );

  const handleApprove = useCallback(
    (providerId: string) =>
      handleActionWrapper(
        providerId,
        () =>
          ProviderService.approveProvider(providerId, {
            adminName,
            notes: 'Approved from verification list view',
          }),
        'Provider approved successfully',
      ),
    [handleActionWrapper, adminName],
  );

  const handleReject = useCallback(
    (providerId: string) =>
      handleActionWrapper(
        providerId,
        () =>
          ProviderService.rejectProvider(
            providerId,
            'Other',
            'Rejected from verification list view',
            { adminName },
          ),
        'Provider rejected successfully',
      ),
    [handleActionWrapper, adminName],
  );

  const filteredProviders = useMemo(() => {
    if (!debouncedSearch) {
      return pendingProviders;
    }

    const searchTerm = debouncedSearch.toLowerCase();
    return pendingProviders.filter((provider) =>
      [provider.name, provider.email, provider.serviceCategory]
        .filter(Boolean)
        .some((value) => value.toLowerCase().includes(searchTerm)),
    );
  }, [pendingProviders, debouncedSearch]);

  const isEmptyState = !loading && filteredProviders.length === 0;

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <Box>
          <Card elevation={0} sx={{ mb: 4, borderRadius: 3 }}>
            <CardContent
              sx={{
                display: 'flex',
                flexDirection: { xs: 'column', md: 'row' },
                alignItems: { xs: 'flex-start', md: 'center' },
                justifyContent: 'space-between',
                gap: 2,
              }}
            >
              <Box>
                <Typography variant="h4" fontWeight={700} gutterBottom>
                  Provider Verification
                </Typography>
                <Typography variant="body1" color="text.secondary">
                  Review and approve pending provider onboarding submissions before they can go live.
                </Typography>
              </Box>
              <Stack direction={{ xs: 'column', sm: 'row' }} spacing={1.5} width={{ xs: '100%', sm: 'auto' }}>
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
                  sx={{ minWidth: { xs: '100%', sm: 240 } }}
                />
                <Button
                  variant="outlined"
                  startIcon={<RefreshIcon />}
                  onClick={loadPendingProviders}
                  disabled={loading}
                >
                  Refresh
                </Button>
              </Stack>
            </CardContent>
          </Card>

          {error && (
            <Alert severity="error" sx={{ mb: 3 }}>
              {error}
            </Alert>
          )}

          {loading ? (
            <Box display="flex" justifyContent="center" alignItems="center" minHeight={320}>
              <CircularProgress size={64} />
            </Box>
          ) : isEmptyState ? (
            <Box
              sx={{
                textAlign: 'center',
                py: 8,
                border: '1px dashed rgba(102, 126, 234, 0.4)',
                borderRadius: 3,
              }}
            >
              <Typography variant="h6" fontWeight={600} gutterBottom>
                No pending submissions
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Providers are all caught up. New onboarding requests will appear here automatically.
              </Typography>
            </Box>
          ) : (
            <Box
              sx={{
                display: 'grid',
                gap: 3,
                gridTemplateColumns: {
                  xs: '1fr',
                  md: 'repeat(2, minmax(0, 1fr))',
                },
              }}
            >
              {filteredProviders.map((provider) => (
                <PendingProviderCard
                  key={provider.id}
                  provider={provider}
                  onApprove={() => handleApprove(provider.id)}
                  onReject={() => handleReject(provider.id)}
                  approving={actioningProviderId === provider.id}
                  rejecting={actioningProviderId === provider.id}
                />
              ))}
            </Box>
          )}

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

export default ProvidersVerificationPage;
