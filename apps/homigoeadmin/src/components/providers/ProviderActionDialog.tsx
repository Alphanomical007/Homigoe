import React, { useEffect, useState } from 'react';
import {
    Dialog,
    DialogTitle,
    DialogContent,
    DialogActions,
    Button,
    TextField,
    Typography,
    Alert,
    Stack,
    Chip,
} from '@mui/material';

interface ProviderActionDialogProps {
    open: boolean;
    onClose: () => void;
    onConfirm: (action: string, reason?: string) => void;
    providerName?: string;
    actionType: 'approve' | 'reject' | 'suspend' | 'activate' | null;
}

const ProviderActionDialog: React.FC<ProviderActionDialogProps> = ({
    open,
    onClose,
    onConfirm,
    providerName,
    actionType,
}) => {
    const [reason, setReason] = useState('');

    useEffect(() => {
        if (!open) return;
        setReason('');
    }, [open, actionType, providerName]);

    const handleConfirm = () => {
        if (!actionType) return;
        onConfirm(actionType, reason.trim());
        onClose();
    };

    const getTitle = () => {
        switch (actionType) {
            case 'approve':
                return 'Approve Provider';
            case 'reject':
                return 'Reject Provider';
            case 'suspend':
                return 'Suspend Provider';
            case 'activate':
                return 'Activate Provider';
            default:
                return 'Provider Action';
        }
    };

    const getDescription = () => {
        switch (actionType) {
            case 'approve':
                return `Are you sure you want to approve ${providerName}? They will be able to accept bookings immediately.`;
            case 'reject':
                return `Are you sure you want to reject ${providerName}? Please provide a reason below.`;
            case 'suspend':
                return `Are you sure you want to suspend ${providerName}? They will not be able to accept new bookings.`;
            case 'activate':
                return `Are you sure you want to reactivate ${providerName}?`;
            default:
                return '';
        }
    };

    const isReasonRequired = actionType === 'reject' || actionType === 'suspend';
    const hasStrongReason = reason.trim().length >= 8;
    const remainingChars = Math.max(0, 8 - reason.trim().length);

    const quickReasons = actionType === 'reject'
        ? ['Incomplete documents', 'Identity mismatch', 'Service info unclear']
        : actionType === 'suspend'
            ? ['Policy violation', 'Repeated customer complaints', 'Compliance review required']
            : [];

    const confirmLabel = actionType === 'approve'
        ? 'Approve'
        : actionType === 'activate'
            ? 'Activate'
            : actionType === 'reject'
                ? 'Reject'
                : actionType === 'suspend'
                    ? 'Suspend'
                    : 'Confirm';

    return (
        <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
            <DialogTitle>{getTitle()}</DialogTitle>
            <DialogContent>
                {(actionType === 'reject' || actionType === 'suspend') && (
                    <Alert severity="warning" sx={{ mb: 2 }}>
                        This action impacts provider availability and should include a clear reason.
                    </Alert>
                )}
                <Typography variant="body1" gutterBottom>
                    {getDescription()}
                </Typography>
                {(isReasonRequired || actionType === 'approve' || actionType === 'activate') && (
                    <>
                        <TextField
                            autoFocus
                            margin="dense"
                            id="reason"
                            label={isReasonRequired ? "Reason" : "Notes (Optional)"}
                            type="text"
                            fullWidth
                            multiline
                            rows={3}
                            variant="outlined"
                            value={reason}
                            onChange={(e) => setReason(e.target.value)}
                            required={isReasonRequired}
                            helperText={isReasonRequired
                                ? (remainingChars > 0
                                    ? `Add ${remainingChars} more character${remainingChars === 1 ? '' : 's'} for a clear reason.`
                                    : 'Reason length looks good.')
                                : 'Optional internal note.'}
                            sx={{ mt: 2 }}
                        />
                        <Typography variant="caption" color="text.secondary" sx={{ mt: 0.5, display: 'block' }}>
                            {reason.trim().length} character{reason.trim().length === 1 ? '' : 's'} entered
                        </Typography>
                        {quickReasons.length > 0 && (
                            <Stack direction="row" spacing={1} sx={{ mt: 1, flexWrap: 'wrap', rowGap: 1 }}>
                                {quickReasons.map((item) => (
                                    <Chip
                                        key={item}
                                        label={item}
                                        onClick={() => setReason(item)}
                                        variant="outlined"
                                        size="small"
                                    />
                                ))}
                            </Stack>
                        )}
                    </>
                )}
            </DialogContent>
            <DialogActions>
                <Button onClick={onClose}>Cancel</Button>
                <Button
                    onClick={handleConfirm}
                    variant="contained"
                    color={actionType === 'approve' || actionType === 'activate' ? 'success' : 'error'}
                    disabled={!actionType || (isReasonRequired && !hasStrongReason)}
                >
                    {confirmLabel}
                </Button>
            </DialogActions>
        </Dialog>
    );
};

export default ProviderActionDialog;
