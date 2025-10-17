import React from 'react';
import { render } from '@testing-library/react';
import '@testing-library/jest-dom';
import { AdvancedTableComponent } from '../components/dashboard/AdvancedTableComponent';

// Mock data for tests
const mockTableData = [
  { id: '1', name: 'John Doe', email: 'john@example.com', status: 'active', date: '2025-10-20' },
  { id: '2', name: 'Jane Smith', email: 'jane@example.com', status: 'pending', date: '2025-10-21' },
  { id: '3', name: 'Bob Johnson', email: 'bob@example.com', status: 'inactive', date: '2025-10-22' },
];

const mockColumns = [
  { id: 'id', label: 'ID', sortable: true },
  { id: 'name', label: 'Name', sortable: true, searchable: true },
  { id: 'email', label: 'Email', searchable: true },
  { id: 'status', label: 'Status', filterable: true },
  { id: 'date', label: 'Date', sortable: true },
];

describe('AdvancedTableComponent', () => {
  it('renders without crashing', () => {
    const { container } = render(
      <AdvancedTableComponent
        title="Test Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
      />
    );
    expect(container).toBeInTheDocument();
  });

  it('displays table title', () => {
    const { getByText } = render(
      <AdvancedTableComponent
        title="Test Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
      />
    );
    expect(getByText('Test Table')).toBeInTheDocument();
  });

  it('renders table with data rows', () => {
    const { getByText } = render(
      <AdvancedTableComponent
        title="Test Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
      />
    );
    expect(getByText('John Doe')).toBeInTheDocument();
    expect(getByText('jane@example.com')).toBeInTheDocument();
  });

  it('displays empty state when no data provided', () => {
    const { getByText } = render(
      <AdvancedTableComponent
        title="Empty Table"
        columns={mockColumns}
        rows={[]}
        rowKey="id"
      />
    );
    expect(getByText(/empty|no data/i)).toBeInTheDocument();
  });

  it('renders pagination when pagination prop is true', () => {
    const { container } = render(
      <AdvancedTableComponent
        title="Paginated Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
        pagination
      />
    );
    expect(container.querySelector('[class*="pagination"]')).toBeInTheDocument();
  });

  it('handles loading state correctly', () => {
    const { container } = render(
      <AdvancedTableComponent
        title="Loading Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
        loading={true}
      />
    );
    expect(container.querySelector('[role="progressbar"]')).toBeInTheDocument();
  });

  it('renders export button when exportable is true', () => {
    const { getByRole } = render(
      <AdvancedTableComponent
        title="Exportable Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
        exportable
      />
    );
    const exportButton = getByRole('button', { name: /export/i });
    expect(exportButton).toBeInTheDocument();
  });

  it('renders column headers correctly', () => {
    const { getByText } = render(
      <AdvancedTableComponent
        title="Table with Headers"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
      />
    );
    mockColumns.forEach(col => {
      expect(getByText(col.label)).toBeInTheDocument();
    });
  });

  it('applies correct styling to sortable columns', () => {
    const { getByText } = render(
      <AdvancedTableComponent
        title="Sortable Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
      />
    );
    const nameHeader = getByText('Name');
    expect(nameHeader).toHaveClass('sortable');
  });

  it('renders action buttons for rows', () => {
    const mockActions = [
      { id: 'edit', label: 'Edit', icon: '✏️', onClick: () => {} },
    ];
    const { getAllByRole } = render(
      <AdvancedTableComponent
        title="Table with Actions"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
        actions={mockActions}
      />
    );
    const actionButtons = getAllByRole('button', { name: /actions?/i });
    expect(actionButtons.length).toBeGreaterThan(0);
  });

  it('handles searchable columns properly', () => {
    const { getByPlaceholderText } = render(
      <AdvancedTableComponent
        title="Searchable Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
        searchable
      />
    );
    const searchInput = getByPlaceholderText(/search/i);
    expect(searchInput).toBeInTheDocument();
  });

  it('handles filterable columns properly', () => {
    const { getByRole } = render(
      <AdvancedTableComponent
        title="Filterable Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
        filterable
      />
    );
    const filterButtons = getByRole('button', { name: /filter/i });
    expect(filterButtons).toBeInTheDocument();
  });

  it('renders selection checkboxes when selectable', () => {
    const { getAllByRole } = render(
      <AdvancedTableComponent
        title="Selectable Table"
        columns={mockColumns}
        rows={mockTableData}
        rowKey="id"
        selectable
      />
    );
    const checkboxes = getAllByRole('checkbox');
    expect(checkboxes.length).toBeGreaterThan(0);
  });
});
