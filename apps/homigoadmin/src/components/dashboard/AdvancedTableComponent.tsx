import React, { useState, useMemo } from 'react';
import {
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Paper,
  Checkbox,
  Box,
  Button,
  Menu,
  MenuItem,
  TextField,
  TablePagination,
  Chip,
  IconButton,
  Tooltip,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
} from '@mui/material';
import {
  MoreVertical,
  Download,
  Eye,
  Trash2,
  Edit,
  ChevronUp,
  ChevronDown,
  ArrowDown,
} from 'react-feather';
import { motion, AnimatePresence } from 'framer-motion';
import { itemVariants } from '@/lib/animations';
import { exportTableToCSV, exportTableToJSON } from '@/lib/export';

type SortOrder = 'asc' | 'desc' | null;

interface Column<T> {
  id: keyof T;
  label: string;
  sortable?: boolean;
  filterable?: boolean;
  width?: string;
  format?: (value: any, row: T) => React.ReactNode;
  searchable?: boolean;
}

interface Action<T> {
  id: string;
  label: string;
  icon: React.ReactNode;
  onClick: (row: T) => void;
  color?: 'default' | 'inherit' | 'primary' | 'secondary' | 'error' | 'warning' | 'info' | 'success';
  confirm?: boolean;
  confirmMessage?: string;
}

interface AdvancedTableProps<T extends Record<string, any>> {
  title?: string;
  columns: Column<T>[];
  rows: T[];
  actions?: Action<T>[];
  loading?: boolean;
  rowKey: keyof T;
  onSelectionChange?: (selected: T[]) => void;
  pagination?: boolean;
  pageSize?: number;
  searchable?: boolean;
  filterable?: boolean;
  exportable?: boolean;
  stripedRows?: boolean;
  hoverEffect?: boolean;
  onRowClick?: (row: T) => void;
  hideColumns?: (keyof T)[];
}

