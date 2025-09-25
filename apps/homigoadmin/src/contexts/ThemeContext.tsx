'use client';

import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { ThemeProvider, alpha, createTheme } from '@mui/material/styles';
import { CssBaseline, useMediaQuery } from '@mui/material';

type ThemeMode = 'light' | 'dark';

interface ThemeModeContextValue {
  mode: ThemeMode;
  toggleTheme: () => void;
  setMode: (mode: ThemeMode) => void;
}

const ThemeModeContext = createContext<ThemeModeContextValue | undefined>(undefined);

const THEME_STORAGE_KEY = 'homigoadmin.themeMode';

export const ThemeModeProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  // Detect system preference as a fallback when nothing stored
  const prefersDark = useMediaQuery('(prefers-color-scheme: dark)');
  const [mode, setModeState] = useState<ThemeMode>('light');

  // Initialize from localStorage or system preference
  useEffect(() => {
    try {
      const stored = typeof window !== 'undefined' ? (localStorage.getItem(THEME_STORAGE_KEY) as ThemeMode | null) : null;
      if (stored === 'light' || stored === 'dark') {
        setModeState(stored);
      } else {
        setModeState(prefersDark ? 'dark' : 'light');
      }
    } catch {
      setModeState(prefersDark ? 'dark' : 'light');
    }
  }, [prefersDark]);

  const setMode = useCallback((newMode: ThemeMode) => {
    setModeState(newMode);
    try {
      if (typeof window !== 'undefined') {
        localStorage.setItem(THEME_STORAGE_KEY, newMode);
      }
    } catch {
      // ignore storage errors
    }
  }, []);

  const toggleTheme = useCallback(() => {
    const next = mode === 'light' ? 'dark' : 'light';
    setMode(next);
  }, [mode, setMode]);

  const theme = useMemo(() => {
    const tokens = mode === 'light'
      ? {
          backgroundDefault: '#f5f5f7',
          backgroundPaper: 'rgba(255, 255, 255, 0.86)',
          appBar: 'rgba(255, 255, 255, 0.82)',
          border: 'rgba(210, 210, 215, 0.6)',
          shadow: '0 24px 38px -20px rgba(28,28,30,0.18)',
          textPrimary: '#1c1c1e',
          textSecondary: 'rgba(60,60,67,0.6)',
        }
      : {
          backgroundDefault: '#0f0f10',
          backgroundPaper: 'rgba(28, 28, 30, 0.88)',
          appBar: 'rgba(28, 28, 30, 0.82)',
          border: 'rgba(84, 84, 88, 0.45)',
          shadow: '0 30px 40px -24px rgba(0,0,0,0.6)',
          textPrimary: 'rgba(235, 235, 245, 0.95)',
          textSecondary: 'rgba(235, 235, 245, 0.6)',
        };

    return createTheme({
      palette: {
        mode,
        primary: {
          main: '#0a84ff',
          contrastText: '#ffffff',
        },
        secondary: {
          main: '#5e5ce6',
          contrastText: '#ffffff',
        },
        background: {
          default: tokens.backgroundDefault,
          paper: tokens.backgroundPaper,
        },
        text: {
          primary: tokens.textPrimary,
          secondary: tokens.textSecondary,
        },
        divider: tokens.border,
      },
      typography: {
        fontFamily: '"SF Pro Text", "SF Pro Display", "Inter", "Helvetica Neue", Helvetica, Arial, sans-serif',
        h1: { fontWeight: 700, fontSize: '3rem', letterSpacing: '-0.04em' },
        h2: { fontWeight: 600, fontSize: '2.25rem', letterSpacing: '-0.03em' },
        h4: { fontWeight: 600, letterSpacing: '-0.02em' },
        h6: { fontWeight: 500, letterSpacing: '-0.01em' },
        subtitle1: { fontWeight: 500 },
        button: { fontWeight: 600, letterSpacing: '-0.01em' },
      },
      shape: { borderRadius: 18 },
      components: {
        MuiCssBaseline: {
          styleOverrides: {
            body: {
              backgroundColor: tokens.backgroundDefault,
              color: tokens.textPrimary,
            },
          },
        },
        MuiAppBar: {
          styleOverrides: {
            root: {
              backgroundColor: tokens.appBar,
              borderBottom: `1px solid ${tokens.border}`,
              backdropFilter: 'blur(18px)',
              WebkitBackdropFilter: 'blur(18px)',
              boxShadow: 'none',
            },
          },
        },
        MuiPaper: {
          styleOverrides: {
            root: {
              backgroundImage: 'none',
              backgroundColor: tokens.backgroundPaper,
              borderRadius: 24,
              border: `1px solid ${tokens.border}`,
              boxShadow: tokens.shadow,
              backdropFilter: 'blur(24px)',
              WebkitBackdropFilter: 'blur(24px)',
            },
          },
        },
        MuiDrawer: {
          styleOverrides: {
            paper: {
              backgroundColor: tokens.backgroundPaper,
              borderRight: `1px solid ${tokens.border}`,
              backdropFilter: 'blur(22px)',
              WebkitBackdropFilter: 'blur(22px)',
            },
          },
        },
        MuiButton: {
          styleOverrides: {
            root: {
              textTransform: 'none',
              borderRadius: 16,
              paddingInline: '1.25rem',
              paddingBlock: '0.65rem',
              boxShadow: 'none',
              transition: 'transform 0.18s ease, box-shadow 0.18s ease',
              '&:hover': {
                transform: 'translateY(-1px)',
                boxShadow: tokens.shadow,
              },
              '&:active': {
                transform: 'translateY(0)',
                boxShadow: 'none',
              },
            },
          },
        },
        MuiChip: {
          styleOverrides: {
            root: {
              borderRadius: 16,
              backdropFilter: 'blur(16px)',
              WebkitBackdropFilter: 'blur(16px)',
              backgroundColor: alpha('#0a84ff', 0.12),
              color: tokens.textPrimary,
            },
          },
        },
        MuiCard: {
          styleOverrides: {
            root: {
              borderRadius: 24,
              border: `1px solid ${tokens.border}`,
              boxShadow: tokens.shadow,
              backgroundColor: tokens.backgroundPaper,
            },
          },
        },
        MuiTooltip: {
          styleOverrides: {
            tooltip: {
              backgroundColor: alpha(tokens.textPrimary, 0.9),
              backdropFilter: 'blur(12px)',
              WebkitBackdropFilter: 'blur(12px)',
              borderRadius: 12,
            },
          },
        },
        MuiListItemButton: {
          styleOverrides: {
            root: {
              borderRadius: 14,
              '&.Mui-selected': {
                backgroundColor: alpha('#0a84ff', 0.12),
                color: '#0a84ff',
                '&:hover': {
                  backgroundColor: alpha('#0a84ff', 0.16),
                },
              },
            },
          },
        },
      },
    });
  }, [mode]);

  const value = useMemo(() => ({ mode, toggleTheme, setMode }), [mode, toggleTheme, setMode]);

  return (
    <ThemeModeContext.Provider value={value}>
      <ThemeProvider theme={theme}>
        <CssBaseline />
        {children}
      </ThemeProvider>
    </ThemeModeContext.Provider>
  );
};

export const useThemeMode = (): ThemeModeContextValue => {
  const ctx = useContext(ThemeModeContext);
  if (!ctx) {
    throw new Error('useThemeMode must be used within ThemeModeProvider');
  }
  return ctx;
};
