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
  Gavel as DisputeIcon,
  Send as SendIcon,
  Update as UpdateIcon,
} from '@mui/icons-material';
import { format } from 'date-fns';
import dynamic from 'next/dynamic';
import { BookingService } from '@/services/userService';

const SingleLocationMap = dynamic(() => import('@/components/maps/SingleLocationMap'), {
  ssr: false,
});

interface Booking {
  id: string;
  serviceType: string;
  status: 'Pending' | 'Confirmed' | 'In Progress' | 'Completed' | 'Cancelled';
  scheduledDate: Date;
  scheduledTime: string;
  totalAmount: number;
  customer: {
    id: string;
    name: string;
    email: string;
    phone: string;
    photoURL?: string;
    address?: string;
  };
  provider?: {
    id: string;
    name: string;
    email: string;
    phone: string;
    photoURL?: string;
    rating?: number;
    serviceType?: string;
  };
  location: {
    address: string;
    latitude: number;
    longitude: number;
  };
  timeline?: {
    id: string;
    status: string;
    description: string;
    timestamp: Date;
    actor?: string;
  }[];
  adminNotes?: {
    id: string;
    adminName: string;
    note: string;
    timestamp: Date;
  }[];
  dispute?: {
    id: string;
    reason: string;
    description: string;
    status: 'Open' | 'Under Review' | 'Resolved';
    filedBy: 'customer' | 'provider';
    filedAt: Date;
  };
}

interface BookingDetailDrawerProps {
  open: boolean;
  onClose: () => void;
  booking: Booking | null;
  onUpdateStatus: (bookingId: string, status: string) => Promise<void>;
  onAddNote: (bookingId: string, note: string) => Promise<void>;
  onResolveDispute: (bookingId: string, resolution: string) => Promise<void>;
}

