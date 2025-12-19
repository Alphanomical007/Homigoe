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
    MenuItem,
} from '@mui/material';

export type SubCategoryPayload = {
    id?: string;
    categoryId: string;
    name: string;
    description: string;
    order: number;
    isActive: boolean;
};

interface SubCategoryDialogProps {
    open: boolean;
    onClose: () => void;
    onSave: (payload: SubCategoryPayload) => void;
    subCategory?: SubCategoryPayload;
    categories: { id: string; name: string }[];
    initialCategoryId?: string;
}

export default function SubCategoryDialog({
    open,
    onClose,
    onSave,
    subCategory,
    categories,
    initialCategoryId,
}: SubCategoryDialogProps) {
    const [categoryId, setCategoryId] = useState('');
    const [name, setName] = useState('');
    const [description, setDescription] = useState('');
    const [order, setOrder] = useState(0);
    const [isActive, setIsActive] = useState(true);

    useEffect(() => {
        if (subCategory) {
            setCategoryId(subCategory.categoryId);
            setName(subCategory.name);
            setDescription(subCategory.description);
            setOrder(subCategory.order);
            setIsActive(subCategory.isActive);
        } else {
            setCategoryId(initialCategoryId || (categories.length > 0 ? categories[0].id : ''));
            setName('');
            setDescription('');
            setOrder(0);
            setIsActive(true);
        }
    }, [subCategory, open, categories, initialCategoryId]);

    const handleSave = () => {
        onSave({
            id: subCategory?.id,
            categoryId,
            name,
            description,
            order,
            isActive,
        });
    };

    return (
        <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
            <DialogTitle>
                {subCategory ? 'Edit Sub-Category' : 'Add Sub-Category'}
            </DialogTitle>
            <DialogContent>
                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2, mt: 1 }}>
                    <TextField
                        select
                        label="Parent Category"
                        value={categoryId}
                        onChange={(e) => setCategoryId(e.target.value)}
                        fullWidth
                        required
                    >
                        {categories.map((cat) => (
                            <MenuItem key={cat.id} value={cat.id}>
                                {cat.name}
                            </MenuItem>
                        ))}
                    </TextField>
                    <TextField
                        label="Sub-Category Name"
                        value={name}
                        onChange={(e) => setName(e.target.value)}
                        fullWidth
                        required
                    />
                    <TextField
                        label="Description"
                        value={description}
                        onChange={(e) => setDescription(e.target.value)}
                        fullWidth
                        multiline
                        rows={2}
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
                <Button onClick={handleSave} variant="contained" disabled={!name?.trim() || !categoryId}>
                    Save
                </Button>
            </DialogActions>
        </Dialog>
    );
}
