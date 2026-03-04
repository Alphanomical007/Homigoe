import React, { useState } from 'react';
import {
  Card,
  CardContent,
  CardHeader,
  Chip,
  Divider,
  Stack,
  Tooltip,
  Typography,
  Button,
  Box,
  IconButton,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogContentText,
  DialogActions,
} from '@mui/material';
import {
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  Email as EmailIcon,
  Phone as PhoneIcon,
  Category as CategoryIcon,
  Info as InfoIcon,
  ContentCopy as ContentCopyIcon,
} from '@mui/icons-material';
import type { Provider } from '@/services/userService';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

interface PendingProviderCardProps {
  provider: Provider;
  onApprove: () => void;
  onReject: () => void;
  approving?: boolean;
  rejecting?: boolean;
}

const PendingProviderCard: React.FC<PendingProviderCardProps> = ({
  provider,
  onApprove,
  onReject,
  approving = false,
  rejecting = false,
}) => {
  const [pendingAction, setPendingAction] = useState<'approve' | 'reject' | null>(null);
  const isSubmitting = approving || rejecting;

  const joinDateLabel = provider.joinDate
    ? provider.joinDate.toLocaleDateString(undefined, {
        year: 'numeric',
        month: 'short',
        day: 'numeric',
      })
    : 'N/A';

  return (
    <Card elevation={3} sx={{ height: '100%', borderRadius: 3 }}>
      <CardHeader
        title={
          <Stack direction="row" alignItems="center" spacing={1}>
            <Typography variant="h6" fontWeight={700}>
              {provider.name}
            </Typography>
            <Chip label={provider.status} color="warning" size="small" />
            <InfoTooltip label="Submitted provider awaiting verification." />
          </Stack>
        }
        subheader={`Joined ${joinDateLabel}`}
      />
      <CardContent sx={{ pt: 0 }}>
        <Box sx={{ mb: 2 }}>
          <ShadcnCallout
            title="Verify before approval"
            description="Check docs, category, and rating, then approve or reject. Actions sync back to the grid."
            badge="Pending"
            tone="warn"
          />
        </Box>
        <Stack spacing={2}>
          <Stack direction="row" spacing={1} alignItems="center" justifyContent="flex-end">
            <Tooltip title={provider.email ? 'Email provider' : 'No email available'}>
              <span>
                <IconButton
                  size="small"
                  onClick={() => provider.email && window.open(`mailto:${provider.email}`, '_blank')}
                  disabled={!provider.email}
                >
                  <EmailIcon fontSize="small" />
                </IconButton>
              </span>
            </Tooltip>
            <Tooltip title={provider.phone ? 'Call provider' : 'No phone available'}>
              <span>
                <IconButton
                  size="small"
                  onClick={() => provider.phone && window.open(`tel:${provider.phone}`, '_self')}
                  disabled={!provider.phone}
                >
                  <PhoneIcon fontSize="small" />
                </IconButton>
              </span>
            </Tooltip>
            <Tooltip title="Copy Provider ID">
              <span>
                <IconButton
                  size="small"
                  onClick={() => {
                    if (navigator.clipboard?.writeText) {
                      navigator.clipboard.writeText(provider.id);
                    }
                  }}
                >
                  <ContentCopyIcon fontSize="small" />
                </IconButton>
              </span>
            </Tooltip>
          </Stack>
          <Stack spacing={1.5}>
            <Stack direction="row" alignItems="center" spacing={1}>
              <CategoryIcon color="primary" fontSize="small" />
              <Typography variant="body2">{provider.serviceCategory || 'Unspecified category'}</Typography>
            </Stack>
            <Stack direction="row" alignItems="center" spacing={1}>
              <InfoIcon color="primary" fontSize="small" />
              <Typography variant="body2">Avg. Rating: {provider.averageRating?.toFixed(1) ?? '—'}</Typography>
            </Stack>
            <Stack direction="row" alignItems="center" spacing={1}>
              <EmailIcon color="primary" fontSize="small" />
              <Typography variant="body2">{provider.email || 'No email on file'}</Typography>
            </Stack>
            <Stack direction="row" alignItems="center" spacing={1}>
              <PhoneIcon color="primary" fontSize="small" />
              <Typography variant="body2">{provider.phone || 'No phone on file'}</Typography>
            </Stack>
          </Stack>

          <>
            <Divider flexItem>
              <Chip label="Submission Notes" variant="outlined" size="small" />
            </Divider>
            <Typography variant="body2" color="text.secondary">
              {provider.description || 'No additional notes included with this application.'}
            </Typography>
          </>

          <Stack direction={{ xs: 'column', sm: 'row' }} spacing={1.5} justifyContent="flex-end">
            <Tooltip title="Reject provider">
              <span>
                <Button
                  variant="outlined"
                  color="error"
                  startIcon={<CancelIcon />}
                  onClick={() => setPendingAction('reject')}
                  disabled={approving || rejecting}
                >
                  Reject
                </Button>
              </span>
            </Tooltip>
            <Tooltip title="Approve provider">
              <span>
                <Button
                  variant="contained"
                  color="success"
                  startIcon={<CheckCircleIcon />}
                  onClick={() => setPendingAction('approve')}
                  disabled={approving || rejecting}
                >
                  Approve
                </Button>
              </span>
            </Tooltip>
          </Stack>
        </Stack>
      </CardContent>
      <Dialog
        open={pendingAction != null}
        onClose={isSubmitting ? undefined : () => setPendingAction(null)}
        maxWidth="xs"
        fullWidth
      >
        <DialogTitle>
          {pendingAction === 'approve' ? 'Approve provider?' : 'Reject provider?'}
        </DialogTitle>
        <DialogContent>
          <DialogContentText>
            {pendingAction === 'approve'
              ? `Confirm approving ${provider.name}. They will become active immediately.`
              : `Confirm rejecting ${provider.name}. You can still review details before this action.`}
          </DialogContentText>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setPendingAction(null)} disabled={isSubmitting}>Cancel</Button>
          <Button
            variant="contained"
            color={pendingAction === 'approve' ? 'success' : 'error'}
            disabled={isSubmitting}
            onClick={() => {
              if (pendingAction === 'approve') {
                onApprove();
              } else {
                onReject();
              }
              setPendingAction(null);
            }}
          >
            {isSubmitting
              ? 'Submitting...'
              : pendingAction === 'approve'
                ? 'Confirm Approve'
                : 'Confirm Reject'}
          </Button>
        </DialogActions>
      </Dialog>
    </Card>
  );
};

export default PendingProviderCard;
