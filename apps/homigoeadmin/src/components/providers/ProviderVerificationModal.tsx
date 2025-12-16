'use client';

import React, { useState, useEffect } from 'react';
import {
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Button,
  Box,
  Typography,
  Tabs,
  Tab,
  Avatar,
  Chip,
  TextField,
  MenuItem,
  Card,
  CardContent,
  IconButton,
  Divider,
  Alert,
  CircularProgress,
  List,
  ListItem,
  ListItemText,
  Paper,
} from '@mui/material';
import {
  Close as CloseIcon,
  CheckCircle as ApproveIcon,
  Cancel as RejectIcon,
  Description as DocumentIcon,
  Download as DownloadIcon,
  ZoomIn as ZoomInIcon,
  History as HistoryIcon,
  Person as PersonIcon,
  Email as EmailIcon,
  Phone as PhoneIcon,
  Work as WorkIcon,
  Star as StarIcon,
} from '@mui/icons-material';
import { format } from 'date-fns';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

interface Provider {
  id: string;
  name: string;
  email: string;
  phone: string;
  photoURL?: string;
  serviceType?: string;
  experience?: string;
  bio?: string;
  address?: string;
  serviceArea?: string;
  hourlyRate?: number;
  businessHours?: string;
  rating?: number;
  status: 'Pending' | 'Active' | 'Rejected' | 'Suspended';
  documents?: {
    id: string;
    type: 'id' | 'certificate' | 'license';
    name: string;
    url: string;
    uploadedAt: Date;
  }[];
  verificationHistory?: {
    id: string;
    action: 'approved' | 'rejected' | 'requested_changes';
    adminName: string;
    notes?: string;
    reason?: string;
    timestamp: Date;
  }[];
  createdAt: Date;
}

interface ProviderVerificationModalProps {
  open: boolean;
  onClose: () => void;
  provider: Provider | null;
  onApprove: (notes: string) => Promise<void>;
  onReject: (reason: string, details: string) => Promise<void>;
}

const rejectionReasons = [
  'Incomplete Documentation',
  'Invalid Credentials',
  'Failed Background Check',
  'Insufficient Experience',
  'Service Area Unavailable',
  'Duplicate Account',
  'Other',
];

