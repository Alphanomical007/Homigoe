# Dashboard Components Integration Guide

## Quick Start

### Import All Components
```tsx
import {
  // Dashboard Metrics
  EnhancedMetricCard,
  ServiceStatusOverview,
  ActivityTimeline,
  TopProvidersCard,
  BookingStatsCard,
  RevenueSummaryCard,
  // Advanced Charts
  RevenueTrendChart,
  CustomBarChart,
  ComparisonChart,
  DistributionChart,
  PerformanceMetrics,
  // Filters & Modals
  AdvancedFilterModal,
  QuickFilterChips,
  SearchAndFilterBar,
  StatsComparison,
  // Tables
  EnhancedTable,
  StatusCell,
  UserCell,
  RatingCell,
  PercentageCell,
  // Forms
  FormField,
  EnhancedForm,
  FormModal,
  ConfirmationDialog,
  InfoCard,
} from '@/components/dashboard';
```

---

## Use Cases & Examples

### 1. Dashboard Overview Page

```tsx
'use client';

import React, { useState, useEffect } from 'react';
import { Box, Grid } from '@mui/material';
import DashboardLayout from '@/components/layout/DashboardLayout';
import {
  EnhancedMetricCard,
  RevenueTrendChart,
  BookingStatsCard,
  ActivityTimeline,
} from '@/components/dashboard';

export default function EnhancedDashboardPage() {
  const [stats, setStats] = useState(null);

  // Revenue trend data
  const revenueData = [
    { name: 'Week 1', value: 12000 },
    { name: 'Week 2', value: 15000 },
    { name: 'Week 3', value: 18000 },
    { name: 'Week 4', value: 22000 },
  ];

  // Activity data
  const activities = [
    {
      timestamp: new Date(),
      action: 'New booking received',
      user: 'John Doe',
      status: 'success' as const,
    },
    {
      timestamp: new Date(Date.now() - 3600000),
      action: 'Provider verified',
      user: 'Admin',
      status: 'success' as const,
    },
  ];

  return (
    <DashboardLayout>
      <Grid container spacing={3}>
        {/* Metrics Row */}
        <Grid item xs={12} sm={6} md={3}>
          <EnhancedMetricCard
            title="Total Revenue"
            value="₹45,200"
            icon={<DollarSign />}
            trend="up"
            trendValue={12.5}
          />
        </Grid>

        {/* Revenue Chart */}
        <Grid item xs={12} md={8}>
          <RevenueTrendChart
            title="Revenue Trend"
            data={revenueData}
            trend="up"
            trendValue={15}
          />
        </Grid>

        {/* Activity Timeline */}
        <Grid item xs={12} md={4}>
          <ActivityTimeline activities={activities} />
        </Grid>
      </Grid>
    </DashboardLayout>
  );
}
```

---

### 2. Bookings Management Page

```tsx
'use client';

import React, { useState } from 'react';
import { Box } from '@mui/material';
import {
  EnhancedTable,
  StatusCell,
  UserCell,
  SearchAndFilterBar,
  AdvancedFilterModal,
} from '@/components/dashboard';

interface Booking {
  id: string;
  customerName: string;
  customerEmail: string;
  service: string;
  status: 'pending' | 'active' | 'completed' | 'cancelled';
  amount: number;
  date: string;
}

export default function BookingsManagementPage() {
  const [searchQuery, setSearchQuery] = useState('');
  const [filterOpen, setFilterOpen] = useState(false);
  const [filteredBookings, setFilteredBookings] = useState<Booking[]>([]);

  const bookingsData: Booking[] = [
    {
      id: '1',
      customerName: 'Alice Johnson',
      customerEmail: 'alice@example.com',
      service: 'Home Cleaning',
      status: 'active',
      amount: 500,
      date: '2025-01-10',
    },
    // ... more bookings
  ];

  const columns = [
    { id: 'id', label: 'Booking ID', width: 100 },
    {
      id: 'customerName',
      label: 'Customer',
      width: 200,
      format: (value: string, row: Booking) => (
        <UserCell name={value} email={row.customerEmail} />
      ),
    },
    { id: 'service', label: 'Service', width: 150 },
    {
      id: 'status',
      label: 'Status',
      format: (value: string) => <StatusCell status={value as any} />,
    },
    { id: 'amount', label: 'Amount', format: (v: number) => `₹${v}` },
  ];

  return (
    <Box>
      <SearchAndFilterBar
        searchValue={searchQuery}
        onSearchChange={setSearchQuery}
        onFilterClick={() => setFilterOpen(true)}
        placeholder="Search by booking ID or customer..."
      />

      <EnhancedTable
        title="Bookings"
        columns={columns}
        rows={filteredBookings || bookingsData}
        actions={[
          {
            id: 'view',
            label: 'View Details',
            icon: <Eye />,
            onClick: (row) => console.log('View', row),
          },
          {
            id: 'edit',
            label: 'Edit',
            icon: <Edit />,
            onClick: (row) => console.log('Edit', row),
          },
        ]}
        pagination
      />

      <AdvancedFilterModal
        open={filterOpen}
        onClose={() => setFilterOpen(false)}
        onApply={(filters) => {
          console.log('Filters applied:', filters);
          setFilterOpen(false);
        }}
        statusOptions={[
          { label: 'Pending', value: 'pending' },
          { label: 'Active', value: 'active' },
          { label: 'Completed', value: 'completed' },
          { label: 'Cancelled', value: 'cancelled' },
        ]}
      />
    </Box>
  );
}
```

