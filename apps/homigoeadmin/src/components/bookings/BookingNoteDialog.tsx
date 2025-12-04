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

interface BookingNoteDialogProps {
    open: boolean;
    onClose: () => void;
    onSave: (note: string) => void;
    bookingId?: string;
    initialNote?: string;
}

const BookingNoteDialog: React.FC<BookingNoteDialogProps> = ({
    open,
    onClose,
    onSave,
    bookingId,
    initialNote = '',
}) => {
    const [note, setNote] = useState(initialNote);

    const handleSave = () => {
        onSave(note);
        onClose();
    };

    return (
        <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
            <DialogTitle>Add Note to Booking {bookingId}</DialogTitle>
            <DialogContent>
                <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                    Add an internal note for this booking. This will not be visible to the customer or provider.
                </Typography>
                <TextField
                    autoFocus
                    margin="dense"
                    id="note"
                    label="Note"
                    type="text"
                    fullWidth
                    multiline
                    rows={4}
                    variant="outlined"
                    value={note}
                    onChange={(e) => setNote(e.target.value)}
                />
            </DialogContent>
            <DialogActions>
                <Button onClick={onClose}>Cancel</Button>
                <Button onClick={handleSave} variant="contained" color="primary">
                    Save Note
                </Button>
            </DialogActions>
        </Dialog>
    );
};

export default BookingNoteDialog;
