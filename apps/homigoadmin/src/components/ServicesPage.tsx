'use client';

import React, { useState, useEffect } from 'react';
import {
  Box,
  Card,
  CardContent,
  Typography,
  Button,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  TextField,
  Switch,
  FormControlLabel,
  Paper,
  Tooltip,
  Avatar,
  Chip,
  Alert,
  CircularProgress,
  InputAdornment,
} from '@mui/material';
import { DataGrid, GridColDef, GridActionsCellItem, GridRowParams } from '@mui/x-data-grid';
import {
  Add as AddIcon,
  Edit as EditIcon,
  Visibility as VisibilityIcon,
  VisibilityOff as VisibilityOffIcon,
  AttachMoney as PriceIcon,
  Build as ServiceIcon,
  Description as DescriptionIcon,
  Image as ImageIcon,
  Save as SaveIcon,
  Cancel as CancelIcon,
} from '@mui/icons-material';
import { checkDemoMode } from '@/lib/firebase';

// Service interface
interface Service {
  id: string;
  name: string;
  description: string;
  basePrice: number;
  icon?: string;
  isActive: boolean;
  category: string;
  createdAt: Date;
  updatedAt?: Date;
}

// Demo services data
const demoServices: Service[] = [
  {
    id: 'service-1',
    name: 'House Cleaning',
    description: 'Professional residential cleaning services',
    basePrice: 120,
    icon: '🧹',
    isActive: true,
    category: 'Cleaning',
    createdAt: new Date('2024-01-15'),
  },
  {
    id: 'service-2',
    name: 'Plumbing Repair',
    description: 'Expert plumbing repair and maintenance',
    basePrice: 85,
    icon: '🔧',
    isActive: true,
    category: 'Repair & Maintenance',
    createdAt: new Date('2024-01-20'),
  },
  {
    id: 'service-3',
    name: 'Garden Maintenance',
    description: 'Lawn mowing and garden care services',
    basePrice: 60,
    icon: '🌱',
    isActive: true,
    category: 'Gardening',
    createdAt: new Date('2024-02-01'),
  },
  {
    id: 'service-4',
    name: 'Moving Services',
    description: 'Professional home and office moving',
    basePrice: 250,
    icon: '📦',
    isActive: false,
    category: 'Moving',
    createdAt: new Date('2024-02-10'),
  },
  {
    id: 'service-5',
    name: 'AC Repair',
    description: 'Air conditioning repair and maintenance',
    basePrice: 150,
    icon: '❄️',
    isActive: true,
    category: 'Repair & Maintenance',
    createdAt: new Date('2024-02-15'),
  },
];

// Service categories
const serviceCategories = [
  'Cleaning',
  'Repair & Maintenance',
  'Gardening',
  'Moving',
  'Electrical',
  'Painting',
  'Carpentry',
  'Other',
];

