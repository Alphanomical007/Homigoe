import React, { useState } from 'react';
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
  Stack,
  Chip,
  Paper,
  Typography,
  Checkbox,
  FormGroup,
  FormControlLabel,
  Slider,
  Card,
  CardContent,
} from '@mui/material';
import { Filter as FilterIcon, X as XIcon } from 'react-feather';

interface FilterOption {
  label: string;
  value: string;
}

interface FilterConfig {
  search?: string;
  status?: string;
  dateFrom?: Date;
  dateTo?: Date;
  serviceType?: string;
  rating?: number[];
  verified?: boolean;
}

interface AdvancedFilterProps {
  open: boolean;
  onClose: () => void;
  onApply: (filters: FilterConfig) => void;
  statusOptions?: FilterOption[];
  serviceOptions?: FilterOption[];
}

/**
 * Advanced filter modal with multiple filter options
 */
export const AdvancedFilterModal: React.FC<AdvancedFilterProps> = ({
  open,
  onClose,
  onApply,
  statusOptions = [
    { label: 'Active', value: 'active' },
    { label: 'Pending', value: 'pending' },
    { label: 'Completed', value: 'completed' },
    { label: 'Cancelled', value: 'cancelled' },
  ],
  serviceOptions = [],
}) => {
  const [filters, setFilters] = useState<FilterConfig>({
    search: '',
    status: '',
    dateFrom: undefined,
    dateTo: undefined,
    serviceType: '',
    rating: [0, 5],
    verified: false,
  });

  const handleFilterChange = (key: keyof FilterConfig, value: any) => {
    setFilters((prev) => ({ ...prev, [key]: value }));
  };

  const handleApply = () => {
    onApply(filters);
    onClose();
  };

  const handleReset = () => {
    setFilters({
      search: '',
      status: '',
      dateFrom: undefined,
      dateTo: undefined,
      serviceType: '',
      rating: [0, 5],
      verified: false,
    });
  };

  return (
    <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
      <DialogTitle>
        <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <FilterIcon size={20} />
            Advanced Filters
          </Box>
          <Button
            onClick={onClose}
            variant="text"
            size="small"
            sx={{ minWidth: 0, p: 0 }}
          >
            <XIcon size={20} />
          </Button>
        </Box>
      </DialogTitle>
      <DialogContent>
        <Stack spacing={3} sx={{ mt: 2 }}>
          {/* Search */}
          <TextField
            fullWidth
            label="Search"
            placeholder="Search by name, email, or ID"
            value={filters.search || ''}
            onChange={(e) => handleFilterChange('search', e.target.value)}
            size="small"
          />

          {/* Status Filter */}
          <FormControl fullWidth size="small">
            <InputLabel>Status</InputLabel>
            <Select
              value={filters.status || ''}
              label="Status"
              onChange={(e) => handleFilterChange('status', e.target.value)}
            >
              <MenuItem value="">All Statuses</MenuItem>
              {statusOptions.map((option) => (
                <MenuItem key={option.value} value={option.value}>
                  {option.label}
                </MenuItem>
              ))}
            </Select>
          </FormControl>

          {/* Service Type Filter */}
          {serviceOptions.length > 0 && (
            <FormControl fullWidth size="small">
              <InputLabel>Service Type</InputLabel>
              <Select
                value={filters.serviceType || ''}
                label="Service Type"
                onChange={(e) => handleFilterChange('serviceType', e.target.value)}
              >
                <MenuItem value="">All Services</MenuItem>
                {serviceOptions.map((option) => (
                  <MenuItem key={option.value} value={option.value}>
                    {option.label}
                  </MenuItem>
                ))}
              </Select>
            </FormControl>
          )}

          {/* Rating Range */}
          <FormControl>
            <Typography variant="body2" sx={{ mb: 1 }}>
              Rating Range
            </Typography>
            <Slider
              value={filters.rating || [0, 5]}
              onChange={(e, newValue) => handleFilterChange('rating', newValue)}
              min={0}
              max={5}
              step={0.5}
              marks
              valueLabelDisplay="auto"
              sx={{ width: '100%' }}
            />
            <Typography variant="caption" color="textSecondary">
              {filters.rating?.[0]} - {filters.rating?.[1]} stars
            </Typography>
          </FormControl>

          {/* Verification Status */}
          <FormGroup>
            <FormControlLabel
              control={
                <Checkbox
                  checked={filters.verified || false}
                  onChange={(e) => handleFilterChange('verified', e.target.checked)}
                />
              }
              label="Verified Only"
            />
          </FormGroup>
        </Stack>
      </DialogContent>
      <DialogActions>
        <Button onClick={handleReset} variant="text">
          Reset
        </Button>
        <Button onClick={onClose}>Cancel</Button>
        <Button onClick={handleApply} variant="contained">
          Apply Filters
        </Button>
      </DialogActions>
    </Dialog>
  );
};

