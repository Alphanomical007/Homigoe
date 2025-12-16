import { ReactNode } from 'react';
import { Box, Chip, Stack, Typography, useTheme, alpha } from '@mui/material';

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
  const theme = useTheme();
  const accent = toneMap[tone];

  return (
    <Box
      sx={{
        position: 'relative',
        overflow: 'hidden',
        borderRadius: 3, // ~18px
        border: `1px solid ${theme.palette.divider}`,
        background: theme.palette.mode === 'dark'
          ? `linear-gradient(135deg, ${alpha(accent, 0.05)}, ${alpha(accent, 0.02)}), ${theme.palette.background.paper}`
          : `linear-gradient(135deg, ${alpha(accent, 0.08)}, ${alpha(accent, 0.08)}), ${theme.palette.background.paper}`,
        boxShadow: theme.shadows[1],
        p: 2,
        '&::before': {
          content: '""',
          position: 'absolute',
          inset: -1,
          borderRadius: 3.5,
          padding: '1px',
          background: `linear-gradient(120deg, ${alpha(accent, 0.45)}, ${alpha(accent, 0.1)})`,
          WebkitMask: 'linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0)',
          mask: 'linear-gradient(#fff 0 0) content-box, linear-gradient(#fff 0 0)',
          WebkitMaskComposite: 'xor',
          maskComposite: 'exclude',
          pointerEvents: 'none',
        }
      }}
    >
      <Box sx={{ borderLeft: `4px solid ${accent}`, pl: 2 }}>
        <Stack direction="row" spacing={1.5} alignItems="flex-start">
          {icon && <Box sx={{ color: accent, pt: 0.3 }}>{icon}</Box>}
          <Stack spacing={0.75} sx={{ width: '100%' }}>
            <Stack direction="row" spacing={1} alignItems="center">
              <Typography variant="subtitle1" sx={{ fontWeight: 700, letterSpacing: '-0.01em', color: 'text.primary' }}>
                {title}
              </Typography>
              {badge && (
                <Chip
                  size="small"
                  label={badge}
                  sx={{ bgcolor: alpha(accent, 0.15), color: accent, fontWeight: 600, height: 20, fontSize: '0.7rem' }}
                />
              )}
            </Stack>
            <Typography variant="body2" sx={{ color: 'text.secondary' }}>
              {description}
            </Typography>
            {children && <Box sx={{ pt: 1 }}>{children}</Box>}
          </Stack>
        </Stack>
      </Box>
    </Box>
  );
}
