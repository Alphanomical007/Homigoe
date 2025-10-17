import React, { useState } from 'react';
import {
  Box,
  Button,
  Card,
  CardContent,
  CardHeader,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  TextField,
  Stack,
  Typography,
  Paper,
  Grid,
  Alert,
  CircularProgress,
} from '@mui/material';
import { Check as CheckIcon, AlertCircle as AlertIcon } from 'react-feather';

interface FormFieldProps {
  label: string;
  name: string;
  type?: 'text' | 'email' | 'password' | 'number' | 'textarea' | 'select' | 'date' | 'time';
  value: string | number;
  onChange: (value: string | number) => void;
  placeholder?: string;
  error?: boolean;
  helperText?: string;
  required?: boolean;
  disabled?: boolean;
  options?: Array<{ label: string; value: string | number }>;
  multiline?: boolean;
  rows?: number;
  size?: 'small' | 'medium';
}

/**
 * Enhanced form field component
 */
export const FormField: React.FC<FormFieldProps> = ({
  label,
  name,
  type = 'text',
  value,
  onChange,
  placeholder,
  error = false,
  helperText,
  required = false,
  disabled = false,
  options = [],
  multiline = false,
  rows = 3,
  size = 'small',
}) => {
  if (type === 'select') {
    return (
      <FormControl fullWidth size={size} error={error} disabled={disabled}>
        <InputLabel>{label}</InputLabel>
        <Select
          name={name}
          value={value}
          label={label}
          onChange={(e) => onChange(e.target.value)}
        >
          {options.map((option) => (
            <MenuItem key={option.value} value={option.value}>
              {option.label}
            </MenuItem>
          ))}
        </Select>
      </FormControl>
    );
  }

  return (
    <TextField
      fullWidth
      label={label}
      name={name}
      type={type}
      value={value}
      onChange={(e) => onChange(e.target.value)}
      placeholder={placeholder}
      error={error}
      helperText={helperText}
      required={required}
      disabled={disabled}
      multiline={multiline}
      rows={multiline ? rows : undefined}
      size={size}
    />
  );
};

interface FormConfig {
  [key: string]: FormFieldProps & { value: string | number };
}

interface EnhancedFormProps {
  fields: FormConfig;
  onSubmit: (values: Record<string, string | number>) => Promise<void>;
  submitButtonText?: string;
  loading?: boolean;
  error?: string;
  success?: boolean;
  onCancel?: () => void;
  gridCols?: number;
}

/**
 * Enhanced form component
 */
export const EnhancedForm: React.FC<EnhancedFormProps> = ({
  fields,
  onSubmit,
  submitButtonText = 'Submit',
  loading = false,
  error,
  success,
  onCancel,
  gridCols = 2,
}) => {
  const [formData, setFormData] = useState<Record<string, string | number>>(() => {
    const initial: Record<string, string | number> = {};
    Object.keys(fields).forEach((key) => {
      initial[key] = fields[key].value;
    });
    return initial;
  });
  const [submitting, setSubmitting] = useState(false);

  const handleChange = (fieldName: string, value: string | number) => {
    setFormData((prev) => ({ ...prev, [fieldName]: value }));
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await onSubmit(formData);
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <form onSubmit={handleSubmit}>
      <Stack spacing={3}>
        {error && (
          <Alert severity="error" icon={<AlertIcon size={20} />}>
            {error}
          </Alert>
        )}
        {success && (
          <Alert severity="success" icon={<CheckIcon size={20} />}>
            Operation completed successfully!
          </Alert>
        )}

        <Grid container spacing={2}>
          {Object.entries(fields).map(([key, field]) => (
            <Grid key={key} sx={{ width: { xs: '100%', sm: `${100 / gridCols}%` } }}>
              <FormField
                {...field}
                value={formData[key]}
                onChange={(value) => handleChange(key, value)}
              />
            </Grid>
          ))}
        </Grid>

        <Box sx={{ display: 'flex', gap: 2, justifyContent: 'flex-end' }}>
          {onCancel && (
            <Button onClick={onCancel} disabled={submitting || loading}>
              Cancel
            </Button>
          )}
          <Button
            type="submit"
            variant="contained"
            disabled={submitting || loading}
            startIcon={submitting || loading ? <CircularProgress size={20} /> : undefined}
          >
            {submitting || loading ? 'Processing...' : submitButtonText}
          </Button>
        </Box>
      </Stack>
    </form>
  );
};

