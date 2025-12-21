'use client';

import React, { useState, useEffect } from 'react';
import {
  Drawer,
  Box,
  Typography,
  IconButton,
  Chip,
  Avatar,
  Card,
  CardContent,
  Divider,
  TextField,
  Button,
  List,
  ListItem,
  ListItemText,
  ListItemAvatar,
  MenuItem,
  Alert,
  CircularProgress,
  Stepper,
  Step,
  StepLabel,
  StepContent,
  Paper,
} from '@mui/material';
import type { ChipProps } from '@mui/material';
import {
  Close as CloseIcon,
  Phone as PhoneIcon,
  Email as EmailIcon,
  LocationOn as LocationIcon,
  WorkOutline as WorkIcon,
  Star as StarIcon,
  AccessTime as TimeIcon,
  AttachMoney as MoneyIcon,
  Notes as NotesIcon,
  Send as SendIcon,
} from '@mui/icons-material';
import { format } from 'date-fns';
import dynamic from 'next/dynamic';
import { BookingService, Booking, UserService, ProviderService, User, Provider } from '@/services/userService';
import { Timestamp } from 'firebase/firestore';

const SingleLocationMap = dynamic(() => import('@/components/maps/SingleLocationMap'), {
  ssr: false,
});

interface BookingDetailDrawerProps {
  open: boolean;
  onClose: () => void;
  booking: Booking | null;
  onUpdateStatus: (bookingId: string, status: string) => Promise<void>;
  onAddNote: (bookingId: string, note: string) => Promise<void>;
  onResolveDispute: (bookingId: string, resolution: string) => Promise<void>;
}

interface BookingNote {
  id: string;
  adminName?: string;
  note: string;
  timestamp?: Date | Timestamp;
}

interface TimelineEvent {
  id: string;
  timestamp?: Date | Timestamp;
  actor?: string;
  status: string;
  description: string;
}

const statusOptions = ['Pending', 'Confirmed', 'In Progress', 'Completed', 'Canceled'];

