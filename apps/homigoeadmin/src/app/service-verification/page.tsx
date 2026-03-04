'use client';

import React, { useEffect, useMemo, useState } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import { useAuth } from '@/contexts/AuthContext';
import { db } from '@/lib/firebase';
import {
  Alert,
  Box,
  Button,
  Chip,
  CircularProgress,
  Stack,
  Typography,
} from '@mui/material';
import {
  addDoc,
  collection,
  doc,
  getDoc,
  onSnapshot,
  orderBy,
  query,
  serverTimestamp,
  updateDoc,
} from 'firebase/firestore';

interface VerificationRequest {
  id: string;
  providerId: string;
  providerName?: string;
  requestedServices: string[];
  approvedServicesSnapshot?: string[];
  addedServices?: string[];
  removedServices?: string[];
  status: 'pending' | 'approved' | 'rejected';
  createdAt?: unknown;
  updatedAt?: unknown;
}

function ServiceVerificationPageContent() {
  const { user, loading: authLoading, isAdmin } = useAuth();
  const [requests, setRequests] = useState<VerificationRequest[]>([]);
  const [loading, setLoading] = useState(true);
  const [submittingId, setSubmittingId] = useState<string | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);

  useEffect(() => {
    if (authLoading) {
      return;
    }

    if (!user || !isAdmin) {
      setRequests([]);
      setLoading(false);
      setLoadError(null);
      return;
    }

    if (!db) {
      setLoading(false);
      setLoadError('Firestore is not configured.');
      return;
    }

    setLoading(true);
    setLoadError(null);

    const q = query(
      collection(db, 'provider_service_verification_requests'),
      orderBy('updatedAt', 'desc'),
    );

    const timeoutId = window.setTimeout(() => {
      setLoading(false);
      setLoadError((prev) => prev ?? 'Timed out while loading verification requests.');
    }, 12000);

    const unsubscribe = onSnapshot(
      q,
      (snapshot) => {
        window.clearTimeout(timeoutId);
        const next = snapshot.docs.map((item) => {
          const data = item.data() as Record<string, unknown>;
          return {
            id: item.id,
            providerId: (data.providerId as string) || item.id,
            providerName: data.providerName as string | undefined,
            requestedServices: Array.isArray(data.requestedServices)
              ? data.requestedServices.filter((value): value is string => typeof value === 'string')
              : [],
            approvedServicesSnapshot: Array.isArray(data.approvedServicesSnapshot)
              ? data.approvedServicesSnapshot.filter((value): value is string => typeof value === 'string')
              : [],
            addedServices: Array.isArray(data.addedServices)
              ? data.addedServices.filter((value): value is string => typeof value === 'string')
              : [],
            removedServices: Array.isArray(data.removedServices)
              ? data.removedServices.filter((value): value is string => typeof value === 'string')
              : [],
            status: ((data.status as string) || 'pending') as VerificationRequest['status'],
            createdAt: data.createdAt,
            updatedAt: data.updatedAt,
          } satisfies VerificationRequest;
        });

        setRequests(next);
        setLoadError(null);
        setLoading(false);
      },
      (error) => {
        window.clearTimeout(timeoutId);
        setLoading(false);
        setLoadError(error.message || 'Unable to load verification requests.');
      },
    );

    return () => {
      window.clearTimeout(timeoutId);
      unsubscribe();
    };
  }, [authLoading, isAdmin, user]);

  const pendingCount = useMemo(
    () => requests.filter((item) => item.status === 'pending').length,
    [requests],
  );

  const reviewRequest = async (request: VerificationRequest, action: 'approved' | 'rejected') => {
    if (!db) return;
    setSubmittingId(request.id);

    try {
      const requestRef = doc(db, 'provider_service_verification_requests', request.id);
      const reviewer = user?.email ?? user?.displayName ?? user?.uid ?? 'admin';

      if (action === 'approved') {
        const providerRef = doc(db, 'providers', request.providerId);
        const userRef = doc(db, 'users', request.providerId);

        const [providerSnap, userSnap] = await Promise.all([
          getDoc(providerRef),
          getDoc(userRef),
        ]);

        const patch: Record<string, unknown> = {
          services: request.requestedServices,
          categories: request.requestedServices,
          serviceCategory: request.requestedServices[0] ?? null,
          'providerDetails.serviceCategories': request.requestedServices,
          updatedAt: serverTimestamp(),
        };

        if (providerSnap.exists()) {
          await updateDoc(providerRef, patch);
        }

        if (userSnap.exists()) {
          await updateDoc(userRef, patch);
        }
      }

      await updateDoc(requestRef, {
        status: action,
        reviewedBy: reviewer,
        reviewedAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      });

      await addDoc(collection(db, 'notifications'), {
        userId: request.providerId,
        type: 'service_verification',
        title:
          action === 'approved'
            ? 'Service verification approved'
            : 'Service verification rejected',
        body:
          action === 'approved'
            ? 'Your requested services were approved. You can now receive jobs in these categories.'
            : 'Your service verification request was rejected. Please review and submit updated services.',
        metadata: {
          action,
          source: 'admin_service_verification',
          deepLink: '/profile',
          requestedServices: request.requestedServices,
        },
        channels: {
          inApp: true,
          push: true,
        },
        isRead: false,
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      });
    } finally {
      setSubmittingId(null);
    }
  };

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <Box sx={{ p: 3 }}>
          <Typography variant="h4" fontWeight={800} gutterBottom>
            Service Verification Requests
          </Typography>
          <Stack direction="row" spacing={1.5} sx={{ mb: 2, flexWrap: 'wrap' }} useFlexGap>
            <Chip color="warning" variant="outlined" label={`Pending: ${pendingCount}`} />
            <Chip color="success" variant="outlined" label={`Approved: ${requests.filter((item) => item.status === 'approved').length}`} />
            <Chip color="default" variant="outlined" label={`Rejected: ${requests.filter((item) => item.status === 'rejected').length}`} />
          </Stack>

          {loading ? (
            <Box sx={{ py: 6, display: 'flex', justifyContent: 'center' }}>
              <CircularProgress />
            </Box>
          ) : loadError ? (
            <Alert severity="error">{loadError}</Alert>
          ) : requests.length == 0 ? (
            <Alert severity="info">No service verification requests found.</Alert>
          ) : (
            <Stack spacing={2}>
              {requests.map((item) => {
                const isBusy = submittingId === item.id;
                const isPending = item.status === 'pending';

                return (
                  <Box
                    key={item.id}
                    sx={{
                      p: 2,
                      borderRadius: 2,
                      border: '1px solid',
                      borderColor: 'divider',
                      backgroundColor: 'background.paper',
                    }}
                  >
                    <Stack
                      direction={{ xs: 'column', md: 'row' }}
                      justifyContent="space-between"
                      spacing={2}
                    >
                      <Box>
                        <Typography fontWeight={700}>
                          {item.providerName?.trim() || 'Provider'}
                        </Typography>
                        <Typography variant="body2" color="text.secondary">
                          Provider ID: {item.providerId}
                        </Typography>
                        <Stack direction="row" spacing={1} sx={{ mt: 1, flexWrap: 'wrap' }} useFlexGap>
                          <Chip
                            size="small"
                            color={
                              item.status === 'pending'
                                ? 'warning'
                                : item.status === 'approved'
                                  ? 'success'
                                  : 'default'
                            }
                            label={item.status.toUpperCase()}
                          />
                        </Stack>
                      </Box>

                      <Stack direction="row" spacing={1} alignSelf={{ xs: 'flex-start', md: 'center' }}>
                        <Button
                          variant="contained"
                          disabled={!isPending || isBusy}
                          onClick={() => reviewRequest(item, 'approved')}
                        >
                          Approve
                        </Button>
                        <Button
                          variant="outlined"
                          color="error"
                          disabled={!isPending || isBusy}
                          onClick={() => reviewRequest(item, 'rejected')}
                        >
                          Reject
                        </Button>
                      </Stack>
                    </Stack>

                    <Box sx={{ mt: 1.5 }}>
                      <Typography variant="subtitle2" fontWeight={700} gutterBottom>
                        Requested Services
                      </Typography>
                      <Stack direction="row" spacing={1} sx={{ flexWrap: 'wrap' }} useFlexGap>
                        {item.requestedServices.map((service) => (
                          <Chip key={`${item.id}-${service}`} size="small" label={service} />
                        ))}
                      </Stack>
                    </Box>
                  </Box>
                );
              })}
            </Stack>
          )}
        </Box>
      </DashboardLayout>
    </ProtectedRoute>
  );
}

export default ServiceVerificationPageContent;
