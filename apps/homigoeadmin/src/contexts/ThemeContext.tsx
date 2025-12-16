'use client';

import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { ThemeProvider, createTheme } from '@mui/material/styles';
import { CssBaseline, useMediaQuery } from '@mui/material';
import { getTheme } from '@/theme/theme';

type ThemeMode = 'light' | 'dark';

interface ThemeModeContextValue {
  mode: ThemeMode;
  toggleTheme: () => void;
  setMode: (mode: ThemeMode) => void;
}

const ThemeModeContext = createContext<ThemeModeContextValue | undefined>(undefined);

const THEME_STORAGE_KEY = 'homigoeadmin.themeMode';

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

  // Update HTML class for Tailwind/Global CSS support
  useEffect(() => {
    const root = window.document.documentElement;
    if (mode === 'dark') {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
  }, [mode]);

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
    return getTheme(mode);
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