---

### 3. Provider Analytics

```tsx
'use client';

import React from 'react';
import { Grid, Box } from '@mui/material';
import {
  CustomBarChart,
  ComparisonChart,
  PerformanceMetrics,
  TopProvidersCard,
} from '@/components/dashboard';

export default function ProviderAnalyticsPage() {
  // Service completion data
  const serviceCompletionData = [
    { name: 'Plumbing', value: 245 },
    { name: 'Electrical', value: 189 },
    { name: 'Carpentry', value: 156 },
    { name: 'Painting', value: 134 },
    { name: 'Cleaning', value: 198 },
  ];

  // Monthly comparison data
  const comparisonData = [
    { name: 'Jan', 'Provider Earnings': 45000, 'Platform Revenue': 15000 },
    { name: 'Feb', 'Provider Earnings': 52000, 'Platform Revenue': 18000 },
    { name: 'Mar', 'Provider Earnings': 61000, 'Platform Revenue': 21000 },
  ];

  // Performance metrics
  const metrics = [
    { label: 'Active Providers', value: 234, unit: '', trend: 'up' as const },
    { label: 'Avg Rating', value: '4.8', unit: '★', trend: 'up' as const },
    { label: 'Completion Rate', value: '98.5', unit: '%', trend: 'up' as const },
    { label: 'Avg Response Time', value: '2.3', unit: 'min', trend: 'down' as const },
  ];

  // Top providers
  const topProviders = [
    {
      providerId: '1',
      name: 'Mike Johnson',
      rating: 4.9,
      completedJobs: 450,
      earnings: 125000,
      trend: 'up' as const,
    },
    // ... more providers
  ];

  return (
    <Box>
      <PerformanceMetrics title="Provider Metrics" metrics={metrics} />

      <Grid container spacing={3} sx={{ mt: 1 }}>
        <Grid item xs={12} md={6}>
          <CustomBarChart
            title="Service Completion"
            description="Completed jobs by service type"
            data={serviceCompletionData}
            dataKey="value"
            color="#8b5cf6"
          />
        </Grid>

        <Grid item xs={12} md={6}>
          <ComparisonChart
            title="Revenue Comparison"
            description="Provider vs Platform Revenue"
            data={comparisonData}
            dataKeys={[
              { key: 'Provider Earnings', color: '#10b981', name: 'Provider' },
              { key: 'Platform Revenue', color: '#2563eb', name: 'Platform' },
            ]}
          />
        </Grid>

        <Grid item xs={12}>
          <TopProvidersCard providers={topProviders} />
        </Grid>
      </Grid>
    </Box>
  );
}
```

---

### 4. User Management with Forms