export default function ProviderVerificationModal({
  open,
  onClose,
  provider,
  onApprove,
  onReject,
}: ProviderVerificationModalProps) {
  const [activeTab, setActiveTab] = useState(0);
  const [approvalNotes, setApprovalNotes] = useState('');
  const [rejectionReason, setRejectionReason] = useState('');
  const [rejectionDetails, setRejectionDetails] = useState('');
  const [selectedDocument, setSelectedDocument] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (open) {
      setActiveTab(0);
      setApprovalNotes('');
      setRejectionReason('');
      setRejectionDetails('');
      setSelectedDocument(null);
      setError(null);
    }
  }, [open]);

  const handleApprove = async () => {
    try {
      setLoading(true);
      setError(null);
      await onApprove(approvalNotes);
      onClose();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to approve provider');
    } finally {
      setLoading(false);
    }
  };

  const handleReject = async () => {
    if (!rejectionReason) {
      setError('Please select a rejection reason');
      return;
    }

    try {
      setLoading(true);
      setError(null);
      await onReject(rejectionReason, rejectionDetails);
      onClose();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to reject provider');
    } finally {
      setLoading(false);
    }
  };

  const handleDownloadDocument = (url: string, fileName: string) => {
    const link = document.createElement('a');
    link.href = url;
    link.download = fileName;
    link.click();
  };

  const syncDescription = 'Approve/reject writes sync back to the providers grid; docs download directly.';

  if (!provider) return null;

  return (
    <Dialog
      open={open}
      onClose={onClose}
      maxWidth="md"
      fullWidth
      PaperProps={{
        sx: { minHeight: '600px', maxHeight: '90vh' },
      }}
    >
      <DialogTitle
        sx={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          borderBottom: 1,
          borderColor: 'divider',
          pb: 2,
        }}
      >
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
          <Typography variant="h6">Provider Verification</Typography>
          <Chip
            label={provider.status}
            color={
              provider.status === 'Active'
                ? 'success'
                : provider.status === 'Pending'
                  ? 'warning'
                  : 'error'
            }
            size="small"
          />
        </Box>
        <IconButton onClick={onClose} edge="end">
          <CloseIcon />
        </IconButton>
      </DialogTitle>

      <Box sx={{ px: 3, pt: 1 }}>
        <ShadcnCallout
          title="Verification workflow"
          description={syncDescription}
          badge="Live"
          tone="info"
        />
      </Box>

      <Tabs
        value={activeTab}
        onChange={(_, newValue) => setActiveTab(newValue)}
        sx={{ borderBottom: 1, borderColor: 'divider', px: 3 }}
      >
        <Tab label="Overview" icon={<PersonIcon />} iconPosition="start" />
        <Tab label="Documents" icon={<DocumentIcon />} iconPosition="start" />
        <Tab label="History" icon={<HistoryIcon />} iconPosition="start" />
      </Tabs>

      <DialogContent sx={{ p: 3 }}>
        {error && (
          <Alert severity="error" sx={{ mb: 2 }} onClose={() => setError(null)}>
            {error}
          </Alert>
        )}

        {activeTab === 0 && (
          <Box>
            <Card sx={{ mb: 3 }}>
              <CardContent>
                <Box sx={{ display: 'flex', gap: 3, mb: 3 }}>
                  <Avatar src={provider.photoURL} sx={{ width: 100, height: 100 }}>
                    {provider.name.charAt(0)}
                  </Avatar>
                  <Box sx={{ flex: 1 }}>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                      <Typography variant="h5" gutterBottom>
                        {provider.name}
                      </Typography>
                      <InfoTooltip label="Identity pulled from provider profile; verify docs before approval." />
                    </Box>
                    <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1 }}>
                      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                        <EmailIcon fontSize="small" color="action" />
                        <Typography variant="body2" color="text.secondary">
                          {provider.email}
                        </Typography>
                      </Box>
                      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                        <PhoneIcon fontSize="small" color="action" />
                        <Typography variant="body2" color="text.secondary">
                          {provider.phone}
                        </Typography>
                      </Box>
                      {provider.rating && (
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                          <StarIcon fontSize="small" color="warning" />
                          <Typography variant="body2" color="text.secondary">
                            {provider.rating.toFixed(1)} / 5.0
                          </Typography>
                        </Box>
                      )}
                    </Box>
                  </Box>
                </Box>

                <Divider sx={{ my: 2 }} />

                <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 2 }}>
                  <Box>
                    <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                      Service Type
                    </Typography>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                      <WorkIcon fontSize="small" color="primary" />
                      <Typography variant="body1">
                        {provider.serviceType || 'Not specified'}
                      </Typography>
                    </Box>
                  </Box>
                  <Box>
                    <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                      Experience
                    </Typography>
                    <Typography variant="body1">
                      {provider.experience || 'Not specified'}
                    </Typography>
                  </Box>
                  <Box>
                    <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                      Hourly Rate
                    </Typography>
                    <Typography variant="body1">
                      {provider.hourlyRate ? `₹${provider.hourlyRate}/hr` : 'Not specified'}
                    </Typography>
                  </Box>
                  <Box>
                    <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                      Service Area
                    </Typography>
                    <Typography variant="body1">
                      {provider.serviceArea || 'Not specified'}
                    </Typography>
                  </Box>
                  <Box sx={{ gridColumn: 'span 2' }}>
                    <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                      Address
                    </Typography>
                    <Typography variant="body1">
                      {provider.address || 'Not specified'}
                    </Typography>
                  </Box>
                  <Box sx={{ gridColumn: 'span 2' }}>
                    <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                      Business Hours
                    </Typography>
                    <Typography variant="body1">
                      {provider.businessHours || 'Not specified'}
                    </Typography>
                  </Box>
                  <Box sx={{ gridColumn: 'span 2' }}>
                    <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                      Bio
                    </Typography>
                    <Typography variant="body2">
                      {provider.bio || 'No bio provided'}
                    </Typography>
                  </Box>
                  <Box sx={{ gridColumn: 'span 2' }}>
                    <Typography variant="subtitle2" color="text.secondary" gutterBottom>
                      Applied On
                    </Typography>
                    <Typography variant="body2">
                      {format(provider.createdAt, 'MMM dd, yyyy hh:mm a')}
                    </Typography>
                  </Box>
                </Box>
              </CardContent>
            </Card>

            {provider.status === 'Pending' && (
              <Card>
                <CardContent>
                  <Typography variant="h6" gutterBottom>
                    Verification Decision
                  </Typography>

                  <TextField
                    fullWidth
                    multiline
                    rows={3}
                    label="Approval Notes (Optional)"
                    placeholder="Add any notes about this provider's approval..."
                    value={approvalNotes}
                    onChange={(e) => setApprovalNotes(e.target.value)}
                    sx={{ mb: 2 }}
                  />

                  <Divider sx={{ my: 2 }} />

                  <TextField
                    select
                    fullWidth
                    label="Rejection Reason"
                    value={rejectionReason}
                    onChange={(e) => setRejectionReason(e.target.value)}
                    sx={{ mb: 2 }}
                  >
                    {rejectionReasons.map((reason) => (
                      <MenuItem key={reason} value={reason}>
                        {reason}
                      </MenuItem>
                    ))}
                  </TextField>

                  <TextField
                    fullWidth
                    multiline
                    rows={3}
                    label="Additional Details"
                    placeholder="Provide detailed explanation for rejection..."
                    value={rejectionDetails}
                    onChange={(e) => setRejectionDetails(e.target.value)}
                    disabled={!rejectionReason}
                  />
                </CardContent>
              </Card>
            )}
          </Box>
        )}

        {activeTab === 1 && (
          <Box>
            <Box sx={{ mb: 2 }}>
              <ShadcnCallout
                title="Document checks"
                description="Click a card to preview in-app. Use zoom to open a new tab and download to keep an offline copy before deciding."
                badge="Reminder"
                tone="info"
              />
            </Box>
            {provider.documents && provider.documents.length > 0 ? (
              <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
                {provider.documents.map((doc) => (
                  <Card
                    key={doc.id}
                    sx={{
                      cursor: 'pointer',
                      transition: 'all 0.2s',
                      '&:hover': {
                        boxShadow: 3,
                        transform: 'translateY(-2px)',
                      },
                    }}
                    onClick={() => setSelectedDocument(doc.url)}
                  >
                    <CardContent>
                      <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                        <DocumentIcon fontSize="large" color="primary" />
                        <Box sx={{ flex: 1 }}>
                          <Typography variant="h6">{doc.name}</Typography>
                          <Typography variant="body2" color="text.secondary">
                            Type: {doc.type.toUpperCase()} • Uploaded:{' '}
                            {format(doc.uploadedAt, 'MMM dd, yyyy')}
                          </Typography>
                        </Box>
                        <Box sx={{ display: 'flex', gap: 1, alignItems: 'center' }}>
                          <IconButton
                            onClick={(e) => {
                              e.stopPropagation();
                              window.open(doc.url, '_blank');
                            }}
                            color="primary"
                          >
                            <ZoomInIcon />
                          </IconButton>
                          <IconButton
                            onClick={(e) => {
                              e.stopPropagation();
                              handleDownloadDocument(doc.url, doc.name);
                            }}
                            color="primary"
                          >
                            <DownloadIcon />
                          </IconButton>
                          <InfoTooltip label="Preview opens in-app; zoom spawns a new tab; download saves a copy." />
                        </Box>
                      </Box>
                    </CardContent>
                  </Card>
                ))}

                {selectedDocument && (
                  <Paper
                    elevation={3}
                    sx={{
                      p: 2,
                      mt: 2,
                      minHeight: 400,
                      display: 'flex',
                      justifyContent: 'center',
                      alignItems: 'center',
                    }}
                  >
                    <iframe
                      src={selectedDocument}
                      style={{
                        width: '100%',
                        height: '500px',
                        border: 'none',
                      }}
                      title="Document Viewer"
                    />
                  </Paper>
                )}
              </Box>
            ) : (
              <Alert severity="info">No documents uploaded yet</Alert>
            )}
          </Box>
        )}

        {activeTab === 2 && (
          <Box>
            <Box sx={{ mb: 2 }}>
              <ShadcnCallout
                title="Audit trail"
                description="Events mirror admin approval/rejection actions; timestamps are displayed in local browser time."
                badge="Live"
                tone="info"
              />
            </Box>
            {provider.verificationHistory && provider.verificationHistory.length > 0 ? (
              <List>
                {provider.verificationHistory.map((entry, index) => (
                  <React.Fragment key={entry.id}>
                    <ListItem
                      alignItems="flex-start"
                      sx={{
                        flexDirection: 'column',
                        gap: 1,
                        py: 2,
                      }}
                    >
                      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, width: '100%' }}>
                        <Chip
                          icon={
                            entry.action === 'approved' ? (
                              <ApproveIcon />
                            ) : entry.action === 'rejected' ? (
                              <RejectIcon />
                            ) : undefined
                          }
                          label={entry.action.replace('_', ' ').toUpperCase()}
                          color={
                            entry.action === 'approved'
                              ? 'success'
                              : entry.action === 'rejected'
                                ? 'error'
                                : 'warning'
                          }
                          size="small"
                        />
                        <InfoTooltip label="History reflects prior admin decisions with local timestamps." />
                        <Typography variant="caption" color="text.secondary" sx={{ ml: 'auto' }}>
                          {format(entry.timestamp, 'MMM dd, yyyy hh:mm a')}
                        </Typography>
                      </Box>
                      <ListItemText
                        primary={`By: ${entry.adminName}`}
                        secondary={
                          <>
                            {entry.notes && (
                              <Typography variant="body2" sx={{ mt: 0.5 }}>
                                Notes: {entry.notes}
                              </Typography>
                            )}
                            {entry.reason && (
                              <Typography variant="body2" color="error" sx={{ mt: 0.5 }}>
                                Reason: {entry.reason}
                              </Typography>
                            )}
                          </>
                        }
                      />
                    </ListItem>
                    {index < provider.verificationHistory!.length - 1 && <Divider />}
                  </React.Fragment>
                ))}
              </List>
            ) : (
              <Alert severity="info">No verification history available</Alert>
            )}
          </Box>
        )}
      </DialogContent>

      <DialogActions sx={{ borderTop: 1, borderColor: 'divider', p: 2, gap: 1 }}>
        <Button onClick={onClose} disabled={loading}>
          Cancel
        </Button>
        {provider.status === 'Pending' && (
          <>
            <Button
              variant="outlined"
              color="error"
              startIcon={<RejectIcon />}
              onClick={handleReject}
              disabled={loading || !rejectionReason}
            >
              {loading ? <CircularProgress size={20} /> : 'Reject'}
            </Button>
            <Button
              variant="contained"
              color="success"
              startIcon={<ApproveIcon />}
              onClick={handleApprove}
              disabled={loading}
            >
              {loading ? <CircularProgress size={20} /> : 'Approve'}
            </Button>
          </>
        )}
      </DialogActions>
    </Dialog>
  );
}