interface QuickFilterChipsProps {
  filters: Array<{
    id: string;
    label: string;
    value: string;
    color?: 'primary' | 'secondary' | 'error' | 'success' | 'warning' | 'info';
  }>;
  selectedFilters: string[];
  onFilterToggle: (filterId: string) => void;
}

/**
 * Quick filter chips component
 */
export const QuickFilterChips: React.FC<QuickFilterChipsProps> = ({
  filters,
  selectedFilters,
  onFilterToggle,
}) => {
  return (
    <Paper
      sx={{
        p: 2,
        display: 'flex',
        gap: 1,
        flexWrap: 'wrap',
        backgroundColor: '#f8fafc',
        borderRadius: 2,
      }}
      elevation={0}
    >
      {filters.map((filter) => (
        <Chip
          key={filter.id}
          label={`${filter.label}: ${filter.value}`}
          onClick={() => onFilterToggle(filter.id)}
          color={filter.color || 'default'}
          variant={selectedFilters.includes(filter.id) ? 'filled' : 'outlined'}
          onDelete={selectedFilters.includes(filter.id) ? () => onFilterToggle(filter.id) : undefined}
        />
      ))}
    </Paper>
  );
};

interface SearchAndFilterBarProps {
  searchValue: string;
  onSearchChange: (value: string) => void;
  onFilterClick: () => void;
  placeholder?: string;
}

/**
 * Search and filter bar component
 */
export const SearchAndFilterBar: React.FC<SearchAndFilterBarProps> = ({
  searchValue,
  onSearchChange,
  onFilterClick,
  placeholder = 'Search...',
}) => {
  return (
    <Box
      sx={{
        display: 'flex',
        gap: 2,
        alignItems: 'center',
        mb: 3,
      }}
    >
      <TextField
        fullWidth
        placeholder={placeholder}
        value={searchValue}
        onChange={(e) => onSearchChange(e.target.value)}
        size="small"
        variant="outlined"
        sx={{
          '& .MuiOutlinedInput-root': {
            borderRadius: 2,
          },
        }}
      />
      <Button
        variant="outlined"
        startIcon={<FilterIcon size={18} />}
        onClick={onFilterClick}
        sx={{ whiteSpace: 'nowrap' }}
      >
        Filters
      </Button>
    </Box>
  );
};

/**
 * Stats overview with comparison
 */
export const StatsComparison: React.FC<{
  stats: Array<{
    label: string;
    current: number | string;
    previous?: number | string;
    unit?: string;
    trend?: 'up' | 'down';
  }>;
}> = ({ stats }) => {
  return (
    <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: 2 }}>
      {stats.map((stat, idx) => (
        <Card key={idx}>
          <CardContent>
            <Typography variant="body2" color="textSecondary" sx={{ mb: 1 }}>
              {stat.label}
            </Typography>
            <Box sx={{ display: 'flex', alignItems: 'baseline', gap: 1, mb: 1 }}>
              <Typography variant="h6" sx={{ fontWeight: 'bold' }}>
                {stat.current}
              </Typography>
              {stat.unit && <Typography variant="caption">{stat.unit}</Typography>}
            </Box>
            {stat.previous && (
              <Typography variant="caption" color="textSecondary">
                Previous: {stat.previous}
              </Typography>
            )}
          </CardContent>
        </Card>
      ))}
    </Box>
  );
};
