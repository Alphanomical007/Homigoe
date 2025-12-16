import { createTheme, alpha, ThemeOptions } from '@mui/material/styles';

// Premium "Interstellar" Theme
// Focus: High contrast, rich typography, smooth shadows, and modern "glass" feel.

const getDesignTokens = (mode: 'light' | 'dark'): ThemeOptions => ({
  palette: {
    mode,
    primary: {
      main: '#6366f1', // Indigo-500
      light: '#818cf8',
      dark: '#4f46e5',
      contrastText: '#ffffff',
    },
    secondary: {
      main: '#ec4899', // Pink-500
      light: '#f472b6',
      dark: '#db2777',
      contrastText: '#ffffff',
    },
    background: {
      default: mode === 'light' ? '#f8fafc' : '#0f0f10', // Slate-50 vs Custom Dark
      paper: mode === 'light' ? '#ffffff' : '#1c1c1e',
    },
    text: {
      primary: mode === 'light' ? '#0f172a' : '#f8fafc',
      secondary: mode === 'light' ? '#475569' : '#94a3b8',
    },
    success: {
      main: '#10b981',
      light: '#34d399',
      dark: '#059669',
    },
    warning: {
      main: '#f59e0b',
      light: '#fbbf24',
      dark: '#d97706',
    },
    error: {
      main: '#ef4444',
      light: '#f87171',
      dark: '#dc2626',
    },
    divider: mode === 'light' ? alpha('#cbd5e1', 0.6) : alpha('#545458', 0.65),
    action: {
      hover: mode === 'light' ? alpha('#6366f1', 0.04) : alpha('#6366f1', 0.08),
      selected: mode === 'light' ? alpha('#6366f1', 0.08) : alpha('#6366f1', 0.16),
    },
  },
  typography: {
    fontFamily: '"Outfit", "Inter", "Roboto", sans-serif',
    h1: { fontSize: '2.5rem', fontWeight: 800, letterSpacing: '-0.025em', lineHeight: 1.2 },
    h2: { fontSize: '2rem', fontWeight: 700, letterSpacing: '-0.025em', lineHeight: 1.3 },
    h3: { fontSize: '1.75rem', fontWeight: 700, letterSpacing: '-0.025em', lineHeight: 1.3 },
    h4: { fontSize: '1.5rem', fontWeight: 600, letterSpacing: '-0.025em', lineHeight: 1.4 },
    h5: { fontSize: '1.25rem', fontWeight: 600, letterSpacing: '-0.015em', lineHeight: 1.4 },
    h6: { fontSize: '1rem', fontWeight: 600, letterSpacing: '-0.015em', lineHeight: 1.4 },
    subtitle1: { fontSize: '1rem', fontWeight: 500, lineHeight: 1.5 },
    subtitle2: { fontSize: '0.875rem', fontWeight: 500, lineHeight: 1.57 },
    body1: { fontSize: '1rem', lineHeight: 1.6 },
    body2: { fontSize: '0.875rem', lineHeight: 1.5 },
    button: { fontWeight: 600, letterSpacing: '0.01em', textTransform: 'none' },
    caption: { fontSize: '0.75rem', fontWeight: 500 },
  },
  shape: {
    borderRadius: 12,
  },
  shadows: [
    'none',
    mode === 'light' ? '0px 1px 2px rgba(15, 23, 42, 0.05)' : '0px 1px 2px rgba(0, 0, 0, 0.3)',
    mode === 'light' ? '0px 4px 6px -1px rgba(15, 23, 42, 0.1), 0px 2px 4px -1px rgba(15, 23, 42, 0.06)' : '0px 4px 6px -1px rgba(0, 0, 0, 0.5)',
    mode === 'light' ? '0px 10px 15px -3px rgba(15, 23, 42, 0.1), 0px 4px 6px -2px rgba(15, 23, 42, 0.05)' : '0px 10px 15px -3px rgba(0, 0, 0, 0.5)',
    mode === 'light' ? '0px 20px 25px -5px rgba(15, 23, 42, 0.1), 0px 10px 10px -5px rgba(15, 23, 42, 0.04)' : '0px 20px 25px -5px rgba(0, 0, 0, 0.6)',
    mode === 'light' ? '0px 25px 50px -12px rgba(15, 23, 42, 0.25)' : '0px 25px 50px -12px rgba(0, 0, 0, 0.7)',
    'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none', 'none'
  ] as any,
  components: {
    MuiCssBaseline: {
      styleOverrides: {
        body: {
          backgroundColor: mode === 'light' ? '#f8fafc' : '#0f0f10',
          scrollbarColor: mode === 'light' ? '#cbd5e1 transparent' : '#545458 transparent',
          '&::-webkit-scrollbar, & *::-webkit-scrollbar': {
            backgroundColor: 'transparent',
            width: '8px',
            height: '8px',
          },
          '&::-webkit-scrollbar-thumb, & *::-webkit-scrollbar-thumb': {
            borderRadius: 8,
            backgroundColor: mode === 'light' ? '#cbd5e1' : '#545458',
            minHeight: 24,
            border: '2px solid transparent',
            backgroundClip: 'content-box',
          },
          '&::-webkit-scrollbar-thumb:focus, & *::-webkit-scrollbar-thumb:focus': {
            backgroundColor: mode === 'light' ? '#94a3b8' : '#71717a',
          },
        }
      }
    },
    MuiCard: {
      styleOverrides: {
        root: {
          borderRadius: 16,
          boxShadow: mode === 'light' ? '0px 1px 3px rgba(15, 23, 42, 0.08)' : '0px 1px 3px rgba(0, 0, 0, 0.3)',
          border: mode === 'light' ? '1px solid rgba(226, 232, 240, 0.8)' : '1px solid rgba(84, 84, 88, 0.5)',
          backgroundImage: mode === 'light'
            ? 'linear-gradient(to bottom right, rgba(255, 255, 255, 0.9), rgba(255, 255, 255, 0.5))'
            : 'linear-gradient(to bottom right, rgba(28, 28, 30, 0.9), rgba(28, 28, 30, 0.5))',
          backdropFilter: 'blur(8px)',
        },
      },
    },
    MuiPaper: {
      styleOverrides: {
        root: {
          backgroundImage: 'none',
        }
      }
    },
    MuiButton: {
      styleOverrides: {
        root: {
          borderRadius: 10,
          padding: '8px 20px',
          boxShadow: 'none',
          '&:hover': {
            boxShadow: '0px 4px 12px rgba(99, 102, 241, 0.25)',
            transform: 'translateY(-1px)',
          },
          transition: 'all 0.2s cubic-bezier(0.4, 0, 0.2, 1)',
        },
        containedPrimary: {
          background: 'linear-gradient(135deg, #6366f1 0%, #4f46e5 100%)',
        },
        outlined: {
          borderWidth: '1.5px !important',
          '&:hover': {
            borderWidth: '1.5px !important',
            backgroundColor: alpha('#6366f1', 0.04),
          }
        }
      },
    },
    MuiChip: {
      styleOverrides: {
        root: {
          fontWeight: 600,
          borderRadius: 8,
        },
        filled: {
          border: '1px solid transparent',
        },
        outlined: {
          borderWidth: '1.5px',
        }
      }
    },
    MuiTextField: {
      styleOverrides: {
        root: {
          '& .MuiOutlinedInput-root': {
            borderRadius: 12,
            backgroundColor: mode === 'light' ? '#ffffff' : '#1c1c1e',
            transition: 'all 0.2s',
            '& fieldset': {
              borderColor: mode === 'light' ? '#e2e8f0' : '#475569',
              borderWidth: '1.5px',
            },
            '&:hover fieldset': {
              borderColor: mode === 'light' ? '#cbd5e1' : '#64748b',
            },
            '&.Mui-focused fieldset': {
              borderColor: '#6366f1',
              borderWidth: '1.5px',
              boxShadow: '0 0 0 3px rgba(99, 102, 241, 0.1)',
            },
          }
        }
      }
    },
    MuiAppBar: {
      styleOverrides: {
        root: {
          backgroundColor: mode === 'light' ? 'rgba(255, 255, 255, 0.8)' : 'rgba(28, 28, 30, 0.8)',
          backdropFilter: 'blur(12px)',
          borderBottom: mode === 'light' ? '1px solid rgba(226, 232, 240, 0.6)' : '1px solid rgba(84, 84, 88, 0.45)',
          color: mode === 'light' ? '#0f172a' : '#f8fafc',
          boxShadow: 'none',
        }
      }
    },
    MuiDrawer: {
      styleOverrides: {
        paper: {
          backgroundColor: mode === 'light' ? '#ffffff' : '#1c1c1e',
          borderRight: mode === 'light' ? '1px solid rgba(226, 232, 240, 0.6)' : '1px solid rgba(84, 84, 88, 0.45)',
        }
      }
    }
  },
});

export const getTheme = (mode: 'light' | 'dark') => createTheme(getDesignTokens(mode));

export default getTheme('light'); // Fallback default export if used directly without context
