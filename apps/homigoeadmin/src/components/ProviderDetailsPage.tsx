'use client';

import React, { useState, useEffect } from 'react';
import {
  Box,
  Card,
  CardContent,
  Typography,
  Paper,
  Avatar,
  Chip,
  Button,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogContentText,
  DialogActions,
  TextField,
  Rating,
  Divider,
  IconButton,
  Tooltip,
  Alert,
  CircularProgress,
  List,
  ListItem,
  ListItemText,
  ListItemIcon,
  Snackbar,
} from '@mui/material';
import {
  Person as PersonIcon,
  Email as EmailIcon,
  Phone as PhoneIcon,
  Business as BusinessIcon,
  Star as StarIcon,
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  ArrowBack as ArrowBackIcon,
  Download as DownloadIcon,
  Verified as VerifiedIcon,
  Schedule as ScheduleIcon,
  Block as BlockIcon,
  Description as DescriptionIcon,
  CalendarToday as CalendarTodayIcon,
  ContentCopy as ContentCopyIcon,
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';
import { ProviderService, type Provider } from '@/services/userService';

interface ProviderDetailsPageProps {
  providerId: string;
}

// Extended Provider interface with documents
interface DetailedProvider extends Provider {
  documents?: {
    idProof?: string;
    businessLicense?: string;
    insurance?: string;
  };
  rejectionReason?: string;
  verificationNotes?: string;
  lastActivity?: Date;
}

const ProviderDetailsPage: React.FC<ProviderDetailsPageProps> = ({ providerId }) => {
  const router = useRouter();
  const [provider, setProvider] = useState<DetailedProvider | null>(null);
  const [loading, setLoading] = useState(true);
  const [actionLoading, setActionLoading] = useState(false);
  const [rejectDialogOpen, setRejectDialogOpen] = useState(false);
  const [rejectionReason, setRejectionReason] = useState('');
  const [isDemoMode, setIsDemoMode] = useState(false);
  const [feedback, setFeedback] = useState<{
    open: boolean;
    severity: 'success' | 'error' | 'info';
    message: string;
  }>({
    open: false,
    severity: 'info',
    message: '',
  });

  const showFeedback = (severity: 'success' | 'error' | 'info', message: string) => {
    setFeedback({ open: true, severity, message });
  };

  useEffect(() => {
    const fetchProvider = async () => {
      try {
        setLoading(true);
        const foundProvider = await ProviderService.getProvider(providerId);
        
        if (!foundProvider) {
          throw new Error('Provider not found');
        }

        // Check if demo mode
        const demoCheck = foundProvider.id.startsWith('provider-');
        setIsDemoMode(demoCheck);

        // In demo mode, add mock document URLs
        const detailedProvider: DetailedProvider = {
          ...foundProvider,
          documents: demoCheck ? {
            idProof: `/demo/documents/${foundProvider.id}-id-proof.pdf`,
            businessLicense: `/demo/documents/${foundProvider.id}-business-license.pdf`,
            insurance: `/demo/documents/${foundProvider.id}-insurance.pdf`,
          } : undefined,
          rejectionReason: foundProvider.status === 'Rejected' ? 'Incomplete documentation provided' : undefined,
          verificationNotes: demoCheck ? 'Provider submitted all required documents. Pending manual verification.' : undefined,
          lastActivity: new Date(Date.now() - Math.floor(Math.random() * 7 * 24 * 60 * 60 * 1000)), // Random activity within last week
        };

        setProvider(detailedProvider);
      } catch (error) {
        console.error('Error fetching provider:', error);
      } finally {
        setLoading(false);
      }
    };

    fetchProvider();
  }, [providerId]);

  const handleApprove = async () => {
    if (!provider) return;
    
    try {
      setActionLoading(true);
      await ProviderService.approveProvider(provider.id);
      
      // Update local state
      setProvider(prev => prev ? { ...prev, status: 'Active' } : null);

      showFeedback('success', 'Provider approved successfully.');
    } catch (error) {
      console.error('Error approving provider:', error);
      showFeedback('error', 'Error approving provider. Please try again.');
    } finally {
      setActionLoading(false);
    }
  };

  const handleReject = async () => {
    if (!provider || !rejectionReason.trim()) return;
    
    try {
      setActionLoading(true);
      await ProviderService.rejectProvider(provider.id, rejectionReason.trim());
      
      // Update local state
      setProvider(prev => prev ? { 
        ...prev, 
        status: 'Rejected',
        rejectionReason: rejectionReason.trim(),
      } : null);
      
      setRejectDialogOpen(false);
      setRejectionReason('');

      showFeedback('success', 'Provider rejected successfully.');
    } catch (error) {
      console.error('Error rejecting provider:', error);
      showFeedback('error', 'Error rejecting provider. Please try again.');
    } finally {
      setActionLoading(false);
    }
  };

  const handleSuspend = async () => {
    if (!provider) return;
    
    try {
      setActionLoading(true);
      await ProviderService.suspendProvider(provider.id);
      
      // Update local state
      setProvider(prev => prev ? { ...prev, status: 'Suspended' } : null);

      showFeedback('success', 'Provider suspended successfully.');
    } catch (error) {
      console.error('Error suspending provider:', error);
      showFeedback('error', 'Error suspending provider. Please try again.');
    } finally {
      setActionLoading(false);
    }
  };

  const getStatusColor = (status: Provider['status']) => {
    switch (status) {
      case 'Active': return 'success';
      case 'Pending Approval': return 'warning';
      case 'Rejected': return 'error';
      case 'Suspended': return 'error';
      default: return 'default';
    }
  };

  const getStatusIcon = (status: Provider['status']) => {
    switch (status) {
      case 'Active': return <CheckCircleIcon />;
      case 'Pending Approval': return <ScheduleIcon />;
      case 'Rejected': return <CancelIcon />;
      case 'Suspended': return <BlockIcon />;
      default: return <PersonIcon />;
    }
  };

  const handleCopyValue = async (label: string, value: string) => {
    try {
      if (typeof navigator !== 'undefined' && navigator.clipboard?.writeText) {
        await navigator.clipboard.writeText(value);
      } else {
        const input = document.createElement('textarea');
        input.value = value;
        document.body.appendChild(input);
        input.select();
        document.execCommand('copy');
        document.body.removeChild(input);
      }
      showFeedback('success', `${label} copied to clipboard.`);
    } catch (error) {
      console.error(`Failed to copy ${label}:`, error);
      showFeedback('error', `Could not copy ${label}.`);
    }
  };

  if (loading) {
    return (
      <Box sx={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: 400 }}>
        <CircularProgress size={60} />
      </Box>
    );
  }

  if (!provider) {
    return (
      <Box sx={{ textAlign: 'center', py: 4 }}>
        <Alert severity="error">
          <Typography variant="h6">Provider Not Found</Typography>
          <Typography>The requested provider could not be found.</Typography>
        </Alert>
        <Button 
          variant="contained" 
          onClick={() => router.back()} 
          sx={{ mt: 2 }}
          startIcon={<ArrowBackIcon />}
        >
          Go Back
        </Button>
      </Box>
    );
  }

  return (
    <Box sx={{ maxWidth: 1280, mx: 'auto', px: { xs: 1, md: 2 } }}>
      {/* Header */}
      <Box sx={{ display: 'flex', alignItems: 'center', flexWrap: 'wrap', gap: 1, mb: 3 }}>
        <Tooltip title="Go Back">
          <IconButton onClick={() => router.back()} sx={{ mr: 2 }}>
            <ArrowBackIcon />
          </IconButton>
        </Tooltip>
        <Typography variant="h4" component="h1" sx={{ fontWeight: 'bold' }}>
          Provider Details
        </Typography>
      </Box>

      {/* Demo Mode Banner */}
      {isDemoMode && (
        <Alert severity="info" sx={{ mb: 3 }}>
          <Typography variant="h6" gutterBottom>
            🔍 Demo Mode: Provider Verification
          </Typography>
          <Typography variant="body2">
            This is a simulated provider verification interface. In production, documents would be securely stored and accessible for review.
          </Typography>
        </Alert>
      )}

      <Box sx={{ display: 'flex', flexDirection: { xs: 'column', md: 'row' }, gap: 3 }}>
        {/* Left Column - Provider Information */}
        <Box sx={{ flex: { xs: 1, md: 2 } }}>
          {/* Basic Information Card */}
          <Card elevation={1} sx={{ mb: 3, borderRadius: 3 }}>
            <CardContent sx={{ p: 3 }}>
              <Box sx={{ display: 'flex', alignItems: 'center', mb: 3 }}>
                <Avatar
                  sx={{ 
                    width: 80, 
                    height: 80, 
                    mr: 3,
                    bgcolor: getStatusColor(provider.status) + '.main',
                  }}
                >
                  <PersonIcon fontSize="large" />
                </Avatar>
                <Box sx={{ flex: 1 }}>
                  <Typography variant="h5" sx={{ fontWeight: 'bold', mb: 1 }}>
                    {provider.name}
                  </Typography>
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                    <Chip
                      label={provider.status}
                      color={getStatusColor(provider.status)}
                      icon={getStatusIcon(provider.status)}
                    />
                    <Chip
                      label={provider.serviceCategory}
                      variant="outlined"
                      icon={<BusinessIcon />}
                    />
                  </Box>
                  <Box sx={{ display: 'flex', alignItems: 'center' }}>
                    <Rating value={provider.averageRating} readOnly size="small" />
                    <Typography variant="body2" color="text.secondary" sx={{ ml: 1 }}>
                      {provider.averageRating.toFixed(1)} average rating
                    </Typography>
                  </Box>
                  <Box sx={{ mt: 1.5, display: 'flex', flexWrap: 'wrap', gap: 1 }}>
                    <Button
                      size="small"
                      variant="outlined"
                      startIcon={<ContentCopyIcon />}
                      onClick={() => handleCopyValue('Provider ID', provider.id)}
                    >
                      Copy ID
                    </Button>
                    <Button
                      size="small"
                      variant="outlined"
                      startIcon={<ContentCopyIcon />}
                      onClick={() => handleCopyValue('Email', provider.email)}
                    >
                      Copy Email
                    </Button>
                  </Box>
                </Box>
              </Box>

              <Divider sx={{ mb: 3 }} />

              <Box sx={{ display: 'flex', flexDirection: { xs: 'column', sm: 'row' }, gap: 3 }}>
                <Box sx={{ flex: 1 }}>
                  <List sx={{ p: 0 }}>
                    <ListItem sx={{ px: 0 }}>
                      <ListItemIcon>
                        <EmailIcon />
                      </ListItemIcon>
                      <ListItemText
                        primary="Email"
                        secondary={provider.email}
                      />
                    </ListItem>
                    {provider.phone && (
                      <ListItem sx={{ px: 0 }}>
                        <ListItemIcon>
                          <PhoneIcon />
                        </ListItemIcon>
                        <ListItemText
                          primary="Phone"
                          secondary={provider.phone}
                        />
                      </ListItem>
                    )}
                  </List>
                </Box>
                <Box sx={{ flex: 1 }}>
                  <List sx={{ p: 0 }}>
                    <ListItem sx={{ px: 0 }}>
                      <ListItemIcon>
                        <CalendarTodayIcon />
                      </ListItemIcon>
                      <ListItemText
                        primary="Join Date"
                        secondary={provider.joinDate.toLocaleDateString()}
                      />
                    </ListItem>
                    {provider.lastActivity && (
                      <ListItem sx={{ px: 0 }}>
                        <ListItemIcon>
                          <ScheduleIcon />
                        </ListItemIcon>
                        <ListItemText
                          primary="Last Activity"
                          secondary={provider.lastActivity.toLocaleDateString()}
                        />
                      </ListItem>
                    )}
                  </List>
                </Box>
              </Box>

              {provider.description && (
                <Box sx={{ mt: 3 }}>
                  <Typography variant="h6" sx={{ fontWeight: 'bold', mb: 1, display: 'flex', alignItems: 'center' }}>
                    <DescriptionIcon sx={{ mr: 1 }} />
                    Description
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    {provider.description}
                  </Typography>
                </Box>
              )}
            </CardContent>
          </Card>

          {/* Documents Card */}
          {provider.status === 'Pending Approval' && provider.documents && (
            <Card elevation={1} sx={{ borderRadius: 3 }}>
              <CardContent sx={{ p: 3 }}>
                <Typography variant="h6" sx={{ fontWeight: 'bold', mb: 3, display: 'flex', alignItems: 'center' }}>
                  <DescriptionIcon sx={{ mr: 1 }} />
                  Submitted Documents
                </Typography>

                <Box sx={{ display: 'flex', flexDirection: { xs: 'column', sm: 'row' }, gap: 2 }}>
                  {provider.documents.idProof && (
                    <Paper
                      variant="outlined"
                      sx={{
                        flex: 1,
                        p: 2,
                        textAlign: 'center',
                        '&:hover': { bgcolor: 'action.hover' },
                      }}
                    >
                      <DescriptionIcon sx={{ fontSize: 48, color: 'primary.main', mb: 1 }} />
                      <Typography variant="subtitle2" sx={{ fontWeight: 'bold' }}>
                        ID Proof
                      </Typography>
                      <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                        Government issued ID
                      </Typography>
                      <Button
                        size="small"
                        variant="outlined"
                        startIcon={<DownloadIcon />}
                        onClick={() => {
                          if (isDemoMode) {
                            showFeedback('info', 'Demo Mode: In production, this would download the actual document.');
                          }
                        }}
                      >
                        View Document
                      </Button>
                    </Paper>
                  )}

                  {provider.documents.businessLicense && (
                    <Paper
                      variant="outlined"
                      sx={{
                        flex: 1,
                        p: 2,
                        textAlign: 'center',
                        '&:hover': { bgcolor: 'action.hover' },
                      }}
                    >
                      <VerifiedIcon sx={{ fontSize: 48, color: 'success.main', mb: 1 }} />
                      <Typography variant="subtitle2" sx={{ fontWeight: 'bold' }}>
                        Business License
                      </Typography>
                      <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                        Business registration
                      </Typography>
                      <Button
                        size="small"
                        variant="outlined"
                        startIcon={<DownloadIcon />}
                        onClick={() => {
                          if (isDemoMode) {
                            showFeedback('info', 'Demo Mode: In production, this would download the actual document.');
                          }
                        }}
                      >
                        View Document
                      </Button>
                    </Paper>
                  )}

                  {provider.documents.insurance && (
                    <Paper
                      variant="outlined"
                      sx={{
                        flex: 1,
                        p: 2,
                        textAlign: 'center',
                        '&:hover': { bgcolor: 'action.hover' },
                      }}
                    >
                      <CheckCircleIcon sx={{ fontSize: 48, color: 'info.main', mb: 1 }} />
                      <Typography variant="subtitle2" sx={{ fontWeight: 'bold' }}>
                        Insurance
                      </Typography>
                      <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                        Liability insurance
                      </Typography>
                      <Button
                        size="small"
                        variant="outlined"
                        startIcon={<DownloadIcon />}
                        onClick={() => {
                          if (isDemoMode) {
                            showFeedback('info', 'Demo Mode: In production, this would download the actual document.');
                          }
                        }}
                      >
                        View Document
                      </Button>
                    </Paper>
                  )}
                </Box>
              </CardContent>
            </Card>
          )}
        </Box>

        {/* Right Column - Actions */}
        <Box sx={{ flex: { xs: 1, md: 1 }, minWidth: { md: 350 } }}>
          {/* Verification Actions Card */}
          {provider.status === 'Pending Approval' && (
            <Card elevation={1} sx={{ mb: 3, borderRadius: 3 }}>
              <CardContent sx={{ p: 3 }}>
                <Typography variant="h6" sx={{ fontWeight: 'bold', mb: 3, display: 'flex', alignItems: 'center' }}>
                  <VerifiedIcon sx={{ mr: 1 }} />
                  Verification Actions
                </Typography>

                {provider.verificationNotes && (
                  <Alert severity="info" sx={{ mb: 3 }}>
                    <Typography variant="body2">
                      {provider.verificationNotes}
                    </Typography>
                  </Alert>
                )}

                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
                  <Button
                    variant="contained"
                    color="success"
                    size="large"
                    startIcon={<CheckCircleIcon />}
                    onClick={handleApprove}
                    disabled={actionLoading}
                    fullWidth
                  >
                    {actionLoading ? 'Processing...' : 'Approve Provider'}
                  </Button>

                  <Button
                    variant="contained"
                    color="error"
                    size="large"
                    startIcon={<CancelIcon />}
                    onClick={() => setRejectDialogOpen(true)}
                    disabled={actionLoading}
                    fullWidth
                  >
                    Reject Provider
                  </Button>
                </Box>
              </CardContent>
            </Card>
          )}

          {/* Provider Management Actions */}
          {provider.status === 'Active' && (
            <Card elevation={1} sx={{ mb: 3, borderRadius: 3 }}>
              <CardContent sx={{ p: 3 }}>
                <Typography variant="h6" sx={{ fontWeight: 'bold', mb: 3 }}>
                  Provider Management
                </Typography>

                <Button
                  variant="outlined"
                  color="warning"
                  size="large"
                  startIcon={<BlockIcon />}
                  onClick={handleSuspend}
                  disabled={actionLoading}
                  fullWidth
                >
                  {actionLoading ? 'Processing...' : 'Suspend Provider'}
                </Button>
              </CardContent>
            </Card>
          )}

          {/* Rejection Reason Card */}
          {provider.status === 'Rejected' && provider.rejectionReason && (
            <Card elevation={1} sx={{ borderRadius: 3 }}>
              <CardContent sx={{ p: 3 }}>
                <Typography variant="h6" sx={{ fontWeight: 'bold', mb: 2, color: 'error.main' }}>
                  Rejection Reason
                </Typography>
                <Typography variant="body2" color="text.secondary">
                  {provider.rejectionReason}
                </Typography>
              </CardContent>
            </Card>
          )}

          {/* Provider Stats Card */}
          <Card elevation={1} sx={{ borderRadius: 3 }}>
            <CardContent sx={{ p: 3 }}>
              <Typography variant="h6" sx={{ fontWeight: 'bold', mb: 3 }}>
                Quick Stats
              </Typography>

              <List sx={{ p: 0 }}>
                <ListItem sx={{ px: 0 }}>
                  <ListItemIcon>
                    <StarIcon />
                  </ListItemIcon>
                  <ListItemText
                    primary="Rating"
                    secondary={`${provider.averageRating.toFixed(1)}/5.0`}
                  />
                </ListItem>
                <ListItem sx={{ px: 0 }}>
                  <ListItemIcon>
                    <BusinessIcon />
                  </ListItemIcon>
                  <ListItemText
                    primary="Service Category"
                    secondary={provider.serviceCategory}
                  />
                </ListItem>
                <ListItem sx={{ px: 0 }}>
                  <ListItemIcon>
                    <CalendarTodayIcon />
                  </ListItemIcon>
                  <ListItemText
                    primary="Member Since"
                    secondary={provider.joinDate.toLocaleDateString()}
                  />
                </ListItem>
              </List>
            </CardContent>
          </Card>
        </Box>
      </Box>

      {/* Rejection Dialog */}
      <Dialog
        open={rejectDialogOpen}
        onClose={() => setRejectDialogOpen(false)}
        maxWidth="sm"
        fullWidth
      >
        <DialogTitle>Reject Provider Application</DialogTitle>
        <DialogContent>
          <DialogContentText sx={{ mb: 2 }}>
            Please provide a reason for rejecting this provider&rsquo;s application. This will help them understand what needs to be improved for future applications.
          </DialogContentText>
          <TextField
            autoFocus
            margin="dense"
            label="Rejection Reason"
            fullWidth
            multiline
            rows={4}
            variant="outlined"
            value={rejectionReason}
            onChange={(e) => setRejectionReason(e.target.value)}
            placeholder="e.g., Incomplete documentation, invalid business license, etc."
          />
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setRejectDialogOpen(false)}>
            Cancel
          </Button>
          <Button
            onClick={handleReject}
            color="error"
            variant="contained"
            disabled={!rejectionReason.trim() || actionLoading}
          >
            {actionLoading ? 'Rejecting...' : 'Reject Provider'}
          </Button>
        </DialogActions>
      </Dialog>

      <Snackbar
        open={feedback.open}
        autoHideDuration={3500}
        onClose={() => setFeedback(prev => ({ ...prev, open: false }))}
        anchorOrigin={{ vertical: 'bottom', horizontal: 'right' }}
      >
        <Alert
          severity={feedback.severity}
          variant="filled"
          onClose={() => setFeedback(prev => ({ ...prev, open: false }))}
          sx={{ width: '100%' }}
        >
          {feedback.message}
        </Alert>
      </Snackbar>
    </Box>
  );
};

export default ProviderDetailsPage;