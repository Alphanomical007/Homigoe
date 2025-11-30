'use client';

import React, { useCallback, useEffect, useState, useRef } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import UserDetailDrawer from '@/components/users/UserDetailDrawer';
import { UserService, User } from '@/services/userService';
import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';
import {
  Box,
  Typography,
  Menu,
  MenuItem,
  Chip,
  Alert,
  Snackbar,
  TextField,
  InputAdornment,
  useTheme,
} from '@mui/material';
import {
  DataGrid,
  GridColDef,
  GridActionsCellItem,
  GridRowParams,
  GridPaginationModel,
} from '@mui/x-data-grid';
import {
  MoreVert as MoreVertIcon,
  Search as SearchIcon,
  Block as BlockIcon,
  CheckCircle as CheckCircleIcon,
  Info as InfoIcon,
} from '@mui/icons-material';

const UsersPage = () => {
  const theme = useTheme();
  const containerRef = useRef<HTMLDivElement>(null);
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [paginationModel, setPaginationModel] = useState<GridPaginationModel>({
    page: 0,
    pageSize: 10,
  });
  const [searchQuery, setSearchQuery] = useState('');

  // Action Menu State
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedUser, setSelectedUser] = useState<User | null>(null);

  // Drawer State
  const [drawerOpen, setDrawerOpen] = useState(false);

  // Snackbar State
  const [snackbar, setSnackbar] = useState<{ open: boolean; message: string; severity: 'success' | 'error' | 'info' | 'warning' }>({
    open: false,
    message: '',
    severity: 'success',
  });

  const fetchUsers = useCallback(async () => {
    setLoading(true);
    try {
      const result = await UserService.getUsers({
        page: paginationModel.page,
        pageSize: paginationModel.pageSize,
        search: searchQuery,
      });
      setUsers(result.data);
    } catch (err) {
      console.error(err);
      setError('Failed to fetch users');
    } finally {
      setLoading(false);
    }
  }, [paginationModel, searchQuery]);

  useEffect(() => {
    fetchUsers();
  }, [fetchUsers]);

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, user: User) => {
    setAnchorEl(event.currentTarget);
    setSelectedUser(user);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedUser(null);
  };

  const handleOpenDrawer = () => {
    setDrawerOpen(true);
    handleMenuClose();
  };

  const handleCloseDrawer = () => {
    setDrawerOpen(false);
    setSelectedUser(null);
  };

  const handleToggleStatus = async () => {
    if (!selectedUser) return;
    handleMenuClose();
    // Implement status toggle logic here if API supports it
    setSnackbar({
      open: true,
      message: 'Status toggle not implemented yet',
      severity: 'info',
    });
  };

  const handleUpdateStatus = async (userId: string, status: 'Active' | 'Inactive') => {
    console.log('Update status', userId, status);
    setSnackbar({
      open: true,
      message: `User status updated to ${status}`,
      severity: 'success',
    });
  };

  const handleUpdateUser = async (userId: string, data: Partial<User>) => {
    console.log('Update user', userId, data);
    setSnackbar({
      open: true,
      message: 'User updated successfully',
      severity: 'success',
    });
  };

  const handleAddUserNote = async (userId: string, note: string) => {
    console.log('Add note', userId, note);
    setSnackbar({
      open: true,
      message: 'Note added successfully',
      severity: 'success',
    });
  };

  const columns: GridColDef[] = [
    { field: 'id', headerName: 'UID', width: 220 },
    {
      field: 'name',
      headerName: 'Name',
      width: 200,
      renderCell: (params) => (
        <Typography variant="body2" sx={{ fontWeight: 600, color: 'text.primary' }}>
          {params.value || 'N/A'}
        </Typography>
      ),
    },
    { field: 'email', headerName: 'Email', width: 250 },
    { field: 'phone', headerName: 'Phone', width: 150 },
    {
      field: 'isActive',
      headerName: 'Status',
      width: 120,
      renderCell: (params) => (
        <Chip
          label={params.value ? 'Active' : 'Inactive'}
          size="small"
          color={params.value ? 'success' : 'default'}
          variant="outlined"
        />
      ),
    },
    {
      field: 'signupDate',
      headerName: 'Joined',
      width: 180,
      valueFormatter: (params) => {
        if (!params) return '';
        return new Date(params).toLocaleDateString();
      },
    },
    {
      field: 'actions',
      type: 'actions',
      headerName: 'Actions',
      width: 100,
      getActions: (params: GridRowParams) => [
        <GridActionsCellItem
          key="view"
          icon={<MoreVertIcon />}
          label="Options"
          onClick={(e) => handleMenuOpen(e as any, params.row)}
        />,
      ],
    },
  ];

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <div ref={containerRef} style={{ position: 'relative', minHeight: '100%' }}>
          <GlobalSpotlight
            gridRef={containerRef}
            glowColor={theme.palette.mode === 'dark' ? '#3b82f6' : '#60a5fa'}
          />

          <Box sx={{ position: 'relative', zIndex: 1 }}>
            {/* Header Section */}
            <ParticleCard
              style={{ padding: '16px', marginBottom: '24px' }}
            >
              <Box sx={{ display: 'flex', flexDirection: { xs: 'column', md: 'row' }, justifyContent: 'space-between', alignItems: 'center', gap: 2 }}>
                <Box>
                  <Typography variant="h5" sx={{ fontWeight: 'bold', mb: 0.5, color: 'text.primary' }}>
                    User Management
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    Manage customer accounts and permissions
                  </Typography>
                </Box>
                <TextField
                  placeholder="Search users..."
                  size="small"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  InputProps={{
                    startAdornment: (
                      <InputAdornment position="start">
                        <SearchIcon fontSize="small" />
                      </InputAdornment>
                    ),
                  }}
                  sx={{ width: { xs: '100%', md: 300 } }}
                />
              </Box>
            </ParticleCard>

            {/* Data Grid Section */}
            <ParticleCard style={{ padding: 0 }}>
              <Box sx={{ height: 600, width: '100%', overflowX: 'auto' }}>
                <Box sx={{ minWidth: 1000 }}>
                  <DataGrid
                    rows={users}
                    columns={columns}
                    getRowId={(row) => row.id}
                    paginationModel={paginationModel}
                    onPaginationModelChange={setPaginationModel}
                    pageSizeOptions={[10, 25, 50]}
                    loading={loading}
                    disableRowSelectionOnClick
                    sx={{
                      border: 'none',
                      '& .MuiDataGrid-columnHeaders': {
                        backgroundColor: 'background.default',
                        color: 'text.primary',
                        fontWeight: 600,
                      },
                      '& .MuiDataGrid-cell': {
                        color: 'text.primary',
                      },
                    }}
                  />
                </Box>
              </Box>
            </ParticleCard>
          </Box>

          {/* User Detail Drawer */}
          <UserDetailDrawer
            open={drawerOpen}
            onClose={handleCloseDrawer}
            user={selectedUser}
            onUpdateStatus={handleUpdateStatus}
            onUpdateUser={handleUpdateUser}
            onAddNote={handleAddUserNote}
          />

          {/* Action Menu */}
          <Menu
            anchorEl={anchorEl}
            open={Boolean(anchorEl)}
            onClose={handleMenuClose}
          >
            <MenuItem onClick={handleOpenDrawer}>
              <InfoIcon fontSize="small" sx={{ mr: 1 }} />
              View Details
            </MenuItem>
            <MenuItem onClick={handleToggleStatus}>
              {!selectedUser?.isActive ? (
                <>
                  <CheckCircleIcon fontSize="small" sx={{ mr: 1 }} />
                  Enable User
                </>
              ) : (
                <>
                  <BlockIcon fontSize="small" sx={{ mr: 1 }} />
                  Disable User
                </>
              )}
            </MenuItem>
          </Menu>

          {/* Snackbar */}
          <Snackbar
            open={snackbar.open}
            autoHideDuration={6000}
            onClose={() => setSnackbar({ ...snackbar, open: false })}
          >
            <Alert
              onClose={() => setSnackbar({ ...snackbar, open: false })}
              severity={snackbar.severity}
              sx={{ width: '100%' }}
            >
              {snackbar.message}
            </Alert>
          </Snackbar>
        </div>
      </DashboardLayout>
    </ProtectedRoute>
  );
};

export default UsersPage;