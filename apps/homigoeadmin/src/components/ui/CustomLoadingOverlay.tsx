import React from 'react';
import { Box, Skeleton, styled } from '@mui/material';

const StyledGridOverlay = styled(Box)(({ theme }) => ({
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
    justifyContent: 'center',
    height: '100%',
    width: '100%',
    backgroundColor: theme.palette.background.paper,
    padding: theme.spacing(1),
}));

export function CustomLoadingOverlay() {
    return (
        <StyledGridOverlay>
            {[...Array(10)].map((_, index) => (
                <Box
                    key={index}
                    sx={{
                        display: 'flex',
                        alignItems: 'center',
                        width: '100%',
                        mb: 1,
                        px: 2,
                        height: 52, // Approximate row height
                        borderBottom: '1px solid rgba(224, 224, 224, 0.4)',
                    }}
                >
                    <Skeleton variant="circular" width={30} height={30} sx={{ mr: 2 }} />
                    <Skeleton variant="text" width="20%" height={24} sx={{ mr: 2 }} />
                    <Skeleton variant="text" width="30%" height={24} sx={{ mr: 2 }} />
                    <Skeleton variant="text" width="15%" height={24} sx={{ mr: 2 }} />
                    <Skeleton variant="rectangular" width={80} height={24} sx={{ borderRadius: 1 }} />
                </Box>
            ))}
        </StyledGridOverlay>
    );
}
