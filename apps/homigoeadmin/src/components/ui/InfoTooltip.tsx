'use client';

import { InfoOutlined as InfoIcon } from '@mui/icons-material';
import { Box } from '@mui/material';

interface InfoTooltipProps {
  label: string;
}

// Gradient badge tooltip inspired by uiverse.
export function InfoTooltip({ label }: InfoTooltipProps) {
  return (
    <Box component="span" className="uiverse-tooltip" data-tip={label} aria-label={label}>
      <InfoIcon fontSize="small" />
    </Box>
  );
}
