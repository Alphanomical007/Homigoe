import { ReactNode } from 'react';
import { Box, Chip, Stack, Typography } from '@mui/material';

interface ShadcnCalloutProps {
  title: string;
  description: string;
  icon?: ReactNode;
  badge?: string;
  tone?: 'info' | 'success' | 'warn';
  children?: ReactNode;
}

const toneMap: Record<NonNullable<ShadcnCalloutProps['tone']>, string> = {
  info: '#22d3ee',
  success: '#22c55e',
  warn: '#f59e0b',
};

export function ShadcnCallout({ title, description, icon, badge, tone = 'info', children }: ShadcnCalloutProps) {
  const accent = toneMap[tone];

  return (
    <Box className="shadcn-callout" sx={{ borderLeft: `4px solid ${accent}` }}>
      <Stack direction="row" spacing={1.5} alignItems="flex-start">
        {icon && <Box sx={{ color: accent, pt: 0.3 }}>{icon}</Box>}
        <Stack spacing={0.75} sx={{ width: '100%' }}>
          <Stack direction="row" spacing={1} alignItems="center">
            <Typography variant="subtitle1" className="shadcn-callout__title">
              {title}
            </Typography>
            {badge && (
              <Chip
                size="small"
                label={badge}
                sx={{ bgcolor: `${accent}22`, color: accent, fontWeight: 600 }}
              />
            )}
          </Stack>
          <Typography variant="body2" className="shadcn-callout__description">
            {description}
          </Typography>
          {children && <Box sx={{ pt: 1 }}>{children}</Box>}
        </Stack>
      </Stack>
    </Box>
  );
}