const statusOptions = ['Pending', 'Confirmed', 'In Progress', 'Completed', 'Cancelled'];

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

  const [notes, setNotes] = useState<Booking['adminNotes']>([]);
  const [timeline, setTimeline] = useState<Booking['timeline']>([]);
  const [loadingData, setLoadingData] = useState(false);

  useEffect(() => {
    if (booking) {
      setSelectedStatus(booking.status);
      setNewNote('');
      setDisputeResolution('');
      setError(null);
      setNotes(booking.adminNotes || []);
      setTimeline(booking.timeline || []);

      const fetchData = async () => {
        setLoadingData(true);
        try {
          const [fetchedNotes, fetchedTimeline] = await Promise.all([
            BookingService.getBookingNotes(booking.id),
            BookingService.getBookingTimeline(booking.id),
          ]);
          setNotes(fetchedNotes);
          setTimeline(fetchedTimeline);
        } catch (err) {
          console.error('Error fetching booking details:', err);
        } finally {
          setLoadingData(false);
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

  const getStatusColor = (status: Booking['status']): ChipProps['color'] => {
    switch (status) {
      case 'Completed':
        return 'success';
      case 'Confirmed':
      case 'In Progress':
        return 'primary';
      case 'Pending':
        return 'warning';
      case 'Cancelled':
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
              <Typography variant="h6">{booking.serviceType}</Typography>
            </Box>
            <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 2 }}>
              <Box>
                <Typography variant="body2" color="text.secondary">
                  Scheduled Date
                </Typography>
                <Typography variant="body1">
                  {format(booking.scheduledDate, 'MMM dd, yyyy')}
                </Typography>
              </Box>
              <Box>
                <Typography variant="body2" color="text.secondary">
                  Time
                </Typography>
                <Typography variant="body1">{booking.scheduledTime}</Typography>
              </Box>
              <Box sx={{ gridColumn: 'span 2' }}>
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                  <MoneyIcon color="success" />
                  <Typography variant="h6" color="success.main">
                    {formatCurrency(booking.totalAmount)}
                  </Typography>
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
            <Box sx={{ display: 'flex', gap: 2, alignItems: 'center', mb: 2 }}>
              <Avatar src={booking.customer.photoURL} sx={{ width: 56, height: 56 }}>
                {booking.customer.name.charAt(0)}
              </Avatar>
              <Box>
                <Typography variant="h6">{booking.customer.name}</Typography>
                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5 }}>
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                    <EmailIcon fontSize="small" color="action" />
                    <Typography variant="body2" color="text.secondary">
                      {booking.customer.email}
                    </Typography>
                  </Box>
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                    <PhoneIcon fontSize="small" color="action" />
                    <Typography variant="body2" color="text.secondary">
                      {booking.customer.phone}
                    </Typography>
                  </Box>
                </Box>
              </Box>
            </Box>
            {booking.customer.address && (
              <Box sx={{ display: 'flex', alignItems: 'flex-start', gap: 1 }}>
                <LocationIcon fontSize="small" color="action" />
                <Typography variant="body2" color="text.secondary">
                  {booking.customer.address}
                </Typography>
              </Box>
            )}
          </CardContent>
        </Card>

        {/* Provider Info */}
        {booking.provider && (
          <Card sx={{ mb: 2 }}>
            <CardContent>
              <Typography variant="subtitle1" fontWeight={600} gutterBottom>
                Provider Information
              </Typography>
              <Box sx={{ display: 'flex', gap: 2, alignItems: 'center', mb: 2 }}>
                <Avatar src={booking.provider.photoURL} sx={{ width: 56, height: 56 }}>
                  {booking.provider.name.charAt(0)}
                </Avatar>
                <Box>
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <Typography variant="h6">{booking.provider.name}</Typography>
                    {booking.provider.rating && (
                      <Chip
                        icon={<StarIcon />}
                        label={booking.provider.rating.toFixed(1)}
                        size="small"
                        color="warning"
                      />
                    )}
                  </Box>
                  <Typography variant="body2" color="text.secondary">
                    {booking.provider.serviceType}
                  </Typography>
                  <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5, mt: 0.5 }}>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                      <EmailIcon fontSize="small" color="action" />
                      <Typography variant="body2" color="text.secondary">
                        {booking.provider.email}
                      </Typography>
                    </Box>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                      <PhoneIcon fontSize="small" color="action" />
                      <Typography variant="body2" color="text.secondary">
                        {booking.provider.phone}
                      </Typography>
                    </Box>
                  </Box>
                </Box>
              </Box>
            </CardContent>
          </Card>
        )}

        {/* Job Location Map */}
        <Card sx={{ mb: 2 }}>
          <CardContent>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
              <LocationIcon color="error" />
              <Typography variant="subtitle1" fontWeight={600}>
                Job Location
              </Typography>
            </Box>
            <Typography variant="body2" color="text.secondary" gutterBottom>
              {booking.location.address}
            </Typography>
            <Box sx={{ width: '100%', height: 250 }}>
              <SingleLocationMap
                center={{
                  lat: booking.location.latitude,
                  lng: booking.location.longitude,
                }}
                height={250}
              />
            </Box>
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
                  <Step key={event.id} active completed={index < timeline.length - 1}>
                    <StepLabel
                      optional={
                        <Typography variant="caption">
                          {format(event.timestamp, 'MMM dd, yyyy hh:mm a')}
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
            {loadingData ? (
              <Box display="flex" justifyContent="center" p={2}>
                <CircularProgress size={24} />
              </Box>
            ) : notes && notes.length > 0 ? (
              <List sx={{ mb: 2 }}>
                {notes.map((note) => (
                  <React.Fragment key={note.id}>
                    <ListItem alignItems="flex-start" sx={{ px: 0 }}>
                      <ListItemAvatar>
                        <Avatar>{note.adminName.charAt(0)}</Avatar>
                      </ListItemAvatar>
                      <ListItemText
                        primary={note.adminName}
                        secondary={
                          <>
                            <Typography variant="body2" component="span" display="block">
                              {note.note}
                            </Typography>
                            <Typography variant="caption" color="text.secondary">
                              {format(note.timestamp, 'MMM dd, yyyy hh:mm a')}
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

        {/* Dispute Resolution */}
        {booking.dispute && (
          <Card sx={{ mb: 2, borderColor: 'error.main', borderWidth: 2, borderStyle: 'solid' }}>
            <CardContent>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
                <DisputeIcon color="error" />
                <Typography variant="subtitle1" fontWeight={600} color="error">
                  Dispute Open
                </Typography>
                <Chip
                  label={booking.dispute.status}
                  size="small"
                  color={booking.dispute.status === 'Resolved' ? 'success' : 'error'}
                />
              </Box>

              <Paper elevation={0} sx={{ p: 2, bgcolor: 'action.hover', mb: 2 }}>
                <Typography variant="body2" fontWeight={600} gutterBottom>
                  Reason: {booking.dispute.reason}
                </Typography>
                <Typography variant="body2" color="text.secondary" gutterBottom>
                  {booking.dispute.description}
                </Typography>
                <Typography variant="caption" color="text.secondary">
                  Filed by {booking.dispute.filedBy} on{' '}
                  {format(booking.dispute.filedAt, 'MMM dd, yyyy hh:mm a')}
                </Typography>
              </Paper>

              {booking.dispute.status !== 'Resolved' && (
                <Box>
                  <TextField
                    fullWidth
                    multiline
                    rows={3}
                    placeholder="Enter resolution details..."
                    value={disputeResolution}
                    onChange={(e) => setDisputeResolution(e.target.value)}
                    sx={{ mb: 1 }}
                    size="small"
                  />
                  <Button
                    fullWidth
                    variant="contained"
                    color="success"
                    onClick={handleResolveDispute}
                    disabled={loading || !disputeResolution.trim()}
                    startIcon={loading ? <CircularProgress size={16} /> : undefined}
                  >
                    {loading ? 'Resolving...' : 'Mark as Resolved'}
                  </Button>
                </Box>
              )}
            </CardContent>
          </Card>
        )}

        {/* Status Update */}
        <Card>
          <CardContent>
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
              <UpdateIcon color="primary" />
              <Typography variant="subtitle1" fontWeight={600}>
                Update Status
              </Typography>
            </Box>
            <Box sx={{ display: 'flex', gap: 1 }}>
              <TextField
                select
                fullWidth
                value={selectedStatus}
                onChange={(e) => setSelectedStatus(e.target.value)}
                size="small"
              >
                {statusOptions.map((status) => (
                  <MenuItem key={status} value={status}>
                    {status}
                  </MenuItem>
                ))}
              </TextField>
              <Button
                variant="contained"
                onClick={handleUpdateStatus}
                disabled={loading || selectedStatus === booking.status}
                startIcon={loading ? <CircularProgress size={16} /> : undefined}
              >
                Update
              </Button>
            </Box>
          </CardContent>
        </Card>
      </Box>
    </Drawer>
  );
}
