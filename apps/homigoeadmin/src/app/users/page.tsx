'use client';

import React, { useCallback, useEffect, useState, useRef } from 'react';
import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import UserDetailDrawer from '@/components/users/UserDetailDrawer';
import { UserService, User } from '@/services/userService';
import { AuditLogService } from '@/services/db/auditLogService';
// import { ParticleCard, GlobalSpotlight } from '@/components/react-bits/MagicBento';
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
import { CustomNoRowsOverlay } from '@/components/ui/CustomNoRowsOverlay';
import { CustomLoadingOverlay } from '@/components/ui/CustomLoadingOverlay';

const UsersPage = () => {
  const theme = useTheme();
  const containerRef = useRef<HTMLDivElement>(null);
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const [paginationModel, setPaginationModel] = useState({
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



  const isMounted = useRef(true);

  useEffect(() => {
    isMounted.current = true;
    return () => { isMounted.current = false; };
  }, []);

  const fetchUsers = useCallback(async () => {
    try {
      setLoading(true);
      const result = await UserService.getUsers({
        page: paginationModel.page,
        pageSize: paginationModel.pageSize,
        search: searchQuery,
      });
      if (isMounted.current) {
        setUsers(result.data || []);
      }
    } catch (err) {
      console.error(err);
    } finally {
      if (isMounted.current) {
        setLoading(false);
      }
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
    // Refresh list in case drawer made changes
    // fetchUsers(); 
  };

  const handleCloseDrawer = () => {
    setDrawerOpen(false);
    setSelectedUser(null);
    fetchUsers(); // Refresh on close to capture updates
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
        try {
          // Handle both direct value (v6) and object (v5) cases if uncertain, sticking to simple value check primarily
          const dateVal = params;
          return new Date(dateVal).toLocaleDateString();
        } catch (e) {
          return '';
        }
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

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <div ref={containerRef} style={{ position: 'relative', minHeight: '100%' }} className="bento-section">
          <GlobalSpotlight gridRef={containerRef} />

          <Box sx={{ mb: 4, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <Box>
              <Typography variant="h4" sx={{ fontWeight: 800, mb: 1, background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
                User Management
              </Typography>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Typography variant="body1" color="text.secondary">
                  Manage customer accounts and permissions
                </Typography>
                <InfoTooltip label="List is live from API." />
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

          <Box sx={{ mb: 3 }}>
            <ShadcnCallout
              title="Live user telemetry"
              description="Live API-backed grid with inline actions; search and pagination hit the server."
              badge="API sync"
              tone="info"
            />
          </Box>

          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ borderRadius: 12, overflow: 'hidden' }}
          >
            <Box sx={{ height: 600, width: '100%', p: 0 }}>
              <DataGrid
                rows={users}
                columns={columns}
                getRowId={(row) => row.id}
                paginationModel={paginationModel}
                onPaginationModelChange={setPaginationModel}
                pageSizeOptions={[10, 25, 50]}
                loading={loading}
                slots={{
                  noRowsOverlay: CustomNoRowsOverlay,
                  loadingOverlay: CustomLoadingOverlay,
                }}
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
                  '& .MuiDataGrid-cell:focus': {
                    outline: 'none',
                  },
                  '& .MuiDataGrid-row.Mui-selected': {
                    backgroundColor: (t) => t.palette.action.selected,
                  },
                }}
              />
            </Box>
          </ParticleCard>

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
            transformOrigin={{ horizontal: 'right', vertical: 'top' }}
            anchorOrigin={{ horizontal: 'right', vertical: 'bottom' }}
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