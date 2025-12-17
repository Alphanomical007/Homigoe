import React, { useState } from 'react';
import {
    Dialog,
    DialogTitle,
    DialogContent,
    DialogActions,
    Button,
    TextField,
    Typography,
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

    const handleConfirm = () => {
        onConfirm(actionType || '', reason);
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

    return (
        <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
            <DialogTitle>{getTitle()}</DialogTitle>
            <DialogContent>
                <Typography variant="body1" gutterBottom>
                    {getDescription()}
                </Typography>
                {(isReasonRequired || actionType === 'approve' || actionType === 'activate') && (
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
                        sx={{ mt: 2 }}
                    />
                )}
            </DialogContent>
            <DialogActions>
                <Button onClick={onClose}>Cancel</Button>
                <Button
                    onClick={handleConfirm}
                    variant="contained"
                    color={actionType === 'approve' || actionType === 'activate' ? 'success' : 'error'}
                    disabled={isReasonRequired && !reason.trim()}
                >
                    Confirm
                </Button>
            </DialogActions>
        </Dialog>
    );
};

export default ProviderActionDialog;
