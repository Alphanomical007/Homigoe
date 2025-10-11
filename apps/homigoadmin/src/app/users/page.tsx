'use client';

import React, { useCallback, useEffect, useMemo, useState } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import UserDetailDrawer from '@/components/users/UserDetailDrawer';
import {
  Box,
  Typography,
  Card,
  CardContent,
  Paper,
  Menu,
  MenuItem,
  Chip,
  Alert,
  Snackbar,
  CircularProgress,
  TextField,
  InputAdornment,
} from '@mui/material';
import {
  DataGrid,
  GridColDef,
  GridActionsCellItem,
  GridRowParams,
  GridPaginationModel,
  GridSortModel,
} from '@mui/x-data-grid';
import {
  MoreVert as MoreVertIcon,
  Block as BlockIcon,
  CheckCircle as CheckCircleIcon,
  Search as SearchIcon,
  Info as InfoIcon,
} from '@mui/icons-material';
import { UserService, User } from '@/services/userService';

const UsersPage: React.FC = () => {
  const [users, setUsers] = useState<User[]>([]);
  const [rowCount, setRowCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedUserId, setSelectedUserId] = useState<string | null>(null);
  const [selectedUser, setSelectedUser] = useState<User | null>(null);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [snackbarOpen, setSnackbarOpen] = useState(false);
  const [snackbarMessage, setSnackbarMessage] = useState('');
  const [paginationModel, setPaginationModel] = useState<GridPaginationModel>({ page: 0, pageSize: 10 });
  const [sortModel, setSortModel] = useState<GridSortModel>([
    { field: 'signupDate', sort: 'desc' },
  ]);
  const [search, setSearch] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');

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
      sortField: sort?.field ?? 'signupDate',
      sortOrder: (sort?.sort ?? 'desc') as 'asc' | 'desc',
    };
  }, [sortModel]);

  const loadUsers = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);

      const { data, total } = await UserService.getUsers({
        page,
        pageSize,
        search: debouncedSearch || undefined,
        sortField,
        sortOrder,
      });

      setUsers(data);
      setRowCount(total);
    } catch (err) {
      console.error('Error loading users:', err);
      setError('Failed to load users. Please try again.');
    } finally {
      setLoading(false);
    }
  }, [page, pageSize, debouncedSearch, sortField, sortOrder]);

  useEffect(() => {
    loadUsers();
  }, [loadUsers]);

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, userId: string) => {
    setAnchorEl(event.currentTarget);
    setSelectedUserId(userId);
    const user = users.find(u => u.id === userId);
    setSelectedUser(user || null);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedUserId(null);
  };

  const handleOpenDrawer = () => {
    setDrawerOpen(true);
    handleMenuClose();
  };

  const handleCloseDrawer = () => {
    setDrawerOpen(false);
    setSelectedUser(null);
  };

  const handleUpdateStatus = async (userId: string, status: 'Active' | 'Inactive') => {
    try {
      if (status === 'Active') {
        await UserService.activateUser(userId);
      } else {
        await UserService.deactivateUser(userId);
      }
      await loadUsers();
      setSnackbarMessage(`User ${status === 'Active' ? 'activated' : 'deactivated'} successfully`);
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error updating user status:', err);
      setSnackbarMessage('Failed to update user status');
      setSnackbarOpen(true);
    }
  };

  const handleUpdateUser = async (userId: string, data: Partial<User>) => {
    try {
      await UserService.updateUser(userId, data);
      await loadUsers();
      setSnackbarMessage('User updated successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error updating user:', err);
      setSnackbarMessage('Failed to update user');
      setSnackbarOpen(true);
    }
  };

  const handleAddUserNote = async (userId: string, note: string) => {
    try {
      await UserService.addUserNote(userId, note);
      setSnackbarMessage('Note added successfully');
      setSnackbarOpen(true);
    } catch (err) {
      console.error('Error adding note:', err);
      setSnackbarMessage('Failed to add note');
      setSnackbarOpen(true);
    }
  };

  const handleDeactivateUser = async () => {
    if (!selectedUserId) return;

    try {
      await UserService.deactivateUser(selectedUserId);
      await loadUsers();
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
      await loadUsers();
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

  if (loading && users.length === 0 && !error) {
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
              background: 'linear-gradient(135deg, #1e293b 0%, #0c1220ff 100%)',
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
              <Box
                sx={{
                  display: 'flex',
                  flexDirection: { xs: 'column', sm: 'row' },
                  alignItems: { xs: 'stretch', sm: 'center' },
                  justifyContent: 'space-between',
                  gap: 2,
                  mb: 3,
                }}
              >
                <Typography variant="h6" component="h2" sx={{ fontWeight: 'bold' }}>
                  Users Overview ({rowCount} total)
                </Typography>
                <TextField
                  value={search}
                  onChange={(event) => setSearch(event.target.value)}
                  placeholder="Search by name, email, phone or address"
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

              <Box sx={{ height: 600, width: '100%' }}>
                <DataGrid
                  rows={users}
                  columns={columns}
                  rowCount={rowCount}
                  paginationMode="server"
                  paginationModel={paginationModel}
                  onPaginationModelChange={setPaginationModel}
                  pageSizeOptions={[10, 25, 50]}
                  sortingMode="server"
                  sortModel={sortModel}
                  onSortModelChange={(model) =>
                    setSortModel(model.length ? model : [{ field: 'signupDate', sort: 'desc' }])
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
            <MenuItem onClick={handleOpenDrawer}>
              <InfoIcon sx={{ mr: 1, color: 'primary.main' }} />
              View Details
            </MenuItem>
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

          {/* User Detail Drawer */}
          {selectedUser && (
            <UserDetailDrawer
              open={drawerOpen}
              user={{
                ...selectedUser,
                status: selectedUser.isActive ? 'Active' : 'Inactive',
                phone: selectedUser.phone || '',
                address: selectedUser.address || '',
              }}
              onClose={handleCloseDrawer}
              onUpdateStatus={handleUpdateStatus}
              onUpdateUser={handleUpdateUser}
              onAddNote={handleAddUserNote}
            />
          )}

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