const ServicesPage: React.FC = () => {
  const [services, setServices] = useState<Service[]>([]);
  const [loading, setLoading] = useState(true);
  const [isDemoMode, setIsDemoMode] = useState(false);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editingService, setEditingService] = useState<Service | null>(null);
  const [formData, setFormData] = useState({
    name: '',
    description: '',
    basePrice: 0,
    icon: '',
    category: 'Other',
    isActive: true,
  });

  // Load services from localStorage on mount
  useEffect(() => {
    const fetchServices = async () => {
      try {
        setLoading(true);
        
        // Check if we're in demo mode
        const demoCheck = checkDemoMode();
        setIsDemoMode(demoCheck);

        if (demoCheck) {
          // Try to load from localStorage first
          const storedServices = localStorage.getItem('homigo_services');
          if (storedServices) {
            const parsed = JSON.parse(storedServices);
            // Convert date strings back to Date objects
            const servicesWithDates = parsed.map((s: any) => ({
              ...s,
              createdAt: new Date(s.createdAt),
              updatedAt: s.updatedAt ? new Date(s.updatedAt) : undefined,
            }));
            setServices(servicesWithDates);
            console.log('✅ Loaded services from localStorage:', servicesWithDates.length, 'services');
          } else {
            // First time - use demo data and save to localStorage
            setServices(demoServices);
            localStorage.setItem('homigo_services', JSON.stringify(demoServices));
            console.log('✅ Initialized with demo services');
          }
        } else {
          // In production, this would fetch from Firestore
          // const servicesCollection = collection(db, 'services');
          // const querySnapshot = await getDocs(servicesCollection);
          // const fetchedServices = querySnapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
          // setServices(fetchedServices);
          
          // For now, fallback to demo data
          setServices(demoServices);
          setIsDemoMode(true);
        }
      } catch (error) {
        console.error('Error fetching services:', error);
        setServices(demoServices);
        setIsDemoMode(true);
      } finally {
        setLoading(false);
      }
    };

    fetchServices();
  }, []);

  // Save services to localStorage whenever they change
  useEffect(() => {
    if (isDemoMode && services.length > 0) {
      localStorage.setItem('homigo_services', JSON.stringify(services));
      console.log('💾 Saved services to localStorage');
    }
  }, [services, isDemoMode]);

  const handleOpenDialog = (service?: Service) => {
    if (service) {
      setEditingService(service);
      setFormData({
        name: service.name,
        description: service.description,
        basePrice: service.basePrice,
        icon: service.icon || '',
        category: service.category,
        isActive: service.isActive,
      });
    } else {
      setEditingService(null);
      setFormData({
        name: '',
        description: '',
        basePrice: 0,
        icon: '',
        category: 'Other',
        isActive: true,
      });
    }
    setDialogOpen(true);
  };

  const handleCloseDialog = () => {
    setDialogOpen(false);
    setEditingService(null);
  };

  const handleSaveService = async () => {
    try {
      const serviceData = {
        ...formData,
        updatedAt: new Date(),
      };

      if (editingService) {
        // Update existing service
        if (isDemoMode) {
          setServices(prev => prev.map(service => 
            service.id === editingService.id 
              ? { ...service, ...serviceData }
              : service
          ));
          console.log('🚀 Demo mode: Service updated', serviceData);
        } else {
          // In production, update in Firestore
          // await updateDoc(doc(db, 'services', editingService.id), serviceData);
        }
        
        alert('Service updated successfully!');
      } else {
        // Create new service
        const newService: Service = {
          id: `service-${Date.now()}`,
          ...serviceData,
          createdAt: new Date(),
        };

        if (isDemoMode) {
          setServices(prev => [newService, ...prev]);
          console.log('🚀 Demo mode: Service created', newService);
        } else {
          // In production, add to Firestore
          // await addDoc(collection(db, 'services'), serviceData);
        }
        
        alert('Service created successfully!');
      }

      handleCloseDialog();
    } catch (error) {
      console.error('Error saving service:', error);
      alert('Error saving service. Please try again.');
    }
  };

  const handleToggleActive = async (serviceId: string) => {
    try {
      if (isDemoMode) {
        setServices(prev => prev.map(service => 
          service.id === serviceId 
            ? { ...service, isActive: !service.isActive, updatedAt: new Date() }
            : service
        ));
        console.log('🚀 Demo mode: Service status toggled');
      } else {
        // In production, update in Firestore
        // const service = services.find(s => s.id === serviceId);
        // await updateDoc(doc(db, 'services', serviceId), { 
        //   isActive: !service?.isActive,
        //   updatedAt: serverTimestamp()
        // });
      }
    } catch (error) {
      console.error('Error toggling service status:', error);
      alert('Error updating service status. Please try again.');
    }
  };

  const handleResetToDemo = () => {
    if (confirm('Are you sure you want to reset all services to demo data? This will delete all custom services you\'ve added.')) {
      setServices(demoServices);
      localStorage.setItem('homigo_services', JSON.stringify(demoServices));
      alert('✅ Services reset to demo data successfully!');
      console.log('🔄 Reset to demo services');
    }
  };

  const columns: GridColDef[] = [
    {
      field: 'icon',
      headerName: '',
      width: 60,
      sortable: false,
      renderCell: (params) => (
        <Avatar
          sx={{
            width: 40,
            height: 40,
            bgcolor: params.row.isActive ? 'primary.main' : 'grey.400',
            fontSize: '1.2rem',
          }}
        >
          {params.row.icon || '⚙️'}
        </Avatar>
      ),
    },
    {
      field: 'name',
      headerName: 'Service Name',
      width: 200,
    },
    {
      field: 'category',
      headerName: 'Category',
      width: 150,
      renderCell: (params) => (
        <Chip
          label={params.row.category}
          variant="outlined"
          size="small"
        />
      ),
    },
    {
      field: 'description',
      headerName: 'Description',
      width: 300,
      renderCell: (params) => (
        <Tooltip title={params.row.description}>
          <Typography
            variant="body2"
            sx={{
              overflow: 'hidden',
              textOverflow: 'ellipsis',
              whiteSpace: 'nowrap',
            }}
          >
            {params.row.description}
          </Typography>
        </Tooltip>
      ),
    },
    {
      field: 'basePrice',
      headerName: 'Base Price',
      width: 120,
      renderCell: (params) => (
        <Typography variant="body2" sx={{ fontWeight: 'medium' }}>
          ${params.row.basePrice}
        </Typography>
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
        />
      ),
    },
    {
      field: 'createdAt',
      headerName: 'Created',
      width: 120,
      renderCell: (params) => (
        <Typography variant="body2" color="text.secondary">
          {params.row.createdAt.toLocaleDateString()}
        </Typography>
      ),
    },
    {
      field: 'actions',
      type: 'actions',
      headerName: 'Actions',
      width: 150,
      getActions: (params: GridRowParams) => [
        <GridActionsCellItem
          key="edit"
          icon={
            <Tooltip title="Edit Service">
              <EditIcon />
            </Tooltip>
          }
          label="Edit"
          onClick={() => handleOpenDialog(params.row)}
        />,
        <GridActionsCellItem
          key="toggle"
          icon={
            <Tooltip title={params.row.isActive ? 'Deactivate' : 'Activate'}>
              {params.row.isActive ? <VisibilityOffIcon /> : <VisibilityIcon />}
            </Tooltip>
          }
          label={params.row.isActive ? 'Deactivate' : 'Activate'}
          onClick={() => handleToggleActive(params.row.id)}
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

  return (
    <Box sx={{ 
      p: 3, 
      background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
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
          background: 'rgba(255, 255, 255, 0.95)',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(255, 255, 255, 0.2)',
          boxShadow: '0 20px 40px rgba(0, 0, 0, 0.1)'
        }}
      >
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
          <Box>
            <Typography 
              variant="h3" 
              component="h1" 
              sx={{ 
                fontWeight: 800,
                background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
                backgroundClip: 'text',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                mb: 1
              }}
            >
              Service Management
            </Typography>
            <Typography 
              variant="h6" 
              color="text.secondary" 
              sx={{ 
                fontWeight: 400,
                opacity: 0.8
              }}
            >
              Manage your platform&rsquo;s service offerings with ease
            </Typography>
          </Box>
          <Box sx={{ display: 'flex', gap: 2 }}>
            {isDemoMode && (
              <Button
                variant="outlined"
                onClick={handleResetToDemo}
                sx={{
                  borderRadius: 3,
                  px: 3,
                  py: 1.5,
                  borderColor: '#667eea',
                  color: '#667eea',
                  textTransform: 'none',
                  fontSize: '0.95rem',
                  fontWeight: 600,
                  '&:hover': {
                    borderColor: '#764ba2',
                    backgroundColor: 'rgba(102, 126, 234, 0.05)',
                  },
                }}
              >
                Reset to Demo
              </Button>
            )}
            <Button
              variant="contained"
              startIcon={<AddIcon />}
              onClick={() => handleOpenDialog()}
              sx={{
                borderRadius: 3,
                px: 4,
                py: 1.5,
                background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
                boxShadow: '0 8px 32px rgba(102, 126, 234, 0.4)',
                textTransform: 'none',
                fontSize: '1rem',
                fontWeight: 600,
                transition: 'all 0.3s ease',
                '&:hover': {
                  transform: 'translateY(-2px)',
                  boxShadow: '0 12px 40px rgba(102, 126, 234, 0.5)',
                },
              }}
            >
              Add New Service
            </Button>
          </Box>
        </Box>
      </Paper>

      {/* Demo Mode Banner */}
      {isDemoMode && (
        <Alert 
          severity="success" 
          sx={{ 
            mb: 4,
            borderRadius: 3,
            background: 'linear-gradient(135deg, rgba(76, 175, 80, 0.1), rgba(102, 187, 106, 0.1))',
            border: '1px solid rgba(76, 175, 80, 0.3)',
            backdropFilter: 'blur(10px)',
            '& .MuiAlert-icon': {
              color: '#4caf50'
            }
          }}
        >
          <Typography variant="h6" gutterBottom sx={{ fontWeight: 600 }}>
            � Demo Mode with Local Storage
          </Typography>
          <Typography variant="body2" sx={{ opacity: 0.9 }}>
            Your services are saved locally in your browser and will persist across page reloads! Click "Reset to Demo" to restore the original 5 services.
          </Typography>
        </Alert>
      )}

      {/* Modern Services Overview Cards */}
      <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 3, mb: 4 }}>
        <Card sx={{ 
          flex: '1 1 200px',
          borderRadius: 3,
          background: 'linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7))',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(255, 255, 255, 0.3)',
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
          background: 'linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7))',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(255, 255, 255, 0.3)',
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
          background: 'linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7))',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(255, 255, 255, 0.3)',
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
          background: 'linear-gradient(135deg, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.7))',
          backdropFilter: 'blur(20px)',
          border: '1px solid rgba(255, 255, 255, 0.3)',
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

      {/* Modern Services DataGrid */}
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
          sx={{
            border: 'none',
            '& .MuiDataGrid-cell:focus': {
              outline: 'none',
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

      {/* Modern Service Form Dialog */}
      <Dialog
        open={dialogOpen}
        onClose={handleCloseDialog}
        maxWidth="md"
        fullWidth
        PaperProps={{
          sx: {
            borderRadius: 4,
            background: 'linear-gradient(145deg, rgba(255, 255, 255, 0.95) 0%, rgba(248, 250, 252, 0.98) 100%)',
            backdropFilter: 'blur(20px)',
            border: '1px solid rgba(255, 255, 255, 0.2)',
            boxShadow: '0 30px 60px rgba(0, 0, 0, 0.15)',
          }
        }}
      >
        <DialogTitle 
          sx={{ 
            background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
            color: 'white',
            textAlign: 'center',
            fontWeight: 700,
            fontSize: '1.5rem',
            letterSpacing: '0.5px',
            textShadow: '0 2px 4px rgba(0, 0, 0, 0.3)',
            py: 3
          }}
        >
          {editingService ? 'Edit Service' : 'Add New Service'}
        </DialogTitle>
        <DialogContent 
          sx={{ 
            pt: 4, 
            pb: 2,
            background: 'rgba(255, 255, 255, 0.8)',
          }}
        >
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 3 }}>
            <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
              <TextField
                label="Service Name"
                sx={{ 
                  flex: '1 1 300px',
                  '& .MuiOutlinedInput-root': {
                    borderRadius: 3,
                    background: 'rgba(255, 255, 255, 0.9)',
                    '&:hover': {
                      backgroundColor: 'rgba(102, 126, 234, 0.05)',
                    },
                    '&.Mui-focused': {
                      backgroundColor: 'rgba(102, 126, 234, 0.08)',
                      '& fieldset': {
                        borderColor: '#667eea',
                        borderWidth: 2,
                      },
                    },
                  },
                  '& .MuiInputLabel-root.Mui-focused': {
                    color: '#667eea',
                  },
                }}
                variant="outlined"
                value={formData.name}
                onChange={(e) => setFormData(prev => ({ ...prev, name: e.target.value }))}
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start">
                      <ServiceIcon sx={{ color: '#667eea' }} />
                    </InputAdornment>
                  ),
                }}
              />
              
              <TextField
                label="Category"
                sx={{ 
                  flex: '1 1 300px',
                  '& .MuiOutlinedInput-root': {
                    borderRadius: 3,
                    background: 'rgba(255, 255, 255, 0.9)',
                    '&:hover': {
                      backgroundColor: 'rgba(102, 126, 234, 0.05)',
                    },
                    '&.Mui-focused': {
                      backgroundColor: 'rgba(102, 126, 234, 0.08)',
                      '& fieldset': {
                        borderColor: '#667eea',
                        borderWidth: 2,
                      },
                    },
                  },
                  '& .MuiInputLabel-root.Mui-focused': {
                    color: '#667eea',
                  },
                }}
                select
                variant="outlined"
                value={formData.category}
                onChange={(e) => setFormData(prev => ({ ...prev, category: e.target.value }))}
                SelectProps={{
                  native: true,
                }}
              >
                {serviceCategories.map((category) => (
                  <option key={category} value={category}>
                    {category}
                  </option>
                ))}
              </TextField>
            </Box>

            <TextField
              label="Description"
              fullWidth
              multiline
              rows={3}
              variant="outlined"
              value={formData.description}
              onChange={(e) => setFormData(prev => ({ ...prev, description: e.target.value }))}
              InputProps={{
                startAdornment: (
                  <InputAdornment position="start" sx={{ alignSelf: 'flex-start', mt: 2 }}>
                    <DescriptionIcon />
                  </InputAdornment>
                ),
              }}
            />

            <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
              <TextField
                label="Base Price"
                sx={{ flex: '1 1 250px' }}
                type="number"
                variant="outlined"
                value={formData.basePrice}
                onChange={(e) => setFormData(prev => ({ ...prev, basePrice: Number(e.target.value) }))}
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start">
                      <PriceIcon />
                    </InputAdornment>
                  ),
                }}
              />

              <TextField
                label="Icon (Emoji)"
                sx={{ flex: '1 1 250px' }}
                variant="outlined"
                value={formData.icon}
                onChange={(e) => setFormData(prev => ({ ...prev, icon: e.target.value }))}
                placeholder="🧹"
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start">
                      <ImageIcon />
                    </InputAdornment>
                  ),
                }}
              />
            </Box>

            <FormControlLabel
              control={
                <Switch
                  checked={formData.isActive}
                  onChange={(e) => setFormData(prev => ({ ...prev, isActive: e.target.checked }))}
                />
              }
              label="Service is active and available to customers"
            />
          </Box>
        </DialogContent>
        <DialogActions 
          sx={{ 
            p: 3, 
            backgroundColor: 'rgba(102, 126, 234, 0.05)',
            borderTop: '1px solid rgba(102, 126, 234, 0.1)',
            gap: 2,
            justifyContent: 'center'
          }}
        >
          <Button
            onClick={handleCloseDialog}
            startIcon={<CancelIcon />}
            sx={{
              borderRadius: 3,
              px: 3,
              py: 1.5,
              color: '#666',
              border: '2px solid rgba(102, 126, 234, 0.2)',
              '&:hover': {
                backgroundColor: 'rgba(102, 126, 234, 0.1)',
                borderColor: '#667eea',
                transform: 'translateY(-2px)',
                boxShadow: '0 8px 20px rgba(102, 126, 234, 0.2)',
              },
              transition: 'all 0.3s ease',
            }}
          >
            Cancel
          </Button>
          <Button
            onClick={handleSaveService}
            variant="contained"
            startIcon={<SaveIcon />}
            disabled={!formData.name.trim() || !formData.description.trim()}
            sx={{
              borderRadius: 3,
              px: 4,
              py: 1.5,
              background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
              boxShadow: '0 8px 20px rgba(102, 126, 234, 0.3)',
              '&:hover': {
                background: 'linear-gradient(135deg, #5a67d8 0%, #6b46c1 100%)',
                transform: 'translateY(-3px)',
                boxShadow: '0 12px 30px rgba(102, 126, 234, 0.4)',
              },
              '&:disabled': {
                background: 'linear-gradient(135deg, #cbd5e0 0%, #a0aec0 100%)',
                color: '#718096',
                boxShadow: 'none',
              },
              transition: 'all 0.3s ease',
            }}
          >
            {editingService ? 'Update Service' : 'Create Service'}
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
};

export default ServicesPage;