'use client';

import React from 'react';
import { Card, CardContent, Typography, Box, Skeleton } from '@mui/material';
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
        background: `linear-gradient(145deg, ${color}0F 0%, ${color}1F 45%, rgba(255,255,255,0.02) 100%)`,
        border: '1px solid',
        borderColor: 'rgba(255,255,255,0.05)',
        boxShadow: '0 20px 60px rgba(0,0,0,0.22)',
        backdropFilter: 'blur(14px)',
        transition: 'transform 0.28s ease, box-shadow 0.28s ease, border-color 0.28s ease',
        '&:hover': {
          transform: clickable && !loading ? 'translateY(-6px)' : 'translateY(-3px)',
          boxShadow: '0 25px 70px rgba(0,0,0,0.28)',
          borderColor: 'rgba(255,255,255,0.15)',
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
              background: `linear-gradient(135deg, ${color} 0%, ${color}90 100%)`,
              color: '#0b1021',
              boxShadow: `0 10px 30px ${color}55`,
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

        <Typography variant="body2" color="rgba(255,255,255,0.72)" sx={{ mb: 1, fontWeight: 600 }}>
          {title}
        </Typography>

        {loading ? (
          <Skeleton variant="rectangular" width="60%" height={40} sx={{ borderRadius: 1, bgcolor: 'rgba(255,255,255,0.08)' }} />
        ) : (
          <Typography variant="h4" fontWeight={800} color="white">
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
          background: `radial-gradient(circle at bottom right, ${color}28 0%, transparent 70%)`,
          pointerEvents: 'none',
        }}
      />

      {/* Soft top sheen */}
      <Box
        sx={{
          position: 'absolute',
          top: 0,
          left: 0,
          right: 0,
          height: 70,
          background: 'linear-gradient(180deg, rgba(255,255,255,0.12) 0%, transparent 100%)',
          pointerEvents: 'none',
        }}
      />
    </Card>
  );
}
