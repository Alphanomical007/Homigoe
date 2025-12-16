import React, { useState, useEffect } from 'react';
import {
  Drawer,
  Box,
  Typography,
  IconButton,
  Avatar,
  Chip,
  Stack,
  Card,
  CardContent,
  Button,
  TextField,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Tab,
  Tabs,
  CircularProgress,
  useTheme,
} from '@mui/material';
import {
  Timeline,
  TimelineItem,
  TimelineSeparator,
  TimelineConnector,
  TimelineContent,
  TimelineDot,
  TimelineOppositeContent,
} from '@mui/lab';
import {
  Close as CloseIcon,
  Email as EmailIcon,
  Phone as PhoneIcon,
  LocationOn as LocationIcon,
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  Edit as EditIcon,
  Save as SaveIcon,
  Person as PersonIcon,
  Assignment as BookingIcon,
  Description as NoteIcon,
} from '@mui/icons-material';
import { format } from 'date-fns';

import { User, UserService, AdminNote } from '@/services/userService';

interface Booking {
  id: string;
  service: string;
  date: Date;
  status: string;
  amount: number;
}

interface ActivityEvent {
  id: string;
  type: string;
  description: string;
  timestamp: Date;
}

interface UserDetailDrawerProps {
  open: boolean;
  onClose: () => void;
  user: User | null;
  onUpdateStatus: (userId: string, status: 'Active' | 'Inactive') => Promise<void>;
  onUpdateUser: (userId: string, data: Partial<User>) => Promise<void>;
  onAddNote: (userId: string, note: string) => Promise<void>;
}

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

function TabPanel(props: TabPanelProps) {
  const { children, value, index, ...other } = props;
  return (
    <div
      role="tabpanel"
      hidden={value !== index}
      id={`user-tabpanel-${index}`}
      aria-labelledby={`user-tab-${index}`}
      {...other}
    >
      {value === index && <Box sx={{ py: 2 }}>{children}</Box>}
    </div>
  );
}

// Helper to safely render strings that might be objects
const safeRender = (value: any, fallback: string = '') => {
  if (value === null || value === undefined) return fallback;
  if (typeof value === 'string') return value;
  if (typeof value === 'number') return String(value);
  if (typeof value === 'boolean') return value ? 'Yes' : 'No';
  return fallback; // If object/array, return fallback to avoid React error
};

