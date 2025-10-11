import React, { useState } from 'react';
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
  CalendarToday as CalendarIcon,
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  Edit as EditIcon,
  Save as SaveIcon,
  Person as PersonIcon,
  Assignment as BookingIcon,
  Description as NoteIcon,
} from '@mui/icons-material';
import { format } from 'date-fns';

interface User {
  id: string;
  name: string;
  email: string;
  phone: string;
  address?: string;
  photoURL?: string;
  status: 'Active' | 'Inactive';
  signupDate: Date;
  totalBookings?: number;
  totalSpent?: number;
  lastBooking?: Date;
}

interface Booking {
  id: string;
  service: string;
  date: Date;
  status: string;
  amount: number;
}

interface AdminNote {
  id: string;
  adminName: string;
  note: string;
  timestamp: Date;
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

export default function UserDetailDrawer({
  open,
  onClose,
  user,
  onUpdateStatus,
  onUpdateUser,
  onAddNote,
}: UserDetailDrawerProps) {
  const [tabValue, setTabValue] = useState(0);
  const [editMode, setEditMode] = useState(false);
  const [editedUser, setEditedUser] = useState<Partial<User>>({});
  const [noteDialogOpen, setNoteDialogOpen] = useState(false);
  const [newNote, setNewNote] = useState('');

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

  const adminNotes: AdminNote[] = [
    {
      id: '1',
      adminName: 'Admin User',
      note: 'Verified customer identity via phone call',
      timestamp: new Date('2024-10-01'),
    },
    {
      id: '2',
      adminName: 'Admin User',
      note: 'Customer reported excellent service quality',
      timestamp: new Date('2024-09-25'),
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

  if (!user) return null;

  const handleTabChange = (event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  const handleEditToggle = () => {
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
      const newStatus = user.status === 'Active' ? 'Inactive' : 'Active';
      await onUpdateStatus(user.id, newStatus);
    }
  };

  const handleAddNote = async () => {
    if (user && newNote.trim()) {
      await onAddNote(user.id, newNote);
      setNewNote('');
      setNoteDialogOpen(false);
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
          },
        }}
      >
        <Box sx={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
          {/* Header */}
          <Box
            sx={{
              p: 3,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              borderBottom: 1,
              borderColor: 'divider',
            }}
          >
            <Typography variant="h5" fontWeight={600}>
              User Details
            </Typography>
            <IconButton onClick={onClose} edge="end">
              <CloseIcon />
            </IconButton>
          </Box>

          {/* User Profile Section */}
          <Box sx={{ p: 3, borderBottom: 1, borderColor: 'divider' }}>
            <Stack direction="row" spacing={2} alignItems="center" sx={{ mb: 2 }}>
              <Avatar
                src={user.photoURL}
                sx={{ width: 80, height: 80, bgcolor: 'primary.main' }}
              >
                {user.name.charAt(0).toUpperCase()}
              </Avatar>
              <Box sx={{ flex: 1 }}>
                {editMode ? (
                  <TextField
                    fullWidth
                    size="small"
                    value={editedUser.name || user.name}
                    onChange={(e) => setEditedUser({ ...editedUser, name: e.target.value })}
                    sx={{ mb: 1 }}
                  />
                ) : (
                  <Typography variant="h6" fontWeight={600}>
                    {user.name}
                  </Typography>
                )}
                <Stack direction="row" spacing={1} alignItems="center">
                  <Chip
                    label={user.status}
                    color={getStatusColor(user.status)}
                    size="small"
                  />
                  <Typography variant="caption" color="text.secondary">
                    ID: {user.id}
                  </Typography>
                </Stack>
              </Box>
              <Stack spacing={1}>
                <Button
                  variant={editMode ? 'contained' : 'outlined'}
                  size="small"
                  startIcon={editMode ? <SaveIcon /> : <EditIcon />}
                  onClick={editMode ? handleSaveChanges : handleEditToggle}
                >
                  {editMode ? 'Save' : 'Edit'}
                </Button>
                <Button
                  variant="outlined"
                  size="small"
                  color={user.status === 'Active' ? 'error' : 'success'}
                  startIcon={user.status === 'Active' ? <CancelIcon /> : <CheckCircleIcon />}
                  onClick={handleStatusToggle}
                >
                  {user.status === 'Active' ? 'Deactivate' : 'Activate'}
                </Button>
              </Stack>
            </Stack>

            {/* Contact Information */}
            <Stack spacing={1.5}>
              <Stack direction="row" spacing={1} alignItems="center">
                <EmailIcon sx={{ color: 'text.secondary', fontSize: 20 }} />
                {editMode ? (
                  <TextField
                    fullWidth
                    size="small"
                    value={editedUser.email || user.email}
                    onChange={(e) => setEditedUser({ ...editedUser, email: e.target.value })}
                  />
                ) : (
                  <Typography variant="body2">{user.email}</Typography>
                )}
              </Stack>
              <Stack direction="row" spacing={1} alignItems="center">
                <PhoneIcon sx={{ color: 'text.secondary', fontSize: 20 }} />
                {editMode ? (
                  <TextField
                    fullWidth
                    size="small"
                    value={editedUser.phone || user.phone}
                    onChange={(e) => setEditedUser({ ...editedUser, phone: e.target.value })}
                  />
                ) : (
                  <Typography variant="body2">{user.phone}</Typography>
                )}
              </Stack>
              {(user.address || editMode) && (
                <Stack direction="row" spacing={1} alignItems="center">
                  <LocationIcon sx={{ color: 'text.secondary', fontSize: 20 }} />
                  {editMode ? (
                    <TextField
                      fullWidth
                      size="small"
                      value={editedUser.address || user.address || ''}
                      onChange={(e) => setEditedUser({ ...editedUser, address: e.target.value })}
                      placeholder="Enter address"
                    />
                  ) : (
                    <Typography variant="body2">{user.address}</Typography>
                  )}
                </Stack>
              )}
              <Stack direction="row" spacing={1} alignItems="center">
                <CalendarIcon sx={{ color: 'text.secondary', fontSize: 20 }} />
                <Typography variant="body2">
                  Joined {format(user.signupDate, 'MMM dd, yyyy')}
                </Typography>
              </Stack>
            </Stack>
          </Box>

          {/* Stats Cards */}
          <Box sx={{ p: 3, borderBottom: 1, borderColor: 'divider' }}>
            <Stack direction="row" spacing={2}>
              <Card sx={{ flex: 1 }}>
                <CardContent>
                  <Typography variant="h4" color="primary" fontWeight={700}>
                    {user.totalBookings || 0}
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    Total Bookings
                  </Typography>
                </CardContent>
              </Card>
              <Card sx={{ flex: 1 }}>
                <CardContent>
                  <Typography variant="h4" color="success.main" fontWeight={700}>
                    ₹{user.totalSpent?.toLocaleString() || 0}
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    Total Spent
                  </Typography>
                </CardContent>
              </Card>
            </Stack>
          </Box>

          {/* Tabs */}
          <Box sx={{ borderBottom: 1, borderColor: 'divider' }}>
            <Tabs value={tabValue} onChange={handleTabChange}>
              <Tab icon={<BookingIcon />} iconPosition="start" label="Bookings" />
              <Tab icon={<NoteIcon />} iconPosition="start" label="Notes" />
              <Tab icon={<PersonIcon />} iconPosition="start" label="Activity" />
            </Tabs>
          </Box>

          {/* Tab Content */}
          <Box sx={{ flex: 1, overflow: 'auto', p: 3 }}>
            {/* Bookings Tab */}
            <TabPanel value={tabValue} index={0}>
              <Stack spacing={2}>
                {userBookings.map((booking) => (
                  <Card key={booking.id} variant="outlined">
                    <CardContent>
                      <Stack direction="row" justifyContent="space-between" alignItems="start">
                        <Box>
                          <Typography variant="subtitle1" fontWeight={600}>
                            {booking.service}
                          </Typography>
                          <Typography variant="body2" color="text.secondary">
                            {format(booking.date, 'MMM dd, yyyy')}
                          </Typography>
                        </Box>
                        <Stack alignItems="flex-end" spacing={0.5}>
                          <Chip
                            label={booking.status}
                            color={getBookingStatusColor(booking.status)}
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
              <Stack spacing={2}>
                {adminNotes.map((note) => (
                  <Card key={note.id} variant="outlined">
                    <CardContent>
                      <Stack direction="row" justifyContent="space-between" sx={{ mb: 1 }}>
                        <Typography variant="subtitle2" fontWeight={600}>
                          {note.adminName}
                        </Typography>
                        <Typography variant="caption" color="text.secondary">
                          {format(note.timestamp, 'MMM dd, yyyy HH:mm')}
                        </Typography>
                      </Stack>
                      <Typography variant="body2">{note.note}</Typography>
                    </CardContent>
                  </Card>
                ))}
              </Stack>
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
                      <Typography variant="body2" fontWeight={600}>
                        {event.type.charAt(0).toUpperCase() + event.type.slice(1)}
                      </Typography>
                      <Typography variant="body2" color="text.secondary">
                        {event.description}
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
      >
        <DialogTitle>Add Admin Note</DialogTitle>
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
