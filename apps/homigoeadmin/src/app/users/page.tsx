'use client';

import React, { useCallback, useEffect, useState, useRef } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import UserDetailDrawer from '@/components/users/UserDetailDrawer';
import { UserService, User } from '@/services/userService';
import { AuditLogService } from '@/services/db/auditLogService';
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
  Button,
} from '@mui/material';
import {
  DataGrid,
  GridColDef,
  GridActionsCellItem,
  GridRowParams,
  GridPaginationModel,
  GridRowSelectionModel,
  GridRowId,
} from '@mui/x-data-grid';
import {
  MoreVert as MoreVertIcon,
  Search as SearchIcon,
  Clear as ClearIcon,
  Block as BlockIcon,
  CheckCircle as CheckCircleIcon,
  Info as InfoIcon,
} from '@mui/icons-material';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

const UsersPage = () => {
  const theme = useTheme();
  const containerRef = useRef<HTMLDivElement>(null);
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const [paginationModel, setPaginationModel] = useState<GridPaginationModel>({
    page: 0,
    pageSize: 10,
  });
  const [searchQuery, setSearchQuery] = useState('');
  const [searchInput, setSearchInput] = useState('');

  // Action Menu State
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedUser, setSelectedUser] = useState<User | null>(null);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [snackbar, setSnackbar] = useState<{
    open: boolean;
    message: string;
    severity: 'success' | 'error';
  }>({
    open: false,
    message: '',
    severity: 'success',
  });

  const fetchUsers = useCallback(async () => {
    try {
      setLoading(true);
      const result = await UserService.getUsers({
        page: paginationModel.page,
        pageSize: paginationModel.pageSize,
        search: searchQuery,
      });
      setUsers(result.data);
    } catch (err) {
      console.error(err);
      // setError('Failed to fetch users');
    } finally {
      setLoading(false);
    }
  }, [paginationModel, searchQuery]);

  useEffect(() => {
    fetchUsers();
  }, [fetchUsers]);

  useEffect(() => {
    const handle = window.setTimeout(() => setSearchQuery(searchInput.trim()), 280);
    return () => window.clearTimeout(handle);
  }, [searchInput]);

  const clearSearch = useCallback(() => {
    setSearchInput('');
    setSearchQuery('');
  }, []);

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, user: User) => {
    setAnchorEl(event.currentTarget);
    setSelectedUser(user);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
  };

  const handleOpenDrawer = () => {
    setDrawerOpen(true);
    handleMenuClose();
  };

  const handleCloseDrawer = () => {
    setDrawerOpen(false);
    setSelectedUser(null);
  };

  const showSnackbar = (message: string, severity: 'success' | 'error') => {
    setSnackbar({ open: true, message, severity });
  };

  const handleUpdateStatus = async (userId: string, status: 'Active' | 'Inactive') => {
    try {
      if (status === 'Active') {
        await UserService.activateUser(userId);
      } else {
        await UserService.deactivateUser(userId);
      }
      await fetchUsers();
      showSnackbar(`User ${status === 'Active' ? 'activated' : 'deactivated'} successfully`, 'success');
    } catch (error) {
      console.error('Failed to update status:', error);
      showSnackbar('Failed to update user status', 'error');
    }
  };

  const handleUpdateUser = async (userId: string, data: Partial<User>) => {
    try {
      await UserService.updateUser(userId, data);
      await fetchUsers();
      showSnackbar('User updated successfully', 'success');
    } catch (error) {
      console.error('Failed to update user:', error);
      showSnackbar('Failed to update user', 'error');
    }
  };

  const handleAddUserNote = async (userId: string, note: string) => {
    try {
      await UserService.addUserNote(userId, note);
      showSnackbar('Note added successfully', 'success');
    } catch (error) {
      console.error('Failed to add note:', error);
      showSnackbar('Failed to add note', 'error');
    }
  };

  const syncDescription = 'Live API-backed grid with inline actions; search and pagination hit the server.';

  const handleToggleStatus = async () => {
    if (selectedUser) {
      const newStatus = selectedUser.isActive ? 'Inactive' : 'Active';
      await handleUpdateStatus(selectedUser.id, newStatus);
      handleMenuClose();
    }
  };

  const columns: GridColDef[] = [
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
          onClick={(e) => handleMenuOpen(e, params.row)}
        />,
      ],
    },
  ];

  /* eslint-disable-next-line @typescript-eslint/no-explicit-any */
  const [rowSelectionModel, setRowSelectionModel] = useState<any>([]);

  const handleBulkAction = async (action: 'activate' | 'deactivate') => {
    if (!rowSelectionModel.length) return;
    try {
      if (action === 'activate') {
        await UserService.bulkActivateUsers(rowSelectionModel as string[]);
        await AuditLogService.logAction('Bulk Activate Users', undefined, { count: rowSelectionModel.length, ids: rowSelectionModel });
      } else {
        await UserService.bulkDeactivateUsers(rowSelectionModel as string[]);
        await AuditLogService.logAction('Bulk Deactivate Users', undefined, { count: rowSelectionModel.length, ids: rowSelectionModel });
      }
      await fetchUsers();
      setRowSelectionModel([]);
      showSnackbar(`Bulk ${action} successful`, 'success');
    } catch (e) {
      showSnackbar(`Failed to ${action} users`, 'error');
    }
  };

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
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <Typography variant="body2" color="text.secondary">
                      Manage customer accounts and permissions
                    </Typography>
                    <InfoTooltip label="DataGrid reads from API; actions update and refetch rows." />
                  </Box>
                </Box>
                <TextField
                  placeholder="Search users..."
                  size="small"
                  value={searchInput}
                  onChange={(e) => setSearchInput(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === 'Escape') {
                      e.preventDefault();
                      clearSearch();
                    }
                  }}
                  InputProps={{
                    startAdornment: (
                      <InputAdornment position="start">
                        <SearchIcon fontSize="small" />
                      </InputAdornment>
                    ),
                    endAdornment: searchInput ? (
                      <InputAdornment position="end">
                        <Button
                          onClick={clearSearch}
                          size="small"
                          color="inherit"
                          sx={{ minWidth: 0, p: 0.5, color: 'text.secondary' }}
                          aria-label="Clear search"
                        >
                          <ClearIcon fontSize="small" />
                        </Button>
                      </InputAdornment>
                    ) : undefined,
                  }}
                  sx={{ width: { xs: '100%', md: 300 } }}
                />
              </Box>
            </ParticleCard>

            <Box sx={{ mb: 2 }}>
              {rowSelectionModel.length > 0 ? (
                <ShadcnCallout
                  title={`${rowSelectionModel.length} users selected`}
                  description="Choose an action to apply to all selected users."
                  badge="Bulk Mode"
                  tone="info"
                  icon={<CheckCircleIcon fontSize="small" />}
                >
                  <Box sx={{ display: 'flex', gap: 1, mt: 1 }}>
                    <Button variant="contained" color="success" size="small" onClick={() => handleBulkAction('activate')}>
                      Activate Selected
                    </Button>
                    <Button variant="contained" color="error" size="small" onClick={() => handleBulkAction('deactivate')}>
                      Deactivate Selected
                    </Button>
                  </Box>
                </ShadcnCallout>
              ) : (
                <ShadcnCallout
                  title="Live user telemetry"
                  description={syncDescription}
                  badge="API sync"
                  tone="info"
                />
              )}
            </Box>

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
                    checkboxSelection
                    rowSelectionModel={rowSelectionModel}
                    onRowSelectionModelChange={(newSelection) => setRowSelectionModel(newSelection)}
                    disableRowSelectionOnClick
                    slots={{ noRowsOverlay: NoRowsOverlay }}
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
                      '& .MuiDataGrid-row.Mui-selected': {
                        backgroundColor: (t) => t.palette.action.selected,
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

const NoRowsOverlay = () => (
  <Box
    sx={{
      height: '100%',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      flexDirection: 'column',
      color: 'text.secondary',
      gap: 1,
      p: 2,
    }}
  >
    <Typography variant="body2" sx={{ fontWeight: 600 }}>No users found</Typography>
    <Typography variant="caption" color="text.secondary">Adjust search or try a different filter.</Typography>
  </Box>
);