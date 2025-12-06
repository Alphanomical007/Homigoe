import React from 'react';
import { Box, keyframes, SxProps, Theme } from '@mui/material';

const shine = keyframes`
  0% { background-position: 0% 50%; }
  50% { background-position: 100% 50%; }
  100% { background-position: 0% 50%; }
`;

interface ShinyTextProps {
    text: string;
    disabled?: boolean;
    speed?: number;
    className?: string;
    sx?: SxProps<Theme>;
}

const ShinyText: React.FC<ShinyTextProps> = ({ text, disabled = false, speed = 5, className, sx }) => {
    const animationDuration = `${speed}s`;

    if (disabled) {
        return (
            <Box component="span" className={className} sx={{ ...sx, color: 'text.disabled' }}>
                {text}
            </Box>
        );
    }

    return (
        <Box
            component="span"
            className={className}
            sx={{
                backgroundImage: 'linear-gradient(225deg, #FF3CAC 0%, #784BA0 50%, #2B86C5 100%)',
                backgroundSize: '200% auto',
                color: '#fff',
                backgroundClip: 'text',
                textFillColor: 'transparent',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                animation: `${shine} ${animationDuration} linear infinite`,
                display: 'inline-block',
                fontWeight: 'bold',
                ...sx,
            }}
        >
            {text}
        </Box>
    );
};

export default ShinyText;
