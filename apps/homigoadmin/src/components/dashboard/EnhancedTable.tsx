import React, { useState } from 'react';
import {
  Card,
  CardContent,
  Box,
  Typography,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  TablePagination,
  Paper,
  Chip,
  IconButton,
  Menu,
  MenuItem,
  Avatar,
  Rating,
  Badge,
  Skeleton,
} from '@mui/material';
import {
  Edit as EditIcon,
  Trash2 as DeleteIcon,
  Eye as EyeIcon,
  Check as CheckIcon,
  X as XIcon,
  MoreVertical as MoreVertIcon,
} from 'react-feather';

interface Column {
  id: string;
  label: string;
  width?: number | string;
  align?: 'left' | 'right' | 'center';
  format?: (value: any) => React.ReactNode;
}

interface TableAction {
  id: string;
  label: string;
  icon: React.ReactNode;
  onClick: (row: any) => void;
  color?: 'inherit' | 'default' | 'primary' | 'secondary' | 'error' | 'warning' | 'info' | 'success';
}

interface EnhancedTableProps {
  title?: string;
  subtitle?: string;
  columns: Column[];
  rows: any[];
  actions?: TableAction[];
  loading?: boolean;
  pagination?: boolean;
  rowsPerPageOptions?: number[];
  onRowClick?: (row: any) => void;
  emptyMessage?: string;
}

/**
 * Enhanced data table component
 */
