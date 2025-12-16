'use client';

import { InfoOutlined as InfoIcon } from '@mui/icons-material';
import { Box, Tooltip, TooltipProps, styled, tooltipClasses } from '@mui/material';

interface InfoTooltipProps {
  label: string;
}

const CustomTooltip = styled(({ className, ...props }: TooltipProps) => (
  <Tooltip {...props} classes={{ popper: className }} />
))(({ theme }) => ({
  [`& .${tooltipClasses.tooltip}`]: {
    backgroundColor: theme.palette.grey[800],
    color: theme.palette.common.white,
    boxShadow: theme.shadows[4],
    fontSize: 12,
    maxWidth: 220,
    borderRadius: 8,
    padding: '8px 12px',
  },
  [`& .${tooltipClasses.arrow}`]: {
    color: theme.palette.grey[800],
  },
}));

export function InfoTooltip({ label }: InfoTooltipProps) {
  return (
    <CustomTooltip title={label} arrow placement="top">
      <Box
        component="span"
        sx={{
          display: 'inline-flex',
          alignItems: 'center',
          justifyContent: 'center',
          verticalAlign: 'middle',
          color: 'text.secondary',
          cursor: 'help',
          transition: 'color 0.2s',
          '&:hover': {
            color: 'primary.main',
          }
        }}
      >
        <InfoIcon sx={{ fontSize: 18 }} />
      </Box>
    </CustomTooltip>
  );
}
