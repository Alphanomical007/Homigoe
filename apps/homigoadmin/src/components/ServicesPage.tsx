'use client';

import React, { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/contexts/AuthContext';
import {
  Box,
  Card,
  CardContent,
  Typography,
  Button,
  Paper,
  Chip,
  CircularProgress,
  Drawer,
  IconButton,
  Divider,
  Grid,
  Stack,
} from '@mui/material';
import { DataGrid, GridColDef, GridActionsCellItem, GridRowParams } from '@mui/x-data-grid';
import {
  Add as AddIcon,
  Close as CloseIcon,
  Block as BlockIcon,
  CheckCircle as CheckCircleIcon,
  Info as InfoIcon,
} from '@mui/icons-material';

// Service interface matching Firestore structure
interface Service {
  id: string;
  name: string;
  description: string;
  detailedDescription?: string;
  category: string;
  providerId?: string;
  providerName?: string;
  pricing?: {
    model?: string;
    basePrice: number;
    currency?: string;
    priceBreakdown?: Record<string, number>;
    addOns?: Array<{ name: string; price: number }>;
  };
  availability?: {
    daysOfWeek?: string[];
    timeSlots?: string[];
  };
  rating?: number;
  reviewCount?: number;
  bookingCount?: number;
  completedBookings?: number;
  pendingBookings?: number;
  isActive: boolean;
  tags?: string[];
  requirements?: string[];
  duration?: {
    min: number;
    max: number;
    unit: string;
  };
  images?: string[];
  cancellationPolicy?: string;
  createdAt: string;
  updatedAt?: string;
  basePrice?: number; // For backward compatibility
}

const ServicesPage: React.FC = () => {
  const router = useRouter();
  const { token, refreshToken } = useAuth();
  const [services, setServices] = useState<Service[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [selectedService, setSelectedService] = useState<Service | null>(null);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [updatingServiceId, setUpdatingServiceId] = useState<string | null>(null);

  const formatCurrency = (value?: number | string) => {
    const numericValue = typeof value === 'string' ? Number(value) : value ?? 0;
    const safeValue = Number.isFinite(numericValue) ? numericValue : 0;
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0,
    }).format(safeValue);
  };

  // Fetch services from API
  useEffect(() => {
    fetchServices();
  }, [token]);

  const fetchServices = async () => {
    try {
      setLoading(true);
      setError(null);

      // Get fresh token if needed
      const authToken = token || await refreshToken();
      
      if (!authToken) {
        throw new Error('Authentication required');
      }

      const response = await fetch('/api/services', {
        headers: {
          'Authorization': `Bearer ${authToken}`,
          'Content-Type': 'application/json',
        },
      });
      
      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        throw new Error(errorData.message || `Failed to fetch services: ${response.status}`);
      }

      const result = await response.json();
      
      // The API returns services with statistics calculated from bookings
      // Use the completedBookings and pendingBookings fields from Firestore
      const servicesData = result.data.map((service: any) => ({
        ...service,
        // Use actual booking counts from Firestore (calculated during import)
        completedBookings: service.completedBookings || 0,
        pendingBookings: service.pendingBookings || 0,
        // Ensure pricing object exists
        pricing: service.pricing || { basePrice: service.basePrice || 0 },
      }));
      
      setServices(servicesData);
      console.log('✅ Loaded services from Firestore:', servicesData.length);
    } catch (err) {
      console.error('Error fetching services:', err);
      setError(err instanceof Error ? err.message : 'Failed to load services');
    } finally {
      setLoading(false);
    }
  };

  const handleAddService = () => {
    router.push('/services/add');
  };

  const handleDeactivateService = async (serviceId: string) => {
    try {
      setUpdatingServiceId(serviceId);
      
      const service = services.find(s => s.id === serviceId);
      if (!service) return;

      const newStatus = !service.isActive;

      // Get fresh token if needed
      const authToken = token || await refreshToken();
      
      if (!authToken) {
        throw new Error('Authentication required');
      }

      const response = await fetch(`/api/services/${serviceId}`, {
        method: 'PATCH',
        headers: {
          'Authorization': `Bearer ${authToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          isActive: newStatus,
        }),
      });

      if (!response.ok) {
        throw new Error('Failed to update service status');
      }

      // Update local state
      setServices(prev => prev.map(s => 
        s.id === serviceId 
          ? { ...s, isActive: newStatus }
          : s
      ));

      // Update drawer if open
      if (selectedService?.id === serviceId) {
        setSelectedService({ ...selectedService, isActive: newStatus });
      }

      console.log(`✅ Service ${serviceId} ${newStatus ? 'activated' : 'deactivated'}`);
    } catch (err) {
      console.error('Error updating service:', err);
      alert('Failed to update service status. Please try again.');
    } finally {
      setUpdatingServiceId(null);
    }
  };

  const handleRowClick = (service: Service) => {
    setSelectedService(service);
    setDrawerOpen(true);
  };

  const handleCloseDrawer = () => {
    setDrawerOpen(false);
    setTimeout(() => setSelectedService(null), 300);
  };

  const columns: GridColDef[] = [
    {
      field: 'name',
      headerName: 'Service Name',
      width: 250,
      renderCell: (params) => (
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, cursor: 'pointer' }}>
          <Typography variant="body2" sx={{ fontWeight: 600 }}>
            {params.row.name}
          </Typography>
        </Box>
      ),
    },
    {
      field: 'category',
      headerName: 'Category',
      width: 150,
      renderCell: (params) => (
        <Chip
          label={params.row.category}
          size="small"
          sx={{
            bgcolor: 'primary.main',
            color: 'white',
            fontWeight: 500,
          }}
        />
      ),
    },
    {
      field: 'isActive',
      headerName: 'Status',
      width: 120,
      renderCell: (params) => (
        <Chip
          label={params.row.isActive ? 'Active' : 'Inactive'}
          color={params.row.isActive ? 'success' : 'default'}
          size="small"
          icon={params.row.isActive ? <CheckCircleIcon /> : <BlockIcon />}
        />
      ),
    },
    {
      field: 'completedBookings',
      headerName: 'Completed',
      width: 130,
      renderCell: (params) => (
        <Chip
          label={params.row.completedBookings || 0}
          size="small"
          variant="outlined"
          color="success"
        />
      ),
    },
    {
      field: 'pendingBookings',
      headerName: 'Pending',
      width: 120,
      renderCell: (params) => (
        <Chip
          label={params.row.pendingBookings || 0}
          size="small"
          variant="outlined"
          color="warning"
        />
      ),
    },
    {
      field: 'createdAt',
      headerName: 'Created Date',
      width: 150,
      renderCell: (params) => (
        <Typography variant="body2" color="text.secondary">
          {new Date(params.row.createdAt).toLocaleDateString('en-US', {
            year: 'numeric',
            month: 'short',
            day: 'numeric',
          })}
        </Typography>
      ),
    },
    {
      field: 'actions',
      type: 'actions',
      headerName: 'Actions',
      width: 100,
      getActions: (params: GridRowParams) => [
        <GridActionsCellItem
          key="view"
          icon={<InfoIcon />}
          label="View Details"
          onClick={() => handleRowClick(params.row as Service)}
          showInMenu={false}
        />,
        <GridActionsCellItem
          key="toggle"
          icon={params.row.isActive ? <BlockIcon /> : <CheckCircleIcon />}
          label={params.row.isActive ? 'Deactivate' : 'Activate'}
          onClick={() => handleDeactivateService(params.row.id)}
          disabled={updatingServiceId === params.row.id}
          showInMenu={false}
        />,
      ],
    },
  ];

  if (loading) {
    return (
      <Box sx={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: 400 }}>
        <CircularProgress size={60} />
      </Box>
    );
  }

  if (error) {
    return (
      <Box sx={{ p: 3 }}>
        <Paper sx={{ p: 4, bgcolor: 'error.light' }}>
          <Typography variant="h6" color="error">
            Error Loading Services
          </Typography>
          <Typography variant="body2" sx={{ mt: 1 }}>
            {error}
          </Typography>
          <Button variant="contained" onClick={fetchServices} sx={{ mt: 2 }}>
            Retry
          </Button>
        </Paper>
      </Box>
    );
  }

  return (
    <Box sx={{ 
      p: 3, 
      background: '#0f172a',
      minHeight: '100vh',
      position: 'relative'
    }}>
      {/* Modern Header */}
      <Paper 
        elevation={0} 
        sx={{ 
          p: 4, 
          mb: 4, 
          borderRadius: 4,
          background: 'rgba(30, 41, 59, 0.95)',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(71, 85, 105, 0.3)',
          boxShadow: '0 8px 24px rgba(0, 0, 0, 0.4)'
        }}
      >
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
          <Box>
            <Typography 
              variant="h3" 
              component="h1" 
              sx={{ 
                fontWeight: 800,
                color: '#ffffff',
                mb: 1
              }}
            >
              Service Management
            </Typography>
            <Typography 
              variant="h6" 
              sx={{ 
                fontWeight: 400,
                color: 'rgba(255, 255, 255, 0.7)'
              }}
            >
              Manage your platform&apos;s service offerings with ease
            </Typography>
          </Box>
          <Button
            variant="contained"
            startIcon={<AddIcon />}
            onClick={handleAddService}
            sx={{
              borderRadius: 3,
              px: 4,
              py: 1.5,
              background: 'linear-gradient(135deg, #3b82f6 0%, #2563eb 100%)',
              boxShadow: '0 8px 24px rgba(59, 130, 246, 0.35)',
              textTransform: 'none',
              fontSize: '1rem',
              fontWeight: 600,
              transition: 'all 0.3s ease',
              '&:hover': {
                transform: 'translateY(-2px)',
                boxShadow: '0 12px 32px rgba(59, 130, 246, 0.45)',
                background: 'linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%)',
              },
            }}
          >
            Add New Service
          </Button>
        </Box>
      </Paper>

      {/* Statistics Cards */}
      <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 3, mb: 4 }}>
        <Card sx={{ 
          flex: '1 1 200px',
          borderRadius: 3,
          background: 'linear-gradient(135deg, rgba(29,40,58, 0.9), rgba(29,40,58, 0.7))',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(29,40,58, 0.3)',
          boxShadow: '0 15px 35px rgba(0, 0, 0, 0.1)',
          transition: 'all 0.3s ease',
          '&:hover': {
            transform: 'translateY(-5px)',
            boxShadow: '0 25px 50px rgba(0, 0, 0, 0.15)',
          }
        }}>
          <CardContent sx={{ textAlign: 'center', py: 4 }}>
            <Typography 
              variant="h2" 
              sx={{ 
                fontWeight: 800,
                background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
                backgroundClip: 'text',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                mb: 1
              }}
            >
              {services.length}
            </Typography>
            <Typography variant="h6" color="text.secondary" sx={{ fontWeight: 500 }}>
              Total Services
            </Typography>
          </CardContent>
        </Card>
        
        <Card sx={{ 
          flex: '1 1 200px',
          borderRadius: 3,
          background: 'linear-gradient(135deg, rgba(29,40,58, 0.9), rgba(29,40,58, 0.7))',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(29,40,58, 0.3)',
          boxShadow: '0 15px 35px rgba(0, 0, 0, 0.1)',
          transition: 'all 0.3s ease',
          '&:hover': {
            transform: 'translateY(-5px)',
            boxShadow: '0 25px 50px rgba(0, 0, 0, 0.15)',
          }
        }}>
          <CardContent sx={{ textAlign: 'center', py: 4 }}>
            <Typography 
              variant="h2" 
              sx={{ 
                fontWeight: 800,
                background: 'linear-gradient(135deg, #4caf50 0%, #2e7d32 100%)',
                backgroundClip: 'text',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                mb: 1
              }}
            >
              {services.filter(s => s.isActive).length}
            </Typography>
            <Typography variant="h6" color="text.secondary" sx={{ fontWeight: 500 }}>
              Active Services
            </Typography>
          </CardContent>
        </Card>
        
        <Card sx={{ 
          flex: '1 1 200px',
          borderRadius: 3,
          background: 'linear-gradient(135deg, rgba(29,40,58, 0.9), rgba(29,40,58, 0.7))',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(29,40,58, 0.3)',
          boxShadow: '0 15px 35px rgba(0, 0, 0, 0.1)',
          transition: 'all 0.3s ease',
          '&:hover': {
            transform: 'translateY(-5px)',
            boxShadow: '0 25px 50px rgba(0, 0, 0, 0.15)',
          }
        }}>
          <CardContent sx={{ textAlign: 'center', py: 4 }}>
            <Typography 
              variant="h2" 
              sx={{ 
                fontWeight: 800,
                background: 'linear-gradient(135deg, #ff9800 0%, #f57c00 100%)',
                backgroundClip: 'text',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                mb: 1
              }}
            >
              {services.filter(s => !s.isActive).length}
            </Typography>
            <Typography variant="h6" color="text.secondary" sx={{ fontWeight: 500 }}>
              Inactive Services
            </Typography>
          </CardContent>
        </Card>
        
        <Card sx={{ 
          flex: '1 1 200px',
          borderRadius: 3,
          background: 'linear-gradient(135deg, rgba(29,40,58, 0.9), rgba(29,40,58, 0.7))',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(29,40,58, 0.3)',
          boxShadow: '0 15px 35px rgba(0, 0, 0, 0.1)',
          transition: 'all 0.3s ease',
          '&:hover': {
            transform: 'translateY(-5px)',
            boxShadow: '0 25px 50px rgba(0, 0, 0, 0.15)',
          }
        }}>
          <CardContent sx={{ textAlign: 'center', py: 4 }}>
            <Typography 
              variant="h2" 
              sx={{ 
                fontWeight: 800,
                background: 'linear-gradient(135deg, #2196f3 0%, #1976d2 100%)',
                backgroundClip: 'text',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                mb: 1
              }}
            >
              {new Set(services.map(s => s.category)).size}
            </Typography>
            <Typography variant="h6" color="text.secondary" sx={{ fontWeight: 500 }}>
              Categories
            </Typography>
          </CardContent>
        </Card>
      </Box>

      {/* Services DataGrid */}
      <Paper 
        elevation={0} 
        sx={{ 
          borderRadius: 4,
          background: 'rgba(255, 255, 255, 0.95)',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(255, 255, 255, 0.2)',
          boxShadow: '0 20px 40px rgba(0, 0, 0, 0.1)',
          overflow: 'hidden'
        }}
      >
        <DataGrid
          rows={services}
          columns={columns}
          initialState={{
            pagination: {
              paginationModel: { page: 0, pageSize: 10 },
            },
          }}
          pageSizeOptions={[5, 10, 25]}
          disableRowSelectionOnClick
          onRowClick={(params) => handleRowClick(params.row as Service)}
          sx={{
            border: 'none',
            '& .MuiDataGrid-cell:focus': {
              outline: 'none',
            },
            '& .MuiDataGrid-row': {
              cursor: 'pointer',
            },
            '& .MuiDataGrid-row:hover': {
              backgroundColor: 'rgba(102, 126, 234, 0.08)',
              transform: 'scale(1.001)',
              transition: 'all 0.2s ease',
            },
            '& .MuiDataGrid-columnHeaders': {
              backgroundColor: 'rgba(102, 126, 234, 0.1)',
              borderBottom: '2px solid rgba(102, 126, 234, 0.2)',
              '& .MuiDataGrid-columnHeader': {
                fontWeight: 700,
                fontSize: '0.95rem',
                color: '#667eea',
              },
            },
            '& .MuiDataGrid-root': {
              border: 'none',
            },
            '& .MuiDataGrid-cell': {
              borderBottom: '1px solid rgba(0, 0, 0, 0.05)',
            },
            '& .MuiDataGrid-footerContainer': {
              backgroundColor: 'rgba(102, 126, 234, 0.05)',
              borderTop: '1px solid rgba(102, 126, 234, 0.1)',
            },
          }}
        />
      </Paper>

      {/* Service Details Drawer */}
      <Drawer
        anchor="right"
        open={drawerOpen}
        onClose={handleCloseDrawer}
        PaperProps={{
          sx: {
            width: { xs: '100%', sm: '500px', md: '600px' },
            background: 'linear-gradient(135deg, #0f172a 0%, #1e293b 100%)',
            color: 'white',
          }
        }}
      >
        {selectedService && (
          <Box sx={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
            {/* Drawer Header */}
            <Box sx={{ 
              p: 3, 
              borderBottom: '1px solid rgba(255, 255, 255, 0.1)',
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              background: 'rgba(30, 41, 59, 0.5)',
            }}>
              <Typography variant="h5" sx={{ fontWeight: 700 }}>
                Service Details
              </Typography>
              <IconButton onClick={handleCloseDrawer} sx={{ color: 'white' }}>
                <CloseIcon />
              </IconButton>
            </Box>

            {/* Drawer Content */}
            <Box sx={{ flex: 1, overflowY: 'auto', p: 3 }}>
              <Stack spacing={3}>
                {/* Basic Info */}
                <Box>
                  <Typography variant="h4" sx={{ fontWeight: 700, mb: 1 }}>
                    {selectedService.name}
                  </Typography>
                  <Chip
                    label={selectedService.isActive ? 'Active' : 'Inactive'}
                    color={selectedService.isActive ? 'success' : 'default'}
                    size="small"
                    icon={selectedService.isActive ? <CheckCircleIcon /> : <BlockIcon />}
                  />
                </Box>

                <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />

                {/* Category & Provider */}
                <Grid container spacing={2}>
                  {/* @ts-expect-error - MUI Grid type issue */}
                  <Grid item xs={6}>
                    <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                      Category
                    </Typography>
                    <Typography variant="body1" sx={{ fontWeight: 600, mt: 0.5 }}>
                      {selectedService.category}
                    </Typography>
                  </Grid>
                  {selectedService.providerId ? (
                    // @ts-expect-error - MUI Grid type issue with conditional rendering
                    <Grid item xs={6}>
                      <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                        Provider ID
                      </Typography>
                      <Typography variant="body1" sx={{ fontWeight: 600, mt: 0.5 }}>
                        {selectedService.providerId}
                      </Typography>
                    </Grid>
                  ) : null}
                </Grid>

                {/* Description */}
                <Box>
                  <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                    Description
                  </Typography>
                  <Typography variant="body2" sx={{ mt: 0.5, lineHeight: 1.6 }}>
                    {selectedService.description}
                  </Typography>
                </Box>

                {selectedService.detailedDescription && (
                  <Box>
                    <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                      Detailed Description
                    </Typography>
                    <Typography variant="body2" sx={{ mt: 0.5, lineHeight: 1.6 }}>
                      {selectedService.detailedDescription}
                    </Typography>
                  </Box>
                )}

                <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />

                {/* Pricing */}
                {selectedService.pricing && (
                  <Box>
                    <Typography variant="h6" sx={{ fontWeight: 600, mb: 2 }}>
                      Pricing
                    </Typography>
                    <Grid container spacing={2}>
                      {/* @ts-expect-error - MUI Grid type issue */}
                      <Grid item xs={6}>
                        <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                          Base Price
                        </Typography>
                        <Typography variant="h5" sx={{ fontWeight: 700, mt: 0.5 }}>
                          {formatCurrency(
                            selectedService.pricing.basePrice ?? selectedService.basePrice ?? 0,
                          )}
                        </Typography>
                      </Grid>
                      {/* @ts-expect-error - MUI Grid type issue */}
                      <Grid item xs={6}>
                        <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                          Currency
                        </Typography>
                        <Typography variant="body1" sx={{ fontWeight: 600, mt: 0.5 }}>
                          {selectedService.pricing.currency || 'INR'}
                        </Typography>
                      </Grid>
                    </Grid>

                    {selectedService.pricing.priceBreakdown && (
                      <Box sx={{ mt: 2 }}>
                        <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                          Price Breakdown
                        </Typography>
                        {Object.entries(selectedService.pricing.priceBreakdown).map(([key, value]) => {
                          const amount = typeof value === 'string' ? Number(value) : value;
                          return (
                            <Box key={key} sx={{ display: 'flex', justifyContent: 'space-between', mt: 1 }}>
                              <Typography variant="body2">{key}</Typography>
                              <Typography variant="body2" sx={{ fontWeight: 600 }}>
                                {formatCurrency(amount ?? 0)}
                              </Typography>
                            </Box>
                          );
                        })}
                      </Box>
                    )}

                    {selectedService.pricing.addOns && selectedService.pricing.addOns.length > 0 && (
                      <Box sx={{ mt: 2 }}>
                        <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                          Add-ons
                        </Typography>
                        {selectedService.pricing.addOns.map((addon, index) => (
                          <Box key={index} sx={{ display: 'flex', justifyContent: 'space-between', mt: 1 }}>
                            <Typography variant="body2">{addon.name}</Typography>
                            <Typography variant="body2" sx={{ fontWeight: 600 }}>
                              {formatCurrency(addon.price)}
                            </Typography>
                          </Box>
                        ))}
                      </Box>
                    )}
                  </Box>
                )}

                <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />

                {/* Statistics */}
                <Box>
                  <Typography variant="h6" sx={{ fontWeight: 600, mb: 2 }}>
                    Statistics
                  </Typography>
                  <Grid container spacing={2}>
                    {selectedService.rating !== undefined && (
                      // @ts-expect-error - MUI Grid type issue with conditional rendering
                      <Grid item xs={4}>
                        <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                          Rating
                        </Typography>
                        <Typography variant="h6" sx={{ fontWeight: 700, mt: 0.5 }}>
                          ⭐ {selectedService.rating}
                        </Typography>
                      </Grid>
                    )}
                    {selectedService.reviewCount !== undefined && (
                      // @ts-expect-error - MUI Grid type issue with conditional rendering
                      <Grid item xs={4}>
                        <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                          Reviews
                        </Typography>
                        <Typography variant="h6" sx={{ fontWeight: 700, mt: 0.5 }}>
                          {selectedService.reviewCount}
                        </Typography>
                      </Grid>
                    )}
                    {selectedService.bookingCount !== undefined && (
                      // @ts-expect-error - MUI Grid type issue with conditional rendering
                      <Grid item xs={4}>
                        <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                          Total Bookings
                        </Typography>
                        <Typography variant="h6" sx={{ fontWeight: 700, mt: 0.5 }}>
                          {selectedService.bookingCount}
                        </Typography>
                      </Grid>
                    )}
                    {/* @ts-expect-error - MUI Grid type issue */}
                    <Grid item xs={6}>
                      <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                        Completed
                      </Typography>
                      <Typography variant="h6" sx={{ fontWeight: 700, mt: 0.5, color: '#4caf50' }}>
                        {selectedService.completedBookings || 0}
                      </Typography>
                    </Grid>
                    {/* @ts-expect-error - MUI Grid type issue */}
                    <Grid item xs={6}>
                      <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                        Pending
                      </Typography>
                      <Typography variant="h6" sx={{ fontWeight: 700, mt: 0.5, color: '#ff9800' }}>
                        {selectedService.pendingBookings || 0}
                      </Typography>
                    </Grid>
                  </Grid>
                </Box>

                {selectedService.duration && (
                  <>
                    <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />
                    <Box>
                      <Typography variant="h6" sx={{ fontWeight: 600, mb: 2 }}>
                        Duration
                      </Typography>
                      <Typography variant="body2">
                        {selectedService.duration.min} - {selectedService.duration.max} {selectedService.duration.unit}
                      </Typography>
                    </Box>
                  </>
                )}

                {selectedService.availability && (
                  <>
                    <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />
                    <Box>
                      <Typography variant="h6" sx={{ fontWeight: 600, mb: 2 }}>
                        Availability
                      </Typography>
                      {selectedService.availability.daysOfWeek && (
                        <Box sx={{ mb: 2 }}>
                          <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                            Days of Week
                          </Typography>
                          <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 1, mt: 1 }}>
                            {selectedService.availability.daysOfWeek.map(day => (
                              <Chip key={day} label={day} size="small" variant="outlined" sx={{ color: 'white', borderColor: 'rgba(255, 255, 255, 0.3)' }} />
                            ))}
                          </Box>
                        </Box>
                      )}
                      {selectedService.availability.timeSlots && (
                        <Box>
                          <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                            Time Slots
                          </Typography>
                          <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 1, mt: 1 }}>
                            {selectedService.availability.timeSlots.map(slot => (
                              <Chip key={slot} label={slot} size="small" variant="outlined" sx={{ color: 'white', borderColor: 'rgba(255, 255, 255, 0.3)' }} />
                            ))}
                          </Box>
                        </Box>
                      )}
                    </Box>
                  </>
                )}

                {selectedService.tags && selectedService.tags.length > 0 && (
                  <>
                    <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />
                    <Box>
                      <Typography variant="h6" sx={{ fontWeight: 600, mb: 2 }}>
                        Tags
                      </Typography>
                      <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 1 }}>
                        {selectedService.tags.map(tag => (
                          <Chip key={tag} label={tag} size="small" sx={{ bgcolor: 'primary.main', color: 'white' }} />
                        ))}
                      </Box>
                    </Box>
                  </>
                )}

                {selectedService.requirements && selectedService.requirements.length > 0 && (
                  <>
                    <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />
                    <Box>
                      <Typography variant="h6" sx={{ fontWeight: 600, mb: 2 }}>
                        Requirements
                      </Typography>
                      <ul style={{ margin: 0, paddingLeft: '20px' }}>
                        {selectedService.requirements.map((req, index) => (
                          <li key={index}>
                            <Typography variant="body2">{req}</Typography>
                          </li>
                        ))}
                      </ul>
                    </Box>
                  </>
                )}

                {selectedService.cancellationPolicy && (
                  <>
                    <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />
                    <Box>
                      <Typography variant="h6" sx={{ fontWeight: 600, mb: 2 }}>
                        Cancellation Policy
                      </Typography>
                      <Typography variant="body2">{selectedService.cancellationPolicy}</Typography>
                    </Box>
                  </>
                )}

                <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />

                {/* Dates */}
                <Grid container spacing={2}>
                  {/* @ts-expect-error - MUI Grid type issue */}
                  <Grid item xs={6}>
                    <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                      Created At
                    </Typography>
                    <Typography variant="body2" sx={{ mt: 0.5 }}>
                      {new Date(selectedService.createdAt).toLocaleDateString('en-US', {
                        year: 'numeric',
                        month: 'long',
                        day: 'numeric',
                      })}
                    </Typography>
                  </Grid>
                  {selectedService.updatedAt && (
                    // @ts-expect-error - MUI Grid type issue with conditional rendering
                    <Grid item xs={6}>
                      <Typography variant="caption" sx={{ color: 'rgba(255, 255, 255, 0.6)' }}>
                        Updated At
                      </Typography>
                      <Typography variant="body2" sx={{ mt: 0.5 }}>
                        {new Date(selectedService.updatedAt).toLocaleDateString('en-US', {
                          year: 'numeric',
                          month: 'long',
                          day: 'numeric',
                        })}
                      </Typography>
                    </Grid>
                  )}
                </Grid>
              </Stack>
            </Box>

            {/* Drawer Footer */}
            <Box sx={{ 
              p: 3, 
              borderTop: '1px solid rgba(255, 255, 255, 0.1)',
              background: 'rgba(30, 41, 59, 0.5)',
            }}>
              <Button
                fullWidth
                variant="contained"
                color={selectedService.isActive ? 'error' : 'success'}
                startIcon={selectedService.isActive ? <BlockIcon /> : <CheckCircleIcon />}
                onClick={() => {
                  handleDeactivateService(selectedService.id);
                }}
                disabled={updatingServiceId === selectedService.id}
                sx={{
                  py: 1.5,
                  fontSize: '1rem',
                  fontWeight: 600,
                  textTransform: 'none',
                }}
              >
                {updatingServiceId === selectedService.id 
                  ? 'Updating...' 
                  : selectedService.isActive ? 'Deactivate Service' : 'Activate Service'
                }
              </Button>
            </Box>
          </Box>
        )}
      </Drawer>
    </Box>
  );
};

export default ServicesPage;