export const EnhancedTable: React.FC<EnhancedTableProps> = ({
  title,
  subtitle,
  columns,
  rows,
  actions = [],
  loading = false,
  pagination = true,
  rowsPerPageOptions = [5, 10, 25, 50],
  onRowClick,
  emptyMessage = 'No data available',
}) => {
  const [page, setPage] = useState(0);
  const [rowsPerPage, setRowsPerPage] = useState(rowsPerPageOptions[0]);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [selectedRowId, setSelectedRowId] = useState<string | null>(null);

  const handleChangePage = (_event: unknown, newPage: number) => {
    setPage(newPage);
  };

  const handleChangeRowsPerPage = (event: React.ChangeEvent<HTMLInputElement>) => {
    setRowsPerPage(parseInt(event.target.value, 10));
    setPage(0);
  };

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>, rowId: string) => {
    event.stopPropagation();
    setAnchorEl(event.currentTarget);
    setSelectedRowId(rowId);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
    setSelectedRowId(null);
  };

  const handleActionClick = (action: TableAction) => {
    const row = rows.find((r) => r.id === selectedRowId);
    if (row) {
      action.onClick(row);
    }
    handleMenuClose();
  };

  const displayedRows = pagination
    ? rows.slice(page * rowsPerPage, page * rowsPerPage + rowsPerPage)
    : rows;

  return (
    <Card>
      {title && (
        <Box sx={{ p: 3, borderBottom: '1px solid #e2e8f0' }}>
          <Typography variant="h6" sx={{ fontWeight: 600, mb: subtitle ? 0.5 : 0 }}>
            {title}
          </Typography>
          {subtitle && (
            <Typography variant="body2" color="textSecondary">
              {subtitle}
            </Typography>
          )}
        </Box>
      )}
      <CardContent sx={{ p: 0 }}>
        <TableContainer>
          <Table>
            <TableHead>
              <TableRow sx={{ backgroundColor: '#f8fafc', borderBottom: '2px solid #e2e8f0' }}>
                {columns.map((column) => (
                  <TableCell
                    key={column.id}
                    align={column.align || 'left'}
                    sx={{
                      width: column.width,
                      fontWeight: 600,
                      color: '#475569',
                      padding: '12px 16px',
                    }}
                  >
                    {column.label}
                  </TableCell>
                ))}
                {actions.length > 0 && (
                  <TableCell align="center" sx={{ fontWeight: 600, color: '#475569' }}>
                    Actions
                  </TableCell>
                )}
              </TableRow>
            </TableHead>
            <TableBody>
              {loading ? (
                Array.from(new Array(3)).map((_, idx) => (
                  <TableRow key={idx}>
                    {columns.map((column) => (
                      <TableCell key={column.id} sx={{ padding: '12px 16px' }}>
                        <Skeleton variant="text" />
                      </TableCell>
                    ))}
                  </TableRow>
                ))
              ) : displayedRows.length === 0 ? (
                <TableRow>
                  <TableCell
                    colSpan={columns.length + (actions.length > 0 ? 1 : 0)}
                    align="center"
                    sx={{ padding: '40px 16px', color: '#94a3b8' }}
                  >
                    {emptyMessage}
                  </TableCell>
                </TableRow>
              ) : (
                displayedRows.map((row, rowIdx) => (
                  <TableRow
                    key={row.id || rowIdx}
                    onClick={() => onRowClick?.(row)}
                    sx={{
                      borderBottom: '1px solid #e2e8f0',
                      cursor: onRowClick ? 'pointer' : 'default',
                      '&:hover': {
                        backgroundColor: onRowClick ? '#f8fafc' : 'inherit',
                      },
                      transition: 'background-color 0.2s ease',
                    }}
                  >
                    {columns.map((column) => (
                      <TableCell
                        key={column.id}
                        align={column.align || 'left'}
                        sx={{ padding: '12px 16px' }}
                      >
                        {column.format
                          ? column.format(row[column.id])
                          : row[column.id]}
                      </TableCell>
                    ))}
                    {actions.length > 0 && (
                      <TableCell align="center">
                        <IconButton
                          size="small"
                          onClick={(e) =>
                            handleMenuOpen(e, row.id || rowIdx.toString())
                          }
                        >
                          <MoreVertIcon size={18} />
                        </IconButton>
                        <Menu
                          anchorEl={anchorEl}
                          open={selectedRowId === (row.id || rowIdx.toString())}
                          onClose={handleMenuClose}
                        >
                          {actions.map((action) => (
                            <MenuItem
                              key={action.id}
                              onClick={() => handleActionClick(action)}
                            >
                              {action.label}
                            </MenuItem>
                          ))}
                        </Menu>
                      </TableCell>
                    )}
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </TableContainer>
        {pagination && displayedRows.length > 0 && (
          <TablePagination
            rowsPerPageOptions={rowsPerPageOptions}
            component="div"
            count={rows.length}
            rowsPerPage={rowsPerPage}
            page={page}
            onPageChange={handleChangePage}
            onRowsPerPageChange={handleChangeRowsPerPage}
          />
        )}
      </CardContent>
    </Card>
  );
};

interface StatusCellProps {
  status: 'active' | 'pending' | 'completed' | 'cancelled' | 'verified' | 'rejected';
  label?: string;
}

/**
 * Status cell with colored chip
 */
export const StatusCell: React.FC<StatusCellProps> = ({ status, label }) => {
  const getColor = (): 'success' | 'warning' | 'error' | 'info' | 'default' => {
    switch (status) {
      case 'active':
      case 'verified':
        return 'success';
      case 'pending':
        return 'warning';
      case 'completed':
        return 'info';
      case 'cancelled':
      case 'rejected':
        return 'error';
      default:
        return 'default';
    }
  };

  return (
    <Chip
      label={label || status.charAt(0).toUpperCase() + status.slice(1)}
      color={getColor()}
      size="small"
      variant="filled"
    />
  );
};

interface UserCellProps {
  avatar?: string;
  name: string;
  email?: string;
}

/**
 * User cell with avatar and details
 */
export const UserCell: React.FC<UserCellProps> = ({ avatar, name, email }) => {
  return (
    <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
      <Avatar src={avatar} sx={{ width: 32, height: 32 }}>
        {name.charAt(0)}
      </Avatar>
      <Box>
        <Typography variant="body2" sx={{ fontWeight: 500 }}>
          {name}
        </Typography>
        {email && (
          <Typography variant="caption" color="textSecondary">
            {email}
          </Typography>
        )}
      </Box>
    </Box>
  );
};

interface RatingCellProps {
  rating: number;
  count?: number;
}

/**
 * Rating cell with stars
 */
export const RatingCell: React.FC<RatingCellProps> = ({ rating, count }) => {
  return (
    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
      <Rating value={rating} readOnly size="small" precision={0.5} />
      {count && (
        <Typography variant="caption" color="textSecondary">
          ({count})
        </Typography>
      )}
    </Box>
  );
};

interface PercentageCellProps {
  value: number;
  color?: 'success' | 'warning' | 'error' | 'info';
}

/**
 * Percentage cell with colored bar
 */
export const PercentageCell: React.FC<PercentageCellProps> = ({ value, color = 'info' }) => {
  const getColor = () => {
    switch (color) {
      case 'success':
        return '#10b981';
      case 'warning':
        return '#f59e0b';
      case 'error':
        return '#ef4444';
      default:
        return '#2563eb';
    }
  };

  return (
    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
      <Box
        sx={{
          flex: 1,
          height: 8,
          borderRadius: 4,
          backgroundColor: '#e2e8f0',
          overflow: 'hidden',
        }}
      >
        <Box
          sx={{
            height: '100%',
            width: `${value}%`,
            backgroundColor: getColor(),
            transition: 'width 0.3s ease',
          }}
        />
      </Box>
      <Typography variant="caption" sx={{ minWidth: 35, textAlign: 'right' }}>
        {value}%
      </Typography>
    </Box>
  );
};
