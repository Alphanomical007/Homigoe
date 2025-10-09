'use client';

import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { ThemeProvider, createTheme } from '@mui/material/styles';
import { CssBaseline, useMediaQuery } from '@mui/material';
import customTheme from '@/theme/theme';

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

  const themeInstance = useMemo(() => {
    // Create light or dark theme based on mode
    return mode === 'dark' 
      ? createTheme({
          ...customTheme,
          palette: {
            mode: 'dark',
            primary: {
              main: '#60a5fa', // Lighter blue for dark mode
              light: '#93c5fd',
              dark: '#3b82f6',
              contrastText: '#ffffff',
            },
            secondary: {
              main: '#a78bfa', // Lighter purple for dark mode
              light: '#c4b5fd',
              dark: '#8b5cf6',
              contrastText: '#ffffff',
            },
            success: {
              main: '#34d399',
              light: '#6ee7b7',
              dark: '#10b981',
            },
            warning: {
              main: '#fbbf24',
              light: '#fcd34d',
              dark: '#f59e0b',
            },
            error: {
              main: '#f87171',
              light: '#fca5a5',
              dark: '#ef4444',
            },
            info: {
              main: '#60a5fa',
              light: '#93c5fd',
              dark: '#3b82f6',
            },
            background: {
              default: '#0f172a', // Dark slate background
              paper: '#1e293b', // Slightly lighter slate for cards
            },
            text: {
              primary: '#f1f5f9', // Light text
              secondary: '#94a3b8', // Muted light text
            },
            divider: '#334155', // Dark slate divider
          },
          components: {
            ...customTheme.components,
            MuiCard: {
              styleOverrides: {
                root: {
                  borderRadius: 16,
                  boxShadow: '0px 4px 16px rgba(0, 0, 0, 0.3)',
                  border: '1px solid #334155',
                  backgroundImage: 'none',
                },
              },
            },
            MuiTextField: {
              styleOverrides: {
                root: {
                  '& .MuiOutlinedInput-root': {
                    borderRadius: 10,
                    backgroundColor: '#0f172a',
                    '&:hover': {
                      backgroundColor: '#1e293b',
                    },
                    '&.Mui-focused': {
                      backgroundColor: '#1e293b',
                    },
                  },
                },
              },
            },
            MuiPaper: {
              styleOverrides: {
                root: {
                  borderRadius: 16,
                  backgroundImage: 'none',
                },
                elevation1: {
                  boxShadow: '0px 4px 16px rgba(0, 0, 0, 0.3)',
                },
              },
            },
            MuiDrawer: {
              styleOverrides: {
                paper: {
                  borderRadius: 0,
                  borderRight: '1px solid #334155',
                  backgroundImage: 'none',
                },
              },
            },
            MuiAppBar: {
              styleOverrides: {
                root: {
                  boxShadow: '0px 2px 8px rgba(0, 0, 0, 0.3)',
                  borderBottom: '1px solid #334155',
                  backgroundImage: 'none',
                },
              },
            },
          },
        })
      : customTheme;
  }, [mode]);

  const value = useMemo(() => ({ mode, toggleTheme, setMode }), [mode, toggleTheme, setMode]);

  return (
    <ThemeModeContext.Provider value={value}>
      <ThemeProvider theme={themeInstance}>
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