interface FormModalProps {
  open: boolean;
  title: string;
  fields: FormConfig;
  onClose: () => void;
  onSubmit: (values: Record<string, string | number>) => Promise<void>;
  submitButtonText?: string;
  loading?: boolean;
  error?: string;
}

/**
 * Modal with built-in form
 */
export const FormModal: React.FC<FormModalProps> = ({
  open,
  title,
  fields,
  onClose,
  onSubmit,
  submitButtonText,
  loading,
  error,
}) => {
  return (
    <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
      <DialogTitle sx={{ fontWeight: 600 }}>{title}</DialogTitle>
      <DialogContent sx={{ pt: 2 }}>
        <EnhancedForm
          fields={fields}
          onSubmit={onSubmit}
          submitButtonText={submitButtonText}
          loading={loading}
          error={error}
          onCancel={onClose}
          gridCols={1}
        />
      </DialogContent>
    </Dialog>
  );
};

/**
 * Confirmation dialog
 */
export const ConfirmationDialog: React.FC<{
  open: boolean;
  title: string;
  message: string;
  onConfirm: () => void;
  onCancel: () => void;
  confirmText?: string;
  cancelText?: string;
  severity?: 'warning' | 'error' | 'info';
  loading?: boolean;
}> = ({
  open,
  title,
  message,
  onConfirm,
  onCancel,
  confirmText = 'Confirm',
  cancelText = 'Cancel',
  severity = 'warning',
  loading = false,
}) => {
  const getSeverityColor = () => {
    switch (severity) {
      case 'error':
        return '#dc2626';
      case 'warning':
        return '#f59e0b';
      case 'info':
        return '#2563eb';
      default:
        return '#2563eb';
    }
  };

  return (
    <Dialog open={open} onClose={onCancel} maxWidth="xs" fullWidth>
      <DialogContent sx={{ pt: 3 }}>
        <Box sx={{ display: 'flex', gap: 2, mb: 2 }}>
          <Box
            sx={{
              width: 48,
              height: 48,
              borderRadius: '50%',
              backgroundColor: getSeverityColor() + '20',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              color: getSeverityColor(),
              flexShrink: 0,
            }}
          >
            <AlertIcon size={24} />
          </Box>
          <Box>
            <Typography variant="h6" sx={{ fontWeight: 600, mb: 1 }}>
              {title}
            </Typography>
            <Typography variant="body2" color="textSecondary">
              {message}
            </Typography>
          </Box>
        </Box>
      </DialogContent>
      <DialogActions sx={{ p: 2 }}>
        <Button onClick={onCancel} disabled={loading}>
          {cancelText}
        </Button>
        <Button
          onClick={onConfirm}
          variant="contained"
          color={severity === 'error' ? 'error' : 'primary'}
          disabled={loading}
          startIcon={loading ? <CircularProgress size={20} /> : undefined}
        >
          {confirmText}
        </Button>
      </DialogActions>
    </Dialog>
  );
};

/**
 * Info card for displaying additional information
 */
export const InfoCard: React.FC<{
  title: string;
  items: Array<{ label: string; value: string | React.ReactNode }>;
  actionButton?: { label: string; onClick: () => void };
}> = ({ title, items, actionButton }) => {
  return (
    <Card>
      <CardHeader title={title} />
      <CardContent>
        <Stack spacing={2}>
          {items.map((item, idx) => (
            <Box
              key={idx}
              sx={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                paddingBottom: 1,
                borderBottom: idx < items.length - 1 ? '1px solid #e2e8f0' : 'none',
              }}
            >
              <Typography variant="body2" color="textSecondary">
                {item.label}
              </Typography>
              <Typography variant="body2" sx={{ fontWeight: 500 }}>
                {item.value}
              </Typography>
            </Box>
          ))}
          {actionButton && (
            <Button
              fullWidth
              variant="outlined"
              onClick={actionButton.onClick}
              sx={{ mt: 1 }}
            >
              {actionButton.label}
            </Button>
          )}
        </Stack>
      </CardContent>
    </Card>
  );
};
