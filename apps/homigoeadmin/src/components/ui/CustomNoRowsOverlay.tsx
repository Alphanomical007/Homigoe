import React from 'react';
import { Box, Typography, styled } from '@mui/material';
import { Inbox as InboxIcon } from '@mui/icons-material';

const StyledGridOverlay = styled(Box)(({ theme }) => ({
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
    justifyContent: 'center',
    height: '100%',
    color: theme.palette.text.secondary,
}));

export function CustomNoRowsOverlay() {
    return (
        <StyledGridOverlay>
            <InboxIcon sx={{ fontSize: 48, mb: 2, opacity: 0.5 }} />
            <Typography variant="body1" fontWeight={500}>
                No data available
            </Typography>
            <Typography variant="caption" color="text.secondary">
                There are no records to display at this time.
            </Typography>
        </StyledGridOverlay>
    );
}
