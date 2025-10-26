'use client';

import React from 'react';
import { Card, CardContent, Typography, Box, CircularProgress, Skeleton } from '@mui/material';
import { TrendingUp, TrendingDown } from '@mui/icons-material';

interface KPICardProps {
  title: string;
  value: string | number;
  icon: React.ReactNode;
  trend?: {
    value: number;
    isPositive: boolean;
  };
  loading?: boolean;
  color?: string;
  onClick?: () => void;
  clickable?: boolean;
}

export default function KPICard({ 
  title, 
  value, 
  icon, 
  trend, 
  loading = false,
  color = '#2563eb',
  onClick,
  clickable = false
}: KPICardProps) {
  return (
    <Card
      onClick={clickable && !loading ? onClick : undefined}
      sx={{
        height: '100%',
        position: 'relative',
        overflow: 'hidden',
        cursor: clickable && !loading ? 'pointer' : 'default',
        '&:hover': {
          transform: clickable && !loading ? 'translateY(-4px)' : 'none',
          transition: 'transform 0.3s ease',
          boxShadow: clickable && !loading ? '0px 8px 24px rgba(0, 0, 0, 0.12)' : undefined,
        },
      }}
    >
      <CardContent sx={{ p: 3 }}>
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', mb: 2 }}>
          <Box
            sx={{
              width: 56,
              height: 56,
              borderRadius: 3,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              background: `linear-gradient(135deg, ${color}15 0%, ${color}30 100%)`,
              color: color,
            }}
          >
            {icon}
          </Box>
          
          {trend && !loading && (
            <Box
              sx={{
                display: 'flex',
                alignItems: 'center',
                gap: 0.5,
                px: 1.5,
                py: 0.5,
                borderRadius: 2,
                backgroundColor: trend.isPositive ? 'success.main' : 'error.main',
                color: 'white',
              }}
            >
              {trend.isPositive ? (
                <TrendingUp sx={{ fontSize: 16 }} />
              ) : (
                <TrendingDown sx={{ fontSize: 16 }} />
              )}
              <Typography variant="caption" fontWeight={600}>
                {Math.abs(trend.value)}%
              </Typography>
            </Box>
          )}
        </Box>

        <Typography variant="body2" color="text.secondary" sx={{ mb: 1, fontWeight: 500 }}>
          {title}
        </Typography>

        {loading ? (
          <Skeleton variant="rectangular" width="60%" height={40} sx={{ borderRadius: 1 }} />
        ) : (
          <Typography variant="h4" fontWeight={700} color="text.primary">
            {value}
          </Typography>
        )}
      </CardContent>

      {/* Decorative gradient overlay */}
      <Box
        sx={{
          position: 'absolute',
          bottom: 0,
          right: 0,
          width: 100,
          height: 100,
          background: `radial-gradient(circle at bottom right, ${color}08 0%, transparent 70%)`,
          pointerEvents: 'none',
        }}
      />
    </Card>
  );
}
