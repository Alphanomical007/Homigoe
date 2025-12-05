import React, { useState, useEffect, useMemo } from 'react';
import {
    Dialog,
    DialogTitle,
    DialogContent,
    DialogActions,
    Button,
    TextField,
    FormControl,
    InputLabel,
    Select,
    MenuItem,
    Stack,
    Chip,
    Switch,
    FormControlLabel,
    InputAdornment,
    Divider,
    FormHelperText,
} from '@mui/material';
import BoltIcon from '@mui/icons-material/Bolt';
import DoneIcon from '@mui/icons-material/Done';
import PauseIcon from '@mui/icons-material/Pause';

interface Service {
    id?: string;
    name: string;
    description: string;
    price: number;
    category: string;
    isActive: boolean;
}

interface ServiceDialogProps {
    open: boolean;
    onClose: () => void;
    onSave: (service: Service) => void | Promise<void>;
    onValidationError?: (message: string) => void;
    service?: Service | null;
    categories?: string[];
}

const ServiceDialog: React.FC<ServiceDialogProps> = ({
    open,
    onClose,
    onSave,
    service,
    categories = [],
}) => {
    const [formData, setFormData] = useState<Service>({
        name: '',
        description: '',
        price: 0,
        category: '',
        isActive: true,
    });
    const [errors, setErrors] = useState<Partial<Record<keyof Service, string>>>({});

    const categoryOptions = useMemo(() => {
        const defaults = ['Cleaning', 'Plumbing', 'Electrical', 'Moving', 'Painting'];
        const merged = [...new Set([...(categories || []), ...defaults])].filter(Boolean);
        return merged.length ? merged : defaults;
    }, [categories]);

    useEffect(() => {
        if (service) {
            setFormData(service);
        } else {
            setFormData({
                name: '',
                description: '',
                price: 0,
                category: categoryOptions[0] ?? '',
                isActive: true,
            });
        }
        setErrors({});
        // eslint-disable-next-line react-hooks/exhaustive-deps
    }, [service, open]);

    const handleChange = (field: keyof Service, value: string | number | boolean) => {
        setFormData((prev) => ({ ...prev, [field]: value }));
        setErrors((prev) => ({ ...prev, [field]: undefined }));
    };

    const handleSave = () => {
        const trimmedName = formData.name.trim();
        const trimmedDescription = formData.description.trim();
        const trimmedCategory = formData.category.trim();
        const normalizedPrice = Number.isFinite(formData.price) ? Number(formData.price) : 0;

        const validationErrors: Partial<Record<keyof Service, string>> = {};
        if (!trimmedName) validationErrors.name = 'Name is required';
        if (!trimmedDescription) validationErrors.description = 'Description is required';
        if (!trimmedCategory) validationErrors.category = 'Category is required';
        if (normalizedPrice <= 0) validationErrors.price = 'Price must be greater than 0';

        if (Object.keys(validationErrors).length) {
            setErrors(validationErrors);
            onValidationError?.('Please fill all required fields and set price above 0.');
            return;
        }

        onSave({
            ...formData,
            name: trimmedName,
            description: trimmedDescription,
            category: trimmedCategory,
            price: normalizedPrice,
        });
    };

    return (
        <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
            <DialogTitle sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <BoltIcon fontSize="small" color="primary" />
                {service ? 'Edit Service' : 'Add New Service'}
                {service?.isActive === false ? (
                    <Chip size="small" color="default" label="Inactive" icon={<PauseIcon />} sx={{ ml: 'auto' }} />
                ) : (
                    <Chip size="small" color="success" label="Live" icon={<DoneIcon />} sx={{ ml: 'auto' }} />
                )}
            </DialogTitle>
            <DialogContent dividers sx={{ pt: 2 }}>
                <Stack spacing={2} sx={{ mt: 1 }}>
                    <TextField
                        label="Service Name"
                        value={formData.name}
                        onChange={(e) => handleChange('name', e.target.value)}
                        fullWidth
                        required
                        error={Boolean(errors.name)}
                        helperText={errors.name}
                    />
                    <TextField
                        label="Description"
                        value={formData.description}
                        onChange={(e) => handleChange('description', e.target.value)}
                        multiline
                        rows={3}
                        fullWidth
                        required
                        error={Boolean(errors.description)}
                        helperText={errors.description}
                    />
                    <TextField
                        label="Price"
                        type="number"
                        value={formData.price}
                        onChange={(e) => handleChange('price', Number(e.target.value))}
                        fullWidth
                        required
                        error={Boolean(errors.price)}
                        helperText={errors.price}
                        InputProps={{
                            startAdornment: <InputAdornment position="start">₹</InputAdornment>,
                        }}
                    />

                    {categoryOptions.length ? (
                        <FormControl fullWidth error={Boolean(errors.category)}>
                            <InputLabel>Category</InputLabel>
                            <Select
                                value={formData.category}
                                label="Category"
                                onChange={(e) => handleChange('category', e.target.value as string)}
                            >
                                {categoryOptions.map((option) => (
                                    <MenuItem key={option} value={option}>
                                        {option}
                                    </MenuItem>
                                ))}
                            </Select>
                            {errors.category && <FormHelperText>{errors.category}</FormHelperText>}
                        </FormControl>
                    ) : (
                        <TextField
                            label="Category"
                            value={formData.category}
                            onChange={(e) => handleChange('category', e.target.value)}
                            fullWidth
                            required
                            error={Boolean(errors.category)}
                            helperText={errors.category}
                        />
                    )}

                    <Divider />
                    <FormControlLabel
                        control={
                            <Switch
                                checked={formData.isActive}
                                onChange={(e) => handleChange('isActive', e.target.checked)}
                                color="success"
                            />
                        }
                        label={formData.isActive ? 'Active and visible' : 'Hidden from booking flows'}
                    />
                </Stack>
            </DialogContent>
            <DialogActions sx={{ px: 3, py: 2 }}>
                <Button onClick={onClose}>Cancel</Button>
                <Button onClick={handleSave} variant="contained" color="primary" disableElevation>
                    Save
                </Button>
            </DialogActions>
        </Dialog>
    );
};

export default ServiceDialog;