```tsx
'use client';

import React, { useState } from 'react';
import { Box, Button } from '@mui/material';
import {
  EnhancedTable,
  UserCell,
  FormModal,
  ConfirmationDialog,
  type Column,
} from '@/components/dashboard';

export default function UsersManagementPage() {
  const [formOpen, setFormOpen] = useState(false);
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [selectedUser, setSelectedUser] = useState<any>(null);

  const users = [
    { id: '1', name: 'John Doe', email: 'john@example.com', status: 'active' },
    // ... more users
  ];

  const formFields = {
    name: {
      label: 'Full Name',
      name: 'name',
      type: 'text' as const,
      value: '',
      onChange: () => {},
      required: true,
    },
    email: {
      label: 'Email',
      name: 'email',
      type: 'email' as const,
      value: '',
      onChange: () => {},
      required: true,
    },
    role: {
      label: 'Role',
      name: 'role',
      type: 'select' as const,
      value: '',
      onChange: () => {},
      options: [
        { label: 'Admin', value: 'admin' },
        { label: 'Manager', value: 'manager' },
        { label: 'User', value: 'user' },
      ],
    },
  };

  const columns: Column[] = [
    { id: 'name', label: 'Name', width: 200 },
    { id: 'email', label: 'Email', width: 250 },
    {
      id: 'status',
      label: 'Status',
      format: (v) => <StatusCell status={v} />,
    },
  ];

  const handleDeleteUser = () => {
    console.log('Deleting user:', selectedUser);
    setConfirmOpen(false);
  };

  return (
    <Box>
      <Button
        variant="contained"
        onClick={() => setFormOpen(true)}
        sx={{ mb: 2 }}
      >
        Add New User
      </Button>

      <EnhancedTable
        title="Users"
        columns={columns}
        rows={users}
        actions={[
          {
            id: 'edit',
            label: 'Edit',
            icon: <Edit />,
            onClick: (row) => {
              setSelectedUser(row);
              setFormOpen(true);
            },
          },
          {
            id: 'delete',
            label: 'Delete',
            icon: <Trash />,
            onClick: (row) => {
              setSelectedUser(row);
              setConfirmOpen(true);
            },
          },
        ]}
      />

      <FormModal
        open={formOpen}
        title={selectedUser ? 'Edit User' : 'Create New User'}
        fields={formFields}
        onClose={() => {
          setFormOpen(false);
          setSelectedUser(null);
        }}
        onSubmit={async (values) => {
          console.log('Submit form:', values);
          // Make API call
          setFormOpen(false);
        }}
      />

      <ConfirmationDialog
        open={confirmOpen}
        title="Delete User"
        message="Are you sure you want to delete this user? This action cannot be undone."
        severity="error"
        onConfirm={handleDeleteUser}
        onCancel={() => setConfirmOpen(false)}
        confirmText="Delete"
      />
    </Box>
  );
}
```

---

## Integration Steps

1. **Import Components**
   ```tsx
   import { EnhancedTable, FormModal, ... } from '@/components/dashboard';
   ```

2. **Prepare Data**
   - Format data according to component props
   - Define columns for tables
   - Create form fields configuration

3. **Add Event Handlers**
   - onSubmit for forms
   - onClick for actions
   - onChange for filters/search

4. **Connect to APIs**
   - Replace mock data with API calls
   - Handle loading/error states
   - Update component state on success

5. **Test & Deploy**
   - Run npm build to verify
   - Test all interactions
   - Deploy to production

---

## Common Patterns

### Loading State
```tsx
<EnhancedTable
  rows={data}
  loading={isLoading}
  emptyMessage="No data available"
/>
```

### Error Handling
```tsx
<EnhancedForm
  fields={fields}
  error={errorMessage}
  onSubmit={async (values) => {
    try {
      await submitForm(values);
    } catch (error) {
      // Error is passed to form as error prop
      throw error;
    }
  }}
/>
```

### Pagination
```tsx
<EnhancedTable
  rows={items}
  pagination
  rowsPerPageOptions={[5, 10, 25, 50]}
/>
```

### Custom Formatting
```tsx
const columns: Column[] = [
  {
    id: 'amount',
    label: 'Amount',
    format: (value) => `₹${Number(value).toLocaleString()}`,
  },
  {
    id: 'date',
    label: 'Date',
    format: (value) => new Date(value).toLocaleDateString(),
  },
];
```

---

## Performance Tips

1. **Memoize Components**
   ```tsx
   const MemoizedTable = React.memo(EnhancedTable);
   ```

2. **Use useMemo for Data**
   ```tsx
   const filteredRows = useMemo(() => {
     return rows.filter(r => r.status === filter);
   }, [rows, filter]);
   ```

3. **Lazy Load Tables**
   ```tsx
   const [page, setPage] = useState(0);
   const pageData = useMemo(() => {
     return rows.slice(page * 10, (page + 1) * 10);
   }, [rows, page]);
   ```

---

## Troubleshooting

### Charts Not Rendering
- Ensure data is in correct format
- Check height is specified
- Verify ResponsiveContainer has proper dimensions

### Form Validation Not Working
- Ensure error prop is set correctly
- Check helperText is displayed
- Verify onChange updates state

### Table Actions Menu Not Showing
- Ensure actions array is not empty
- Check onClick handler is defined
- Verify row has id property

---

## Best Practices

✅ Always provide title/label for accessibility
✅ Use semantic HTML and ARIA attributes
✅ Handle loading and error states
✅ Debounce search inputs
✅ Validate form data before submission
✅ Use TypeScript for type safety
✅ Test components with different data sizes

---

**Last Updated:** October 18, 2025
