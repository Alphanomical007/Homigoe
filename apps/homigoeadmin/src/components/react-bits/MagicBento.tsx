import React from 'react';
import { Box, Paper, useTheme } from '@mui/material';

interface MagicBentoProps {
    children: React.ReactNode;
    title?: string;
    className?: string;
}

const MagicBento: React.FC<MagicBentoProps> = ({ children, title, className }) => {
    const theme = useTheme();

    return (
        <Paper
            elevation={0}
            className={className}
            sx={{
                p: 3,
                height: '100%',
                borderRadius: 4,
                background: `linear-gradient(135deg, ${theme.palette.background.paper} 0%, ${theme.palette.action.hover} 100%)`,
                border: `1px solid ${theme.palette.divider}`,
                transition: 'transform 0.2s ease-in-out, box-shadow 0.2s ease-in-out',
                '&:hover': {
                    transform: 'translateY(-4px)',
                    boxShadow: theme.shadows[4],
                },
                overflow: 'hidden',
                position: 'relative',
            }}
        >
            {title && (
                <Box
                    sx={{
                        mb: 2,
                        fontWeight: 600,
                        fontSize: '1.1rem',
                        color: theme.palette.text.primary,
                    }}
                >
                    {title}
                </Box>
            )}
            {children}
        </Paper>
    );
};

import { SxProps, Theme } from '@mui/material/styles';

export const GlobalSpotlight: React.FC<{
    children?: React.ReactNode;
    gridRef?: React.RefObject<HTMLDivElement>;
    glowColor?: string;
}> = ({ children }) => {
    return <>{children}</>;
};

export const ParticleCard: React.FC<{
    children: React.ReactNode;
    className?: string; // class names like 'magic-bento-card' likely control style
    enableTilt?: boolean;
    style?: React.CSSProperties;
    sx?: SxProps<Theme>;
    onClick?: () => void;
}> = ({ children, className, style, sx, onClick }) => {
    return <Box className={className} style={style} sx={sx} onClick={onClick}>{children}</Box>;
};

export default MagicBento;
