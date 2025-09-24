'use client';

import React, { useState, useEffect } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/DashboardLayout';
import {
  Box,
  Typography,
  Card,
  CardContent,
  Paper,
  IconButton,
  Menu,
  MenuItem,
  Chip,
  Alert,
  Snackbar,
  CircularProgress,
} from '@mui/material';
import {
  DataGrid,
  GridColDef,
  GridActionsCellItem,
  GridRowParams,
} from '@mui/x-data-grid';
import {
  MoreVert as MoreVertIcon,
  Block as BlockIcon,
  CheckCircle as CheckCircleIcon,
} from '@mui/icons-material';
import { UserService, User } from '@/services/userService';

const UsersPage: React.FC = () => {
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedUserId, setSelectedUserId] = useState<string | null>(null);
  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');

  // Fetch users on component mount
  useEffect(() => {
    loadUsers();
  }, []);

  const loadUsers = async () => {
    try {
      setLoading(true);
      setError(null);
      const fetchedUsers = await UserService.getAllUsers();
      setUsers(fetchedUsers);
    } catch (err) {
      console.error('Error loading users:', err);
      setError('Failed to load users. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, userId: string) => {
    setAnchorEl(event.currentTarget);
    setSelectedUserId(userId);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedUserId(null);
  };

  const handleDeactivateUser = async () => {
    if (!selectedUserId) return;

    try {
      await UserService.deactivateUser(selectedUserId);
      setUsers(prevUsers =>
        prevUsers.map(user =>
          user.id === selectedUserId ? { ...user, isActive: false } : user
        )
      );
      setSnackbarMessage('User deactivated successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error deactivating user:', err);
      setSnackbarMessage('Failed to deactivate user');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
    }
  };

  const handleActivateUser = async () => {
    if (!selectedUserId) return;

    try {
      await UserService.activateUser(selectedUserId);
      setUsers(prevUsers =>
        prevUsers.map(user =>
          user.id === selectedUserId ? { ...user, isActive: true } : user
        )
      );
      setSnackbarMessage('User activated successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error activating user:', err);
      setSnackbarMessage('Failed to activate user');
      setSnackbarOpen(true);
    } finally {
      handleMenuClose();
    }
  };

  const columns: GridColDef[] = [
    {
      field: 'id',
      headerName: 'User ID',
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
      field: 'email',
      headerName: 'Email',
      width: 250,
      headerAlign: 'left',
      align: 'left',
    },
    {
      field: 'signupDate',
      headerName: 'Signup Date',
      width: 150,
      headerAlign: 'left',
      align: 'left',
      valueFormatter: (params) => {
        return new Date(params).toLocaleDateString();
      },
    },
    {
      field: 'isActive',
      headerName: 'Status',
      width: 120,
      headerAlign: 'center',
      align: 'center',
      renderCell: (params) => (
        <Chip
          label={params.value ? 'Active' : 'Inactive'}
          color={params.value ? 'success' : 'error'}
          size="small"
          variant="filled"
        />
      ),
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

  if (loading) {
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
              background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
              color: 'white',
              borderRadius: 2,
            }}
          >
            <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold', mb: 1 }}>
              Users Management
            </Typography>
            <Typography variant="body1" sx={{ opacity: 0.9 }}>
              Manage customer accounts and user data.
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
              <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold', mb: 3 }}>
                Users Overview ({users.length} total)
              </Typography>
              
              <Box sx={{ height: 600, width: '100%' }}>
                <DataGrid
                  rows={users}
                  columns={columns}
                  pageSizeOptions={[10, 25, 50]}
                  initialState={{
                    pagination: {
                      paginationModel: { page: 0, pageSize: 10 },
                    },
                  }}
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
            {selectedUserId && users.find(u => u.id === selectedUserId)?.isActive ? (
              <MenuItem onClick={handleDeactivateUser}>
                <BlockIcon sx={{ mr: 1, color: 'error.main' }} />
                Deactivate User
              </MenuItem>
            ) : (
              <MenuItem onClick={handleActivateUser}>
                <CheckCircleIcon sx={{ mr: 1, color: 'success.main' }} />
                Activate User
              </MenuItem>
            )}
          </Menu>

          {/* Snackbar for notifications */}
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

export default UsersPage;