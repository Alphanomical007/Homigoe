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
  MenuItem,
  Divider,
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
  AddCircleOutline as AddCircleOutlineIcon,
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

type PersistedService = Omit<Service, 'createdAt' | 'updatedAt'> & {
  createdAt: string;
  updatedAt?: string | null;
};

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
  const [categoryOptions, setCategoryOptions] = useState<string[]>(serviceCategories);
  const [customCategories, setCustomCategories] = useState<string[]>([]);
  const [newCategoryDialogOpen, setNewCategoryDialogOpen] = useState(false);
  const [newCategoryName, setNewCategoryName] = useState('');
  const [newCategoryError, setNewCategoryError] = useState('');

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
              const parsed = JSON.parse(storedServices) as PersistedService[];
              // Convert date strings back to Date objects
              const servicesWithDates: Service[] = parsed.map((service) => ({
                ...service,
                createdAt: new Date(service.createdAt),
                updatedAt: service.updatedAt ? new Date(service.updatedAt) : undefined,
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

  useEffect(() => {
    setCategoryOptions(prev => {
      const derived = Array.from(
        new Set([
          ...serviceCategories,
          ...services.map((service) => service.category),
          ...customCategories,
        ])
      ).sort((a, b) => a.localeCompare(b));

      if (
        prev.length === derived.length &&
        prev.every((value, index) => value === derived[index])
      ) {
        return prev;
      }

      return derived;
    });
  }, [services, customCategories]);

  useEffect(() => {
    if (!categoryOptions.length) {
      return;
    }

    setFormData(prev => {
      if (prev.category && categoryOptions.includes(prev.category)) {
        return prev;
      }

      const fallback = categoryOptions.includes('Other') ? 'Other' : categoryOptions[0];
      return { ...prev, category: fallback };
    });
  }, [categoryOptions]);

  const handleOpenDialog = (service?: Service) => {
    if (service) {
      setEditingService(service);
      setCategoryOptions(prev => {
        if (prev.includes(service.category)) {
          return prev;
        }
        const next = [...prev, service.category].sort((a, b) => a.localeCompare(b));
        return next;
      });
      setFormData({
        name: service.name,
        description: service.description,
        basePrice: service.basePrice,
        icon: service.icon || '',
        category: service.category,
        isActive: service.isActive,
      });
    } else {
      const fallbackCategory = categoryOptions.includes('Other')
        ? 'Other'
        : categoryOptions[0] ?? '';

      setEditingService(null);
      setFormData({
        name: '',
        description: '',
        basePrice: 0,
        icon: '',
        category: fallbackCategory,
        isActive: true,
      });
    }
    setDialogOpen(true);
  };

  const handleCloseDialog = () => {
    setDialogOpen(false);
    setEditingService(null);
  };

  const openNewCategoryDialog = () => {
    setNewCategoryName('');
    setNewCategoryError('');
    setNewCategoryDialogOpen(true);
  };

  const handleCloseNewCategoryDialog = () => {
    setNewCategoryDialogOpen(false);
    setNewCategoryName('');
    setNewCategoryError('');
  };

  const handleAddCategory = () => {
    const trimmed = newCategoryName.trim();
    if (!trimmed) {
      setNewCategoryError('Enter a category name');
      return;
    }

    const exists = categoryOptions.some(
      (category) => category.toLowerCase() === trimmed.toLowerCase()
    );

    if (exists) {
      setNewCategoryError('This category already exists');
      return;
    }

    setCategoryOptions(prev => {
      const next = [...prev, trimmed].sort((a, b) => a.localeCompare(b));
      return next;
    });
    setCustomCategories(prev => [...prev, trimmed]);
    setFormData(prev => ({ ...prev, category: trimmed }));
    setNewCategoryDialogOpen(false);
    setNewCategoryName('');
    setNewCategoryError('');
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
              Manage your platform&rsquo;s service offerings with ease
            </Typography>
          </Box>
          <Button
            variant="contained"
            startIcon={<AddIcon />}
            onClick={() => handleOpenDialog()}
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

      {/* Demo Mode Banner */}
      {isDemoMode && (
        <Alert 
          severity="success" 
          sx={{ 
            mb: 4,
            borderRadius: 3,
            background: 'linear-gradient(135deg, rgba(76, 175, 80, 0.1), rgba(102, 187, 106, 0.1))',
            border: '1px solid rgba(29,40,58, 0.3)',
            backdropFilter: 'blur(10px)',
            '& .MuiAlert-icon': {
              color: '#4caf50'
            }
          }}
        >
          <Typography variant="h6" gutterBottom sx={{ fontWeight: 600 }}>
            💾 Demo Mode with Local Storage
          </Typography>
          <Typography variant="body2" sx={{ opacity: 0.9 }}>
            Your services are saved locally in your browser and will persist across page reloads!
          </Typography>
        </Alert>
      )}

      {/* Modern Services Overview Cards */}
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
        scroll="paper"
        PaperProps={{
          sx: {
            borderRadius: 4,
            background: '#0f172a',
            backdropFilter: 'blur(20px)',
            border: '1px solid rgba(71, 85, 105, 0.3)',
            boxShadow: '0 30px 60px rgba(0, 0, 0, 0.5)',
            maxHeight: '90vh',
          }
        }}
      >
        <DialogTitle 
          sx={{ 
            background: 'linear-gradient(135deg, #1e293b 0%, #0f172a 100%)',
            color: 'white',
            textAlign: 'center',
            fontWeight: 700,
            fontSize: '1.75rem',
            letterSpacing: '0.5px',
            textShadow: '0 2px 4px rgba(0, 0, 0, 0.3)',
            py: 3.5,
            position: 'sticky',
            top: 0,
            zIndex: 1,
            borderBottom: '1px solid rgba(71, 85, 105, 0.3)',
          }}
        >
          {editingService ? 'Edit Service' : 'Add New Service'}
        </DialogTitle>
        <DialogContent 
          sx={{ 
            pt: 5, 
            pb: 3,
            px: 4,
            background: '#0f172a',
            overflowY: 'auto',
            '&::-webkit-scrollbar': {
              width: '8px',
            },
            '&::-webkit-scrollbar-track': {
              background: 'rgba(30, 41, 59, 0.5)',
              borderRadius: '4px',
            },
            '&::-webkit-scrollbar-thumb': {
              background: 'rgba(71, 85, 105, 0.6)',
              borderRadius: '4px',
              '&:hover': {
                background: 'rgba(71, 85, 105, 0.8)',
              },
            },
          }}
        >
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
            <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
              <Box sx={{ flex: '1 1 300px', display: 'flex', flexDirection: 'column', gap: 1.5, marginTop: 2 }}>
                <Typography 
                  sx={{ 
                    color: '#ffffff', 
                    fontSize: '1rem', 
                    fontWeight: 600,
                    letterSpacing: '0.3px',
                    mb: 0.5
                  }}
                >
                  Service Name
                </Typography>
                <TextField
                  placeholder="Enter service name"
                  sx={{ 
                    '& .MuiOutlinedInput-root': {
                      borderRadius: 2.5,
                      background: '#1e293b',
                      '& input': {
                        color: '#ffffff',
                        fontSize: '0.95rem',
                        fontWeight: 500,
                        padding: '14px 14px',
                      },
                      '&:hover': {
                        backgroundColor: '#1e293b',
                        '& fieldset': {
                          borderColor: '#3b82f6',
                        },
                      },
                      '&.Mui-focused': {
                        backgroundColor: '#1e293b',
                        '& fieldset': {
                          borderColor: '#3b82f6',
                          borderWidth: 2,
                        },
                      },
                      '& fieldset': {
                        borderColor: 'rgba(71, 85, 105, 0.5)',
                      },
                    },
                    '& .MuiInputBase-input::placeholder': {
                      color: 'rgba(255, 255, 255, 0.4)',
                      opacity: 1,
                    },
                  }}
                  variant="outlined"
                  value={formData.name}
                  onChange={(e) => setFormData(prev => ({ ...prev, name: e.target.value }))}
                  InputProps={{
                    startAdornment: (
                      <InputAdornment position="start">
                        <ServiceIcon sx={{ color: '#3b82f6', fontSize: '1.3rem' }} />
                      </InputAdornment>
                    ),
                  }}
                />
              </Box>
              
              <Box sx={{ flex: '1 1 300px', display: 'flex', flexDirection: 'column', gap: 1.5, marginTop: 2 }}>
                <Typography 
                  sx={{ 
                    color: '#ffffff', 
                    fontSize: '1rem', 
                    fontWeight: 600,
                    letterSpacing: '0.3px',
                    mb: 0.5
                  }}
                >
                  Category
                </Typography>
                <TextField
                  placeholder="Select category"
                  sx={{ 
                    '& .MuiOutlinedInput-root': {
                      borderRadius: 2.5,
                      background: '#1e293b',
                      '& input': {
                        color: '#ffffff',
                        fontSize: '0.95rem',
                        fontWeight: 500,
                      },
                      '&:hover': {
                        backgroundColor: '#1e293b',
                        '& fieldset': {
                          borderColor: '#3b82f6',
                        },
                      },
                      '&.Mui-focused': {
                        backgroundColor: '#1e293b',
                        '& fieldset': {
                          borderColor: '#3b82f6',
                          borderWidth: 2,
                        },
                      },
                      '& fieldset': {
                        borderColor: 'rgba(71, 85, 105, 0.5)',
                      },
                    },
                    '& .MuiSelect-select': {
                      color: '#ffffff',
                      fontSize: '0.95rem',
                      fontWeight: 500,
                      padding: '14px 14px',
                    },
                    '& .MuiSelect-icon': {
                      color: 'rgba(255, 255, 255, 0.7)',
                    },
                  }}
                  select
                  variant="outlined"
                  value={formData.category}
                  onChange={(e) => {
                    const value = e.target.value as string;
                    if (value === '__add_new__') {
                      openNewCategoryDialog();
                      return;
                    }
                    setFormData(prev => ({ ...prev, category: value }));
                  }}
                  SelectProps={{
                    displayEmpty: false,
                    MenuProps: {
                      PaperProps: {
                        sx: {
                          borderRadius: 2,
                          mt: 1,
                          background: '#1e293b',
                          border: '1px solid rgba(71, 85, 105, 0.5)',
                          boxShadow: '0 8px 32px rgba(0, 0, 0, 0.3)',
                        },
                      },
                    },
                    renderValue: (selected) => (selected as string) || 'Select category',
                  }}
                >
                {categoryOptions.filter(cat => cat !== 'Other').map((category) => (
                  <MenuItem
                    key={category}
                    value={category}
                    sx={{
                      py: 1.2,
                      px: 2.2,
                      fontWeight: 500,
                      color: '#ffffff',
                      '&.Mui-selected': {
                        backgroundColor: 'rgba(59, 130, 246, 0.2) !important',
                        color: '#60a5fa',
                      },
                      '&:hover': {
                        backgroundColor: 'rgba(59, 130, 246, 0.15)',
                      },
                    }}
                  >
                    {category}
                  </MenuItem>
                ))}
                <Divider sx={{ mx: 2, my: 1, borderColor: 'rgba(71, 85, 105, 0.5)' }} />
                <MenuItem
                  value="__add_new__"
                  sx={{
                    py: 1.2,
                    px: 2.2,
                    gap: 1,
                    fontWeight: 600,
                    color: '#3b82f6',
                    '&:hover': {
                      backgroundColor: 'rgba(59, 130, 246, 0.15)',
                    },
                  }}
                >
                  <AddCircleOutlineIcon fontSize="small" />
                  Add new category
                </MenuItem>
              </TextField>
              </Box>
            </Box>

            <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1.5 }}>
              <Typography 
                sx={{ 
                  color: '#ffffff', 
                  fontSize: '1rem', 
                  fontWeight: 600,
                  letterSpacing: '0.3px',
                  mb: 0.5
                }}
              >
                Description
              </Typography>
              <TextField
                placeholder="Enter service description"
                fullWidth
                multiline
                rows={3}
                variant="outlined"
                value={formData.description}
                onChange={(e) => setFormData(prev => ({ ...prev, description: e.target.value }))}
                sx={{
                  '& .MuiOutlinedInput-root': {
                    borderRadius: 2.5,
                    background: '#1e293b',
                    '& textarea': {
                      color: '#ffffff',
                      fontSize: '0.95rem',
                      fontWeight: 500,
                    },
                    '&:hover': {
                      backgroundColor: '#1e293b',
                      '& fieldset': {
                        borderColor: '#3b82f6',
                      },
                    },
                    '&.Mui-focused': {
                      backgroundColor: '#1e293b',
                      '& fieldset': {
                        borderColor: '#3b82f6',
                        borderWidth: 2,
                      },
                    },
                    '& fieldset': {
                      borderColor: 'rgba(71, 85, 105, 0.5)',
                    },
                  },
                  '& .MuiInputBase-input::placeholder': {
                    color: 'rgba(255, 255, 255, 0.4)',
                    opacity: 1,
                  },
                }}
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start" sx={{ alignSelf: 'flex-start', mt: 2 }}>
                  <DescriptionIcon sx={{ color: '#3b82f6', fontSize: '1.3rem' }} />
                </InputAdornment>
              ),
            }}
          />
        </Box>

        <Box sx={{ display: 'flex', gap: 3, flexWrap: 'wrap' }}>
          <Box sx={{ flex: '1 1 250px' }}>
            <Typography sx={{ color: '#fff', fontSize: '1rem', fontWeight: 600, mb: 1 }}>
              Base Price
            </Typography>
            <TextField
              fullWidth
              type="number"
              variant="outlined"
              value={formData.basePrice}
              onChange={(e) => setFormData(prev => ({ ...prev, basePrice: Number(e.target.value) }))}
              sx={{
                '& .MuiOutlinedInput-root': {
                  borderRadius: 2.5,
                  backgroundColor: '#1e293b',
                  '& input': {
                    color: '#fff',
                    fontSize: '0.95rem',
                    fontWeight: 500,
                  },
                  '&:hover': {
                    '& fieldset': {
                      borderColor: '#3b82f6',
                    },
                  },
                  '&.Mui-focused': {
                    '& fieldset': {
                      borderColor: '#3b82f6',
                      borderWidth: 2,
                    },
                  },
                  '& fieldset': {
                    borderColor: '#334155',
                  },
                },
              }}
              InputProps={{
                startAdornment: (
                  <InputAdornment position="start">
                    <PriceIcon sx={{ color: '#3b82f6', fontSize: '1.3rem' }} />
                  </InputAdornment>
                ),
              }}
            />
          </Box>

          <Box sx={{ flex: '1 1 250px' }}>
            <Typography sx={{ color: '#fff', fontSize: '1rem', fontWeight: 600, mb: 1 }}>
              Icon (Emoji)
            </Typography>
            <TextField
              fullWidth
              variant="outlined"
              value={formData.icon}
              onChange={(e) => setFormData(prev => ({ ...prev, icon: e.target.value }))}
              placeholder="🧹"
              sx={{
                '& .MuiOutlinedInput-root': {
                  borderRadius: 2.5,
                  backgroundColor: '#1e293b',
                  '& input': {
                    color: '#fff',
                    fontSize: '1.2rem',
                    fontWeight: 500,
                  },
                  '&:hover': {
                    '& fieldset': {
                      borderColor: '#3b82f6',
                    },
                  },
                  '&.Mui-focused': {
                    '& fieldset': {
                      borderColor: '#3b82f6',
                      borderWidth: 2,
                    },
                  },
                  '& fieldset': {
                    borderColor: '#334155',
                  },
                },
              }}
              InputProps={{
                startAdornment: (
                  <InputAdornment position="start">
                    <ImageIcon sx={{ color: '#3b82f6', fontSize: '1.3rem' }} />
                  </InputAdornment>
                ),
              }}
            />
          </Box>
        </Box>

        <Box 
          sx={{ 
            backgroundColor: '#1e293b',
            borderRadius: 2,
            p: 2,
            border: '1px solid #334155',
          }}
        >
          <FormControlLabel
            control={
              <Switch
                checked={formData.isActive}
                onChange={(e) => setFormData(prev => ({ ...prev, isActive: e.target.checked }))}
                sx={{
                  '& .MuiSwitch-switchBase.Mui-checked': {
                    color: '#3b82f6',
                  },
                  '& .MuiSwitch-switchBase.Mui-checked + .MuiSwitch-track': {
                    backgroundColor: '#3b82f6',
                  },
                }}
              />
            }
            label="Service is active and available to customers"
            sx={{
              margin: 0,
              '& .MuiFormControlLabel-label': {
                color: '#fff',
                fontSize: '1rem',
                fontWeight: 500,
              },
            }}
          />
        </Box>
      </Box>
    </DialogContent>
    <DialogActions 
      sx={{ 
        p: 3, 
        backgroundColor: '#0f172a',
        borderTop: '1px solid #334155',
        gap: 2,
        justifyContent: 'center',
        position: 'sticky',
        bottom: 0,
        zIndex: 1,
      }}
    >
      <Button
        onClick={handleCloseDialog}
        startIcon={<CancelIcon />}
        sx={{
          borderRadius: 3,
          px: 3,
          py: 1.5,
          color: '#fff',
          border: '2px solid #334155',
          '&:hover': {
            backgroundColor: '#1e293b',
            borderColor: '#3b82f6',
            transform: 'translateY(-2px)',
            boxShadow: '0 8px 20px rgba(0, 0, 0, 0.2)',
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
          background: 'linear-gradient(135deg, #3b82f6 0%, #2563eb 100%)',
          boxShadow: '0 8px 20px rgba(59, 130, 246, 0.3)',
          color: '#fff',
          '&:hover': {
            background: 'linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%)',
            transform: 'translateY(-3px)',
            boxShadow: '0 12px 30px rgba(59, 130, 246, 0.4)',
          },
          '&:disabled': {
            background: '#334155',
            color: '#64748b',
            boxShadow: 'none',
          },
          transition: 'all 0.3s ease',
        }}
          >
            {editingService ? 'Update Service' : 'Create Service'}
          </Button>
        </DialogActions>
      </Dialog>
      <Dialog
        open={newCategoryDialogOpen}
        onClose={handleCloseNewCategoryDialog}
        maxWidth="xs"
        fullWidth
        PaperProps={{
          sx: {
            borderRadius: 3,
            background: '#0f172a',
            backdropFilter: 'blur(18px)',
            border: '1px solid #334155',
            boxShadow: '0 24px 48px rgba(0, 0, 0, 0.5)',
          },
        }}
      >
        <DialogTitle
          sx={{
            background: 'linear-gradient(135deg, #1e293b 0%, #0f172a 100%)',
            color: '#fff',
            fontWeight: 700,
            textAlign: 'center',
            py: 2.5,
            fontSize: '1.25rem',
            letterSpacing: '0.4px',
            borderBottom: '1px solid #334155',
          }}
        >
          Add New Category
        </DialogTitle>
        <DialogContent
          sx={{
            px: 4,
            py: 4,
            display: 'flex',
            flexDirection: 'column',
            gap: 2.5,
          }}
        >
          <Typography variant="body2" sx={{ color: '#cbd5e1', fontSize: '0.92rem', lineHeight: 1.6 }}>
            Create a category to group similar services. Categories help your team stay organized and
            make it easier for customers to discover offerings.
          </Typography>
          <Box>
            <Typography sx={{ color: '#fff', fontSize: '1rem', fontWeight: 600, mb: 1 }}>
              Category Name
            </Typography>
            <TextField
              fullWidth
              value={newCategoryName}
              onChange={(event) => {
                setNewCategoryName(event.target.value);
                if (newCategoryError) {
                  setNewCategoryError('');
                }
              }}
              onKeyDown={(event) => {
                if (event.key === 'Enter') {
                  event.preventDefault();
                  handleAddCategory();
                }
              }}
              error={Boolean(newCategoryError)}
              helperText={newCategoryError}
              autoFocus
              sx={{
                '& .MuiOutlinedInput-root': {
                  borderRadius: 2.5,
                  backgroundColor: '#1e293b',
                  '& input': {
                    color: '#fff',
                    fontSize: '0.95rem',
                    fontWeight: 500,
                  },
                  '&:hover': {
                    '& fieldset': {
                      borderColor: '#3b82f6',
                    },
                  },
                  '&.Mui-focused fieldset': {
                    borderColor: '#3b82f6',
                    borderWidth: 2,
                  },
                  '& fieldset': {
                    borderColor: '#334155',
                  },
                },
                '& .MuiFormHelperText-root': {
                  color: '#ef4444',
                  fontWeight: 500,
                  fontSize: '0.85rem',
                  backgroundColor: '#1e293b',
                  padding: '4px 8px',
                  borderRadius: '4px',
                  marginTop: '6px',
                },
              }}
            />
          </Box>
        </DialogContent>
        <DialogActions
          sx={{
            px: 4,
            py: 3,
            backgroundColor: '#0f172a',
            borderTop: '1px solid #334155',
            gap: 1.5,
          }}
        >
          <Button
            onClick={handleCloseNewCategoryDialog}
            sx={{
              borderRadius: 3,
              px: 2.5,
              py: 1.25,
              color: '#fff',
              border: '2px solid #334155',
              '&:hover': {
                borderColor: '#3b82f6',
                backgroundColor: '#1e293b',
              },
            }}
          >
            Cancel
          </Button>
          <Button
            onClick={handleAddCategory}
            variant="contained"
            sx={{
              borderRadius: 3,
              px: 3,
              py: 1.25,
              background: 'linear-gradient(135deg, #3b82f6 0%, #2563eb 100%)',
              boxShadow: '0 10px 24px rgba(59, 130, 246, 0.35)',
              color: '#fff',
              '&:hover': {
                background: 'linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%)',
              },
            }}
          >
            Save Category
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
};

export default ServicesPage;