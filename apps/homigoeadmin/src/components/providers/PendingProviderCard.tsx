import React from 'react';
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
} from '@mui/material';
import {
  CheckCircle as CheckCircleIcon,
  Cancel as CancelIcon,
  Email as EmailIcon,
  Phone as PhoneIcon,
  Category as CategoryIcon,
  Info as InfoIcon,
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
                  onClick={onReject}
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
                  onClick={onApprove}
                  disabled={approving || rejecting}
                >
                  Approve
                </Button>
              </span>
            </Tooltip>
          </Stack>
        </Stack>
      </CardContent>
    </Card>
  );
};

export default PendingProviderCard;
