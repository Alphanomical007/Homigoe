import React, { useState, useEffect } from 'react';
import {
    Dialog,
    DialogTitle,
    DialogContent,
    DialogActions,
    TextField,
    Button,
    FormControlLabel,
    Switch,
    Box,
    Typography,
} from '@mui/material';

export type CategoryPayload = {
    id?: string;
    name: string;
    order: number;
    isActive: boolean;
};

interface CategoryDialogProps {
    open: boolean;
    onClose: () => void;
    onSave: (payload: CategoryPayload) => void;
    category?: CategoryPayload;
}

export default function CategoryDialog({
    open,
    onClose,
    onSave,
    category,
}: CategoryDialogProps) {
    const [name, setName] = useState('');
    const [order, setOrder] = useState(0);
    const [isActive, setIsActive] = useState(true);

    useEffect(() => {
        if (category) {
            setName(category.name);
            setOrder(category.order);
            setIsActive(category.isActive);
        } else {
            setName('');
            setOrder(0);
            setIsActive(true);
        }
    }, [category, open]);

    const handleSave = () => {
        onSave({
            id: category?.id,
            name,
            order,
            isActive,
        });
    };

    return (
        <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
            <DialogTitle>
                {category ? 'Edit Category' : 'Add Category'}
            </DialogTitle>
            <DialogContent>
                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2, mt: 1 }}>
                    <TextField
                        label="Category Name"
                        value={name}
                        onChange={(e) => setName(e.target.value)}
                        fullWidth
                        required
                        autoFocus
                    />
                    <TextField
                        label="Order / Priority"
                        type="number"
                        value={order}
                        onChange={(e) => setOrder(Number(e.target.value))}
                        fullWidth
                        helperText="Lower numbers appear first"
                    />
                    <FormControlLabel
                        control={
                            <Switch
                                checked={isActive}
                                onChange={(e) => setIsActive(e.target.checked)}
                            />
                        }
                        label="Active"
                    />
                </Box>
            </DialogContent>
            <DialogActions>
                <Button onClick={onClose}>Cancel</Button>
                <Button onClick={handleSave} variant="contained" disabled={!name.trim()}>
                    Save
                </Button>
            </DialogActions>
        </Dialog>
    );
}