export default function UserDetailDrawer({
  open,
  onClose,
  user,
  onUpdateStatus,
  onUpdateUser,
  onAddNote,
}: UserDetailDrawerProps) {
  const theme = useTheme();
  const [tabValue, setTabValue] = useState(0);
  const [editMode, setEditMode] = useState(false);
  const [editedUser, setEditedUser] = useState<Partial<User>>({});
  const [noteDialogOpen, setNoteDialogOpen] = useState(false);
  const [newNote, setNewNote] = useState('');
  const [notes, setNotes] = useState<AdminNote[]>([]);
  const [loadingNotes, setLoadingNotes] = useState(false);

  // Mock data - replace with real data from backend
  const userBookings: Booking[] = [
    {
      id: '1',
      service: 'House Cleaning',
      date: new Date('2024-10-05'),
      status: 'Completed',
      amount: 1500,
    },
    {
      id: '2',
      service: 'AC Repair',
      date: new Date('2024-09-20'),
      status: 'Completed',
      amount: 2500,
    },
    {
      id: '3',
      service: 'Plumbing',
      date: new Date('2024-09-10'),
      status: 'Completed',
      amount: 1800,
    },
  ];

  const activityEvents: ActivityEvent[] = [
    {
      id: '1',
      type: 'booking',
      description: 'Booked House Cleaning service',
      timestamp: new Date('2024-10-05'),
    },
    {
      id: '2',
      type: 'payment',
      description: 'Payment completed for AC Repair',
      timestamp: new Date('2024-09-20'),
    },
    {
      id: '3',
      type: 'registration',
      description: 'Account created',
      timestamp: new Date('2024-08-15'),
    },
  ];

  useEffect(() => {
    const fetchNotes = async () => {
      if (user) {
        setLoadingNotes(true);
        try {
          const fetchedNotes = await UserService.getUserNotes(user.id);
          setNotes(fetchedNotes);
        } catch (error) {
          console.error('Failed to fetch notes:', error);
        } finally {
          setLoadingNotes(false);
        }
      }
    };

    if (open && user) {
      fetchNotes();
    }
  }, [open, user]);

  const handleTabChange = (event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  const handleEditToggle = () => {
    if (!user) return;
    if (editMode) {
      // Save changes
      setEditedUser({});
    } else {
      // Enter edit mode
      setEditedUser({
        name: user.name,
        email: user.email,
        phone: user.phone,
        address: user.address,
      });
    }
    setEditMode(!editMode);
  };

  const handleSaveChanges = async () => {
    if (user && Object.keys(editedUser).length > 0) {
      await onUpdateUser(user.id, editedUser);
      setEditMode(false);
      setEditedUser({});
    }
  };

  const handleStatusToggle = async () => {
    if (user) {
      const newStatus = user.isActive ? 'Inactive' : 'Active';
      await onUpdateStatus(user.id, newStatus);
    }
  };

  const handleAddNote = async () => {
    if (user && newNote.trim()) {
      await onAddNote(user.id, newNote);
      setNewNote('');
      setNoteDialogOpen(false);
      // Refresh notes
      try {
        const fetchedNotes = await UserService.getUserNotes(user.id);
        setNotes(fetchedNotes);
      } catch (error) {
        console.error('Failed to refresh notes:', error);
      }
    }
  };

  const getStatusColor = (status: string) => {
    return status === 'Active' ? 'success' : 'error';
  };

  const getBookingStatusColor = (status: string) => {
    switch (status) {
      case 'Completed':
        return 'success';
      case 'Active':
        return 'info';
      case 'Canceled':
        return 'error';
      default:
        return 'default';
    }
  };

  if (!user && open) {
    return (
      <Drawer
        anchor="right"
        open={open}
        onClose={onClose}
        sx={{
          '& .MuiDrawer-paper': {
            width: { xs: '100%', sm: 600 },
            boxSizing: 'border-box',
            bgcolor: 'background.paper',
            backgroundImage: 'none',
          },
        }}
      >
        <Box sx={{ p: 3, display: 'flex', justifyContent: 'center', alignItems: 'center', height: '100%' }}>
          <CircularProgress />
        </Box>
      </Drawer>
    )
  }

  if (!user) return null;

  return (
    <>
      <Drawer
        anchor="right"
        open={open}
        onClose={onClose}
        sx={{
          '& .MuiDrawer-paper': {
            width: { xs: '100%', sm: 600 },
            boxSizing: 'border-box',
            bgcolor: 'background.paper',
            backgroundImage: 'none',
            color: 'text.primary',
          },
        }}
      >
        <Box sx={{ height: '100%', display: 'flex', flexDirection: 'column', bgcolor: 'background.paper' }}>
          {/* Header */}
          <Box sx={{ p: 3, borderBottom: 1, borderColor: 'divider' }}>
            <Stack direction="row" justifyContent="space-between" alignItems="center" mb={2}>
              <Typography variant="h6" color="text.primary">User Details</Typography>
              <IconButton onClick={onClose} sx={{ color: 'text.secondary' }}>
                <CloseIcon />
              </IconButton>
            </Stack>

            <Stack direction="row" spacing={2} alignItems="center">
              <Avatar
                src={user.photoURL}
                alt={user.name || 'User'}
                sx={{ width: 80, height: 80, fontSize: '2rem' }}
              >
                {safeRender(user.name, 'U').charAt(0).toUpperCase()}
              </Avatar>
              <Box>
                <Typography variant="h5" fontWeight={600} color="text.primary">
                  {safeRender(user.name, 'Unnamed User')}
                </Typography>
                <Stack direction="row" spacing={1} alignItems="center" mt={0.5}>
                  <Chip
                    label={user.isActive ? 'Active' : 'Inactive'}
                    color={getStatusColor(user.isActive ? 'Active' : 'Inactive') as any}
                    size="small"
                  />
                  <Typography variant="body2" color="text.secondary">
                    Member since {user.signupDate ? format(new Date(user.signupDate), 'MMM yyyy') : 'N/A'}
                  </Typography>
                </Stack>
              </Box>
            </Stack>
          </Box>

          {/* Actions */}
          <Box sx={{ p: 2, borderBottom: 1, borderColor: 'divider', bgcolor: theme.palette.mode === 'dark' ? 'action.hover' : 'background.default' }}>
            <Stack direction="row" spacing={2}>
              <Button
                variant="outlined"
                startIcon={editMode ? <SaveIcon /> : <EditIcon />}
                onClick={editMode ? handleSaveChanges : handleEditToggle}
                fullWidth
              >
                {editMode ? 'Save Changes' : 'Edit Profile'}
              </Button>
              <Button
                variant="outlined"
                color={user.isActive ? 'error' : 'success'}
                startIcon={user.isActive ? <CancelIcon /> : <CheckCircleIcon />}
                onClick={handleStatusToggle}
                fullWidth
              >
                {user.isActive ? 'Deactivate' : 'Activate'}
              </Button>
            </Stack>
          </Box>

          {/* Content */}
          <Box sx={{ p: 3, flex: 1, overflow: 'auto', bgcolor: 'background.paper' }}>
            <Stack spacing={3}>
              {/* Contact Info */}
              <Card variant="outlined" sx={{ bgcolor: 'background.paper' }}>
                <CardContent>
                  <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                    Contact Information
                  </Typography>
                  <Stack spacing={2}>
                    <Stack direction="row" spacing={2} alignItems="center">
                      <EmailIcon color="action" fontSize="small" />
                      {editMode ? (
                        <TextField
                          size="small"
                          value={editedUser.email ?? user.email}
                          onChange={(e) => setEditedUser({ ...editedUser, email: e.target.value })}
                          fullWidth
                        />
                      ) : (
                        <Typography variant="body2" color="text.primary">{safeRender(user.email)}</Typography>
                      )}
                    </Stack>
                    <Stack direction="row" spacing={2} alignItems="center">
                      <PhoneIcon color="action" fontSize="small" />
                      {editMode ? (
                        <TextField
                          size="small"
                          value={editedUser.phone ?? user.phone ?? ''}
                          onChange={(e) => setEditedUser({ ...editedUser, phone: e.target.value })}
                          fullWidth
                          placeholder="Add phone number"
                        />
                      ) : (
                        <Typography variant="body2" color="text.primary">{safeRender(user.phone, 'No phone number')}</Typography>
                      )}
                    </Stack>
                    <Stack direction="row" spacing={2} alignItems="center">
                      <LocationIcon color="action" fontSize="small" />
                      {editMode ? (
                        <TextField
                          size="small"
                          value={editedUser.address ?? user.address ?? ''}
                          onChange={(e) => setEditedUser({ ...editedUser, address: e.target.value })}
                          fullWidth
                          placeholder="Add address"
                        />
                      ) : (
                        <Typography variant="body2" color="text.primary">{safeRender(user.address, 'No address')}</Typography>
                      )}
                    </Stack>
                  </Stack>
                </CardContent>
              </Card>

              {/* Stats */}
              <Stack direction="row" spacing={2}>
                <Card variant="outlined" sx={{ flex: 1, bgcolor: 'background.paper' }}>
                  <CardContent>
                    <Typography variant="caption" color="text.secondary">
                      Total Bookings
                    </Typography>
                    <Typography variant="h4" color="text.primary">{safeRender(user.totalBookings, '0')}</Typography>
                  </CardContent>
                </Card>
                <Card variant="outlined" sx={{ flex: 1, bgcolor: 'background.paper' }}>
                  <CardContent>
                    <Typography variant="caption" color="text.secondary">
                      Total Spent
                    </Typography>
                    <Typography variant="h4" color="text.primary">₹{user.totalSpent ? user.totalSpent.toLocaleString() : '0'}</Typography>
                  </CardContent>
                </Card>
              </Stack>
            </Stack>
          </Box>

          {/* Tabs */}
          <Box sx={{ borderBottom: 1, borderColor: 'divider', bgcolor: 'background.paper' }}>
            <Tabs value={tabValue} onChange={handleTabChange} textColor="primary" indicatorColor="primary">
              <Tab icon={<BookingIcon />} iconPosition="start" label="Bookings" />
              <Tab icon={<NoteIcon />} iconPosition="start" label="Notes" />
              <Tab icon={<PersonIcon />} iconPosition="start" label="Activity" />
            </Tabs>
          </Box>

          {/* Tab Content */}
          <Box sx={{ flex: 1, overflow: 'auto', p: 3, bgcolor: 'background.paper' }}>
            {/* Bookings Tab */}
            <TabPanel value={tabValue} index={0}>
              <Stack spacing={2}>
                {userBookings.map((booking) => (
                  <Card key={booking.id} variant="outlined" sx={{ bgcolor: 'background.paper' }}>
                    <CardContent>
                      <Stack direction="row" justifyContent="space-between" alignItems="start">
                        <Box>
                          <Typography variant="subtitle1" fontWeight={600} color="text.primary">
                            {booking.service}
                          </Typography>
                          <Typography variant="body2" color="text.secondary">
                            {format(booking.date, 'MMM dd, yyyy')}
                          </Typography>
                        </Box>
                        <Stack alignItems="flex-end" spacing={0.5}>
                          <Chip
                            label={booking.status}
                            color={getBookingStatusColor(booking.status) as any}
                            size="small"
                          />
                          <Typography variant="h6" color="primary">
                            ₹{booking.amount.toLocaleString()}
                          </Typography>
                        </Stack>
                      </Stack>
                    </CardContent>
                  </Card>
                ))}
              </Stack>
            </TabPanel>

            {/* Notes Tab */}
            <TabPanel value={tabValue} index={1}>
              <Button
                variant="contained"
                startIcon={<NoteIcon />}
                onClick={() => setNoteDialogOpen(true)}
                sx={{ mb: 2 }}
                fullWidth
              >
                Add Admin Note
              </Button>
              {loadingNotes ? (
                <Box sx={{ display: 'flex', justifyContent: 'center', p: 3 }}>
                  <CircularProgress />
                </Box>
              ) : (
                <Stack spacing={2}>
                  {notes.length > 0 ? (
                    notes.map((note) => (
                      <Card key={note.id} variant="outlined" sx={{ bgcolor: 'background.paper' }}>
                        <CardContent>
                          <Stack direction="row" justifyContent="space-between" sx={{ mb: 1 }}>
                            <Typography variant="subtitle2" fontWeight={600} color="text.primary">
                              {safeRender(note.adminName, 'Admin')}
                            </Typography>
                            <Typography variant="caption" color="text.secondary">
                              {format(note.timestamp, 'MMM dd, yyyy HH:mm')}
                            </Typography>
                          </Stack>
                          <Typography variant="body2" color="text.primary">{safeRender(note.note)}</Typography>
                        </CardContent>
                      </Card>
                    ))
                  ) : (
                    <Typography variant="body2" color="text.secondary" align="center">
                      No notes found.
                    </Typography>
                  )}
                </Stack>
              )}
            </TabPanel>

            {/* Activity Tab */}
            <TabPanel value={tabValue} index={2}>
              <Timeline position="right">
                {activityEvents.map((event, index) => (
                  <TimelineItem key={event.id}>
                    <TimelineOppositeContent sx={{ flex: 0.3 }}>
                      <Typography variant="caption" color="text.secondary">
                        {format(event.timestamp, 'MMM dd')}
                      </Typography>
                      <Typography variant="caption" color="text.secondary" display="block">
                        {format(event.timestamp, 'HH:mm')}
                      </Typography>
                    </TimelineOppositeContent>
                    <TimelineSeparator>
                      <TimelineDot color="primary" />
                      {index < activityEvents.length - 1 && <TimelineConnector />}
                    </TimelineSeparator>
                    <TimelineContent>
                      <Typography variant="body2" fontWeight={600} color="text.primary">
                        {safeRender(event.type.charAt(0).toUpperCase() + event.type.slice(1))}
                      </Typography>
                      <Typography variant="body2" color="text.secondary">
                        {safeRender(event.description)}
                      </Typography>
                    </TimelineContent>
                  </TimelineItem>
                ))}
              </Timeline>
            </TabPanel>
          </Box>
        </Box>
      </Drawer>

      {/* Add Note Dialog */}
      <Dialog
        open={noteDialogOpen}
        onClose={() => setNoteDialogOpen(false)}
        maxWidth="sm"
        fullWidth
        PaperProps={{ sx: { bgcolor: 'background.paper' } }}
      >
        <DialogTitle sx={{ color: 'text.primary' }}>Add Admin Note</DialogTitle>
        <DialogContent>
          <TextField
            autoFocus
            multiline
            rows={4}
            fullWidth
            placeholder="Enter your note here..."
            value={newNote}
            onChange={(e) => setNewNote(e.target.value)}
            sx={{ mt: 1 }}
          />
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setNoteDialogOpen(false)}>Cancel</Button>
          <Button onClick={handleAddNote} variant="contained" disabled={!newNote.trim()}>
            Add Note
          </Button>
        </DialogActions>
      </Dialog>
    </>
  );
}
