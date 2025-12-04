import React, { useState, useEffect } from 'react';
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
    Box,
} from '@mui/material';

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
    onSave: (service: Service) => void;
    service?: Service | null;
}

const ServiceDialog: React.FC<ServiceDialogProps> = ({
    open,
    onClose,
    onSave,
    service,
}) => {
    const [formData, setFormData] = useState<Service>({
        name: '',
        description: '',
        price: 0,
        category: '',
        isActive: true,
    });

    useEffect(() => {
        if (service) {
            setFormData(service);
        } else {
            setFormData({
                name: '',
                description: '',
                price: 0,
                category: '',
                isActive: true,
            });
        }
    }, [service, open]);

    const handleChange = (field: keyof Service, value: string | number | boolean) => {
        setFormData((prev) => ({ ...prev, [field]: value }));
    };

    const handleSave = () => {
        onSave(formData);
        onClose();
    };

    return (
        <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
            <DialogTitle>{service ? 'Edit Service' : 'Add New Service'}</DialogTitle>
            <DialogContent>
                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2, mt: 1 }}>
                    <TextField
                        label="Service Name"
                        value={formData.name}
                        onChange={(e) => handleChange('name', e.target.value)}
                        fullWidth
                        required
                    />
                    <TextField
                        label="Description"
                        value={formData.description}
                        onChange={(e) => handleChange('description', e.target.value)}
                        multiline
                        rows={3}
                        fullWidth
                        required
                    />
                    <TextField
                        label="Price"
                        type="number"
                        value={formData.price}
                        onChange={(e) => handleChange('price', Number(e.target.value))}
                        fullWidth
                        required
                    />
                    <FormControl fullWidth>
                        <InputLabel>Category</InputLabel>
                        <Select
                            value={formData.category}
                            label="Category"
                            onChange={(e) => handleChange('category', e.target.value)}
                        >
                            <MenuItem value="cleaning">Cleaning</MenuItem>
                            <MenuItem value="plumbing">Plumbing</MenuItem>
                            <MenuItem value="electrical">Electrical</MenuItem>
                            <MenuItem value="moving">Moving</MenuItem>
                            <MenuItem value="painting">Painting</MenuItem>
                        </Select>
                    </FormControl>
                </Box>
            </DialogContent>
            <DialogActions>
                <Button onClick={onClose}>Cancel</Button>
                <Button onClick={handleSave} variant="contained" color="primary">
                    Save
                </Button>
            </DialogActions>
        </Dialog>
    );
};

export default ServiceDialog;