export function AdvancedTableComponent<T extends Record<string, any>>({
  title,
  columns,
  rows,
  actions,
  loading = false,
  rowKey,
  onSelectionChange,
  pagination = true,
  pageSize: initialPageSize = 10,
  searchable = true,
  filterable = true,
  exportable = true,
  stripedRows = true,
  hoverEffect = true,
  onRowClick,
  hideColumns = [],
}: AdvancedTableProps<T>) {
  const [selected, setSelected] = useState<Set<any>>(new Set());
  const [page, setPage] = useState(0);
  const [pageSize, setPageSize] = useState(initialPageSize);
  const [sortBy, setSortBy] = useState<keyof T | null>(null);
  const [sortOrder, setSortOrder] = useState<SortOrder>(null);
  const [searchQuery, setSearchQuery] = useState('');
  const [filters, setFilters] = useState<Record<string, string>>({});
  const [menuAnchor, setMenuAnchor] = useState<{ [key: string]: HTMLElement | null }>({});
  const [confirmDialog, setConfirmDialog] = useState<{ open: boolean; action: Action<T> | null; row: T | null }>({
    open: false,
    action: null,
    row: null,
  });

  // Filter rows
  const filteredRows = useMemo(() => {
    return rows.filter((row) => {
      // Search filter
      if (searchQuery) {
        const searchLower = searchQuery.toLowerCase();
        const matches = columns
          .filter((col) => col.searchable !== false)
          .some((col) => {
            const value = String(row[col.id]).toLowerCase();
            return value.includes(searchLower);
          });
        if (!matches) return false;
      }

      // Column filters
      for (const [colId, filterValue] of Object.entries(filters)) {
        if (filterValue && row[colId as keyof T] !== filterValue) {
          return false;
        }
      }

      return true;
    });
  }, [rows, searchQuery, filters, columns]);

  // Sort rows
  const sortedRows = useMemo(() => {
    if (!sortBy || !sortOrder) return filteredRows;

    return [...filteredRows].sort((a, b) => {
      const aVal = a[sortBy];
      const bVal = b[sortBy];

      if (aVal === bVal) return 0;
      if (aVal === null || aVal === undefined) return 1;
      if (bVal === null || bVal === undefined) return -1;

      const comparison = aVal < bVal ? -1 : 1;
      return sortOrder === 'asc' ? comparison : -comparison;
    });
  }, [filteredRows, sortBy, sortOrder]);

  // Paginate rows
  const paginatedRows = pagination
    ? sortedRows.slice(page * pageSize, (page + 1) * pageSize)
    : sortedRows;

  const visibleColumns = columns.filter((col) => !hideColumns.includes(col.id));

  const handleSelectAll = (checked: boolean) => {
    if (checked) {
      const allKeys = new Set(paginatedRows.map((row) => row[rowKey]));
      setSelected(allKeys);
      onSelectionChange?.(paginatedRows);
    } else {
      setSelected(new Set());
      onSelectionChange?.([]);
    }
  };

  const handleSelectRow = (row: T, checked: boolean) => {
    const newSelected = new Set(selected);
    const key = row[rowKey];

    if (checked) {
      newSelected.add(key);
    } else {
      newSelected.delete(key);
    }

    setSelected(newSelected);

    const selectedRows = rows.filter((r) => newSelected.has(r[rowKey]));
    onSelectionChange?.(selectedRows);
  };

  const handleSort = (column: Column<T>) => {
    if (!column.sortable) return;

    if (sortBy === column.id) {
      setSortOrder(sortOrder === 'asc' ? 'desc' : sortOrder === 'desc' ? null : 'asc');
      if (sortOrder === 'desc') {
        setSortBy(null);
      }
    } else {
      setSortBy(column.id);
      setSortOrder('asc');
    }
  };

  const handleExport = (format: 'csv' | 'json') => {
    const exportColumns = visibleColumns.map((col) => col.id);
    if (format === 'csv') {
      exportTableToCSV(sortedRows, exportColumns, title || 'table-export');
    } else {
      exportTableToJSON(sortedRows, title || 'table-export');
    }
  };

  const handleActionClick = (action: Action<T>, row: T) => {
    if (action.confirm) {
      setConfirmDialog({ open: true, action, row });
    } else {
      action.onClick(row);
    }
  };

  const handleConfirmAction = () => {
    if (confirmDialog.action && confirmDialog.row) {
      confirmDialog.action.onClick(confirmDialog.row);
      setConfirmDialog({ open: false, action: null, row: null });
    }
  };

  return (
    <Box>
      {/* Toolbar */}
      <Box sx={{ mb: 2, display: 'flex', gap: 2, flexWrap: 'wrap' }}>
        {title && <Box sx={{ fontSize: '1.5rem', fontWeight: 600, flex: 1 }}>{title}</Box>}

        {searchable && (
          <TextField
            size="small"
            placeholder="Search..."
            value={searchQuery}
            onChange={(e) => {
              setSearchQuery(e.target.value);
              setPage(0);
            }}
            sx={{ minWidth: 200 }}
          />
        )}

        {exportable && (
          <Box sx={{ display: 'flex', gap: 1 }}>
            <Tooltip title="Export as CSV">
              <Button
                size="small"
                variant="outlined"
                startIcon={<Download size={16} />}
                onClick={() => handleExport('csv')}
              >
                CSV
              </Button>
            </Tooltip>
            <Tooltip title="Export as JSON">
              <Button
                size="small"
                variant="outlined"
                startIcon={<Download size={16} />}
                onClick={() => handleExport('json')}
              >
                JSON
              </Button>
            </Tooltip>
          </Box>
        )}
      </Box>

      {/* Filters */}
      {filterable && (
        <Box sx={{ mb: 2, display: 'flex', gap: 1, flexWrap: 'wrap' }}>
          {visibleColumns
            .filter((col) => col.filterable)
            .map((col) => (
              <TextField
                key={String(col.id)}
                size="small"
                label={`Filter ${col.label}`}
                value={filters[String(col.id)] || ''}
                onChange={(e) => {
                  setFilters((prev) => ({ ...prev, [String(col.id)]: e.target.value }));
                  setPage(0);
                }}
              />
            ))}
        </Box>
      )}

      {/* Table */}
      <TableContainer component={Paper}>
        <Table>
          <TableHead>
            <TableRow sx={{ backgroundColor: '#f8fafc' }}>
              {actions && (
                <TableCell sx={{ width: 48 }}>
                  <Checkbox
                    indeterminate={selected.size > 0 && selected.size < paginatedRows.length}
                    checked={paginatedRows.length > 0 && selected.size === paginatedRows.length}
                    onChange={(e) => handleSelectAll(e.target.checked)}
                  />
                </TableCell>
              )}

              {visibleColumns.map((col) => (
                <TableCell
                  key={String(col.id)}
                  sx={{
                    fontWeight: 600,
                    width: col.width,
                    cursor: col.sortable ? 'pointer' : 'default',
                    userSelect: 'none',
                    '&:hover': col.sortable ? { backgroundColor: '#f1f5f9' } : {},
                  }}
                  onClick={() => handleSort(col)}
                >
                      <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    {col.label}
                    {col.sortable && (
                      <Box sx={{ display: 'flex', alignItems: 'center' }}>
                        {sortBy === col.id && sortOrder === 'asc' && <ChevronUp size={16} />}
                        {sortBy === col.id && sortOrder === 'desc' && <ChevronDown size={16} />}
                        {sortBy !== col.id && <ArrowDown size={14} opacity={0.5} />}
                      </Box>
                    )}
                  </Box>
                </TableCell>
              ))}

              {actions && <TableCell sx={{ width: 48 }}>Actions</TableCell>}
            </TableRow>
          </TableHead>

          <TableBody>
            <AnimatePresence>
              {paginatedRows.map((row, index) => (
                <TableRow
                  key={String(row[rowKey])}
                  onClick={() => onRowClick?.(row)}
                  sx={{
                    backgroundColor: stripedRows && index % 2 === 1 ? '#f8fafc' : undefined,
                    cursor: onRowClick ? 'pointer' : 'default',
                    transition: 'background-color 0.2s',
                    '&:hover': hoverEffect
                      ? {
                          backgroundColor: '#f1f5f9',
                        }
                      : {},
                  }}
                >
                  {actions && (
                    <TableCell>
                      <Checkbox
                        checked={selected.has(row[rowKey])}
                        onChange={(e) => handleSelectRow(row, e.target.checked)}
                        onClick={(e) => e.stopPropagation()}
                      />
                    </TableCell>
                  )}

                  {visibleColumns.map((col) => (
                    <TableCell key={String(col.id)} sx={{ py: 2 }}>
                      {col.format ? col.format(row[col.id], row) : String(row[col.id] || '-')}
                    </TableCell>
                  ))}

                  {actions && (
                    <TableCell>
                      <IconButton
                        size="small"
                        onClick={(e) => {
                          e.stopPropagation();
                          setMenuAnchor((prev) => ({ ...prev, [String(row[rowKey])]: e.currentTarget }));
                        }}
                      >
                        <MoreVertical size={16} />
                      </IconButton>

                      <Menu
                        anchorEl={menuAnchor[String(row[rowKey])]}
                        open={Boolean(menuAnchor[String(row[rowKey])])}
                        onClose={() => setMenuAnchor((prev) => ({ ...prev, [String(row[rowKey])]: null }))}
                      >
                        {actions.map((action) => (
                          <MenuItem
                            key={action.id}
                            onClick={() => {
                              handleActionClick(action, row);
                              setMenuAnchor((prev) => ({ ...prev, [String(row[rowKey])]: null }));
                            }}
                          >
                            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                              {action.icon}
                              {action.label}
                            </Box>
                          </MenuItem>
                        ))}
                      </Menu>
                    </TableCell>
                  )}
                </TableRow>
              ))}
            </AnimatePresence>
          </TableBody>
        </Table>
      </TableContainer>

      {/* Pagination */}
      {pagination && (
        <TablePagination
          rowsPerPageOptions={[5, 10, 25, 50]}
          component="div"
          count={sortedRows.length}
          rowsPerPage={pageSize}
          page={page}
          onPageChange={(_, newPage) => setPage(newPage)}
          onRowsPerPageChange={(e) => {
            setPageSize(parseInt(e.target.value, 10));
            setPage(0);
          }}
        />
      )}

      {/* Confirm Dialog */}
      <Dialog open={confirmDialog.open} onClose={() => setConfirmDialog({ open: false, action: null, row: null })}>
        <DialogTitle>Confirm Action</DialogTitle>
        <DialogContent>
          {confirmDialog.action?.confirmMessage || 'Are you sure you want to proceed?'}
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setConfirmDialog({ open: false, action: null, row: null })}>Cancel</Button>
          <Button onClick={handleConfirmAction} variant="contained" color="error">
            Confirm
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
}