export default function BookingDetailDrawer({
  open,
  onClose,
  booking,
  onUpdateStatus,
  onAddNote,
  onResolveDispute,
}: BookingDetailDrawerProps) {
  const [newNote, setNewNote] = useState('');
  const [disputeResolution, setDisputeResolution] = useState('');
  const [selectedStatus, setSelectedStatus] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const [notes, setNotes] = useState<BookingNote[]>([]);
  const [timeline, setTimeline] = useState<TimelineEvent[]>([]);

  const toDisplayDate = (value?: Date | Timestamp): Date | undefined => {
    if (!value) return undefined;
    if (value instanceof Date) return value;
    if (typeof value === 'object' && 'toDate' in value && typeof (value as { toDate?: () => Date }).toDate === 'function') {
      return (value as { toDate: () => Date }).toDate();
    }
    return undefined;
  };

  // Detailed State
  const [customer, setCustomer] = useState<User | null>(null);
  const [provider, setProvider] = useState<Provider | null>(null);
  const [loadingDetails, setLoadingDetails] = useState(false);

  useEffect(() => {
    if (booking) {
      setSelectedStatus(booking.status);
      setNewNote('');
      setDisputeResolution('');
      setError(null);
      setCustomer(null);
      setProvider(null);

      const fetchData = async () => {
        setLoadingDetails(true);
        try {
          const [fetchedNotes, fetchedTimeline, fetchedCustomer, fetchedProvider] = await Promise.all([
            BookingService.getBookingNotes(booking.id),
            BookingService.getBookingTimeline(booking.id),
            booking.customerId ? UserService.getUser(booking.customerId) : Promise.resolve(null),
            booking.providerId ? ProviderService.getProvider(booking.providerId) : Promise.resolve(null)
          ]);
          const normalizedNotes = fetchedNotes.map((note) => ({
            ...note,
            timestamp: toDisplayDate(note.timestamp) ?? new Date(),
          }));
          const normalizedTimeline = fetchedTimeline.map((event) => ({
            ...event,
            timestamp: toDisplayDate(event.timestamp) ?? new Date(),
          }));
          setNotes(normalizedNotes);
          setTimeline(normalizedTimeline);
          setCustomer(fetchedCustomer);
          setProvider(fetchedProvider);
        } catch (err) {
          console.error('Error fetching booking details:', err);
        } finally {
          setLoadingDetails(false);
        }
      };
      fetchData();
    }
  }, [booking]);

  const formatCurrency = (amount: number) =>
    new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 2,
    }).format(Number.isFinite(amount) ? amount : 0);

  const handleAddNote = async () => {
    if (!booking || !newNote.trim()) return;

    try {
      setLoading(true);
      setError(null);
      await onAddNote(booking.id, newNote);
      setNewNote('');
      // Refresh notes
      const updatedNotes = await BookingService.getBookingNotes(booking.id);
      const normalizedNotes = updatedNotes.map((note) => ({
        ...note,
        timestamp: toDisplayDate(note.timestamp) ?? new Date(),
      }));
      setNotes(normalizedNotes);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to add note');
    } finally {
      setLoading(false);
    }
  };

  const handleUpdateStatus = async () => {
    if (!booking || selectedStatus === booking.status) return;

    try {
      setLoading(true);
      setError(null);
      await onUpdateStatus(booking.id, selectedStatus);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to update status');
    } finally {
      setLoading(false);
    }
  };

  const handleResolveDispute = async () => {
    if (!booking || !disputeResolution.trim()) return;

    try {
      setLoading(true);
      setError(null);
      await onResolveDispute(booking.id, disputeResolution);
      setDisputeResolution('');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to resolve dispute');
    } finally {
      setLoading(false);
    }
  };

  const getStatusColor = (status: string): ChipProps['color'] => {
    switch (status) {
      case 'Completed':
        return 'success';
      case 'Confirmed':
      case 'Active':
      case 'In Progress':
        return 'primary';
      case 'Pending':
        return 'warning';
      case 'Cancelled':
      case 'Canceled':
        return 'error';
      default:
        return 'default';
    }
  };

  if (!booking) return null;

  return (
    <Drawer
      anchor="right"
      open={open}
      onClose={onClose}
      PaperProps={{
        sx: { width: { xs: '100%', sm: 600 }, p: 0 },
      }}
    >
      {/* Header */}
      <Box
        sx={{
          p: 2,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          borderBottom: 1,
          borderColor: 'divider',
          bgcolor: 'primary.main',
          color: 'white',
        }}
      >
        <Box>
          <Typography variant="h6">Booking Details</Typography>
          <Typography variant="body2" sx={{ opacity: 0.9 }}>
            ID: {booking.id}
          </Typography>
        </Box>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          <Chip
            label={booking.status}
            color={getStatusColor(booking.status)}
            size="small"
            sx={{ bgcolor: 'white', fontWeight: 600 }}
          />
          <IconButton onClick={onClose} sx={{ color: 'white' }}>
            <CloseIcon />
          </IconButton>
        </Box>
      </Box>

      {/* Content */}
      <Box sx={{ p: 3, overflowY: 'auto', height: 'calc(100vh - 80px)' }}>
        {error && (
          <Alert severity="error" sx={{ mb: 2 }} onClose={() => setError(null)}>
            {error}
          </Alert>
        )}

        {/* Service Info */}
        <Card sx={{ mb: 2 }}>
          <CardContent>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
              <WorkIcon color="primary" />
              <Typography variant="h6">{booking.service || 'Service'}</Typography>
            </Box>
            <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 2 }}>
              <Box>
                <Typography variant="body2" color="text.secondary">
                  Scheduled Date
                </Typography>
                <Typography variant="body1">
                  {booking.scheduledDate ? format(new Date(booking.scheduledDate), 'MMM dd, yyyy') : 'N/A'}
                </Typography>
              </Box>
              <Box>
                <Typography variant="body2" color="text.secondary">
                  Time
                </Typography>
                <Typography variant="body1">
                  {booking.scheduledDate ? format(new Date(booking.scheduledDate), 'hh:mm a') : 'N/A'}
                </Typography>
              </Box>
              <Box sx={{ gridColumn: 'span 2' }}>
                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5 }}>
                  {booking.pricing ? (
                    <>
                      <Box sx={{ display: 'flex', justifyContent: 'space-between' }}>
                        <Typography variant="body2" color="text.secondary">Subtotal</Typography>
                        <Typography variant="body2">{formatCurrency(booking.pricing.subtotal)}</Typography>
                      </Box>
                      {booking.pricing.tax > 0 && (
                        <Box sx={{ display: 'flex', justifyContent: 'space-between' }}>
                          <Typography variant="body2" color="text.secondary">Tax</Typography>
                          <Typography variant="body2">{formatCurrency(booking.pricing.tax)}</Typography>
                        </Box>
                      )}
                      <Divider sx={{ my: 0.5 }} />
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                        <Typography variant="subtitle1" fontWeight={600}>Total</Typography>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                          <MoneyIcon color="success" />
                          <Typography variant="h6" color="success.main">
                            {formatCurrency(booking.pricing.total)}
                          </Typography>
                        </Box>
                      </Box>
                    </>
                  ) : (
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                      <MoneyIcon color="success" />
                      <Typography variant="h6" color="success.main">
                        {formatCurrency(booking.price || 0)}
                      </Typography>
                    </Box>
                  )}
                </Box>
              </Box>
            </Box>
          </CardContent>
        </Card>

        {/* Customer Info */}
        <Card sx={{ mb: 2 }}>
          <CardContent>
            <Typography variant="subtitle1" fontWeight={600} gutterBottom>
              Customer Information
            </Typography>
            {loadingDetails ? (
              <Box display="flex" alignItems="center" gap={1}>
                <CircularProgress size={20} /> <Typography variant="body2">Loading details...</Typography>
              </Box>
            ) : customer ? (
              <>
                <Box sx={{ display: 'flex', gap: 2, alignItems: 'center', mb: 2 }}>
                  <Avatar src={customer.photoURL} sx={{ width: 56, height: 56 }}>
                    {customer.name?.charAt(0) || 'C'}
                  </Avatar>
                  <Box>
                    <Typography variant="h6">{customer.name}</Typography>
                    <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5 }}>
                      <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                        <EmailIcon fontSize="small" color="action" />
                        <Typography variant="body2" color="text.secondary">
                          {customer.email}
                        </Typography>
                      </Box>
                      {customer.phone && (
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                          <PhoneIcon fontSize="small" color="action" />
                          <Typography variant="body2" color="text.secondary">
                            {customer.phone}
                          </Typography>
                        </Box>
                      )}
                    </Box>
                  </Box>
                </Box>
                {customer.address && (
                  <Box sx={{ display: 'flex', alignItems: 'flex-start', gap: 1 }}>
                    <LocationIcon fontSize="small" color="action" />
                    <Typography variant="body2" color="text.secondary">
                      {customer.address}
                    </Typography>
                  </Box>
                )}
              </>
            ) : (
              <Typography variant="body2">
                Name: {booking.customerName} (Details not found)
              </Typography>
            )}
          </CardContent>
        </Card>

        {/* Provider Info */}
        {(booking.providerId || provider) && (
          <Card sx={{ mb: 2 }}>
            <CardContent>
              <Typography variant="subtitle1" fontWeight={600} gutterBottom>
                Provider Information
              </Typography>
              {loadingDetails ? (
                <Box display="flex" alignItems="center" gap={1}>
                  <CircularProgress size={20} /> <Typography variant="body2">Loading details...</Typography>
                </Box>
              ) : provider ? (
                <Box sx={{ display: 'flex', gap: 2, alignItems: 'center', mb: 2 }}>
                  <Avatar src={undefined} sx={{ width: 56, height: 56 }}>
                    {provider.name?.charAt(0) || 'P'}
                  </Avatar>
                  <Box>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                      <Typography variant="h6">{provider.name}</Typography>
                      {provider.averageRating && (
                        <Chip
                          icon={<StarIcon />}
                          label={provider.averageRating.toFixed(1)}
                          size="small"
                          color="warning"
                        />
                      )}
                    </Box>
                    <Typography variant="body2" color="text.secondary">
                      {provider.serviceCategory}
                    </Typography>
                    <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5, mt: 0.5 }}>
                      <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                        <EmailIcon fontSize="small" color="action" />
                        <Typography variant="body2" color="text.secondary">
                          {provider.email}
                        </Typography>
                      </Box>
                      {provider.phone && (
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                          <PhoneIcon fontSize="small" color="action" />
                          <Typography variant="body2" color="text.secondary">
                            {provider.phone}
                          </Typography>
                        </Box>
                      )}
                    </Box>
                  </Box>
                </Box>
              ) : (
                <Typography variant="body2">
                  Name: {booking.providerName || 'Pending Assignment'}
                </Typography>
              )}
            </CardContent>
          </Card>
        )}

        {/* Job Location Map - Using address from Booking since no lat/lng in flat object unless we geocode */}
        <Card sx={{ mb: 2 }}>
          <CardContent>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
              <LocationIcon color="error" />
              <Typography variant="subtitle1" fontWeight={600}>
                Job Location
              </Typography>
            </Box>
            <Typography variant="body2" color="text.secondary" gutterBottom>
              {booking.address}
            </Typography>
            {/* Map View */}
            {booking.location ? (
              <Box sx={{ width: '100%', height: 250, borderRadius: 2, overflow: 'hidden' }}>
                <SingleLocationMap
                  center={[booking.location.latitude, booking.location.longitude]}
                />
              </Box>
            ) : (
              <Box sx={{ width: '100%', height: 250, bgcolor: '#f0f0f0', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Typography variant="caption" color="text.secondary">Map view requires coordinates</Typography>
              </Box>
            )}
          </CardContent>
        </Card>

        {/* Timeline */}
        {timeline && timeline.length > 0 && (
          <Card sx={{ mb: 2 }}>
            <CardContent>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
                <TimeIcon color="primary" />
                <Typography variant="subtitle1" fontWeight={600}>
                  Status Timeline
                </Typography>
              </Box>
              <Stepper orientation="vertical">
                {timeline.map((event, index) => (
                  <Step key={event.id || index} active completed={index < timeline.length - 1}>
                    <StepLabel
                      optional={
                        <Typography variant="caption">
                          {toDisplayDate(event.timestamp) ? format(toDisplayDate(event.timestamp) as Date, 'MMM dd, yyyy hh:mm a') : ''}
                          {event.actor && ` • By: ${event.actor}`}
                        </Typography>
                      }
                    >
                      {event.status}
                    </StepLabel>
                    <StepContent>
                      <Typography variant="body2" color="text.secondary">
                        {event.description}
                      </Typography>
                    </StepContent>
                  </Step>
                ))}
              </Stepper>
            </CardContent>
          </Card>
        )}

        {/* Admin Notes */}
        <Card sx={{ mb: 2 }}>
          <CardContent>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
              <NotesIcon color="secondary" />
              <Typography variant="subtitle1" fontWeight={600}>
                Admin Notes
              </Typography>
            </Box>

            {/* Existing Notes */}
            {loadingDetails ? (
              <Box display="flex" justifyContent="center" p={2}>
                <CircularProgress size={24} />
              </Box>
            ) : notes && notes.length > 0 ? (
              <List sx={{ mb: 2 }}>
                {notes.map((note) => (
                  <React.Fragment key={note.id}>
                    <ListItem alignItems="flex-start" sx={{ px: 0 }}>
                      <ListItemAvatar>
                        <Avatar>{note.adminName?.charAt(0) || 'A'}</Avatar>
                      </ListItemAvatar>
                      <ListItemText
                        primary={note.adminName}
                        secondary={
                          <>
                            <Typography variant="body2" component="span" display="block">
                              {note.note}
                            </Typography>
                            <Typography variant="caption" color="text.secondary">
                              {toDisplayDate(note.timestamp) ? format(toDisplayDate(note.timestamp) as Date, 'MMM dd, yyyy hh:mm a') : ''}
                            </Typography>
                          </>
                        }
                      />
                    </ListItem>
                    <Divider variant="inset" component="li" />
                  </React.Fragment>
                ))}
              </List>
            ) : (
              <Typography variant="body2" color="text.secondary" sx={{ mb: 2, fontStyle: 'italic' }}>
                No notes yet.
              </Typography>
            )}

            {/* Add Note Form */}
            <Box sx={{ display: 'flex', gap: 1 }}>
              <TextField
                fullWidth
                multiline
                rows={2}
                placeholder="Add a note about this booking..."
                value={newNote}
                onChange={(e) => setNewNote(e.target.value)}
                size="small"
              />
              <Button
                variant="contained"
                onClick={handleAddNote}
                disabled={loading || !newNote.trim()}
                startIcon={loading ? <CircularProgress size={16} /> : <SendIcon />}
              >
                Add
              </Button>
            </Box>
          </CardContent>
        </Card>


      </Box>
    </Drawer>
  );
}
