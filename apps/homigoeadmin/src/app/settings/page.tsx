'use client';

import React, { useState, useEffect, useMemo } from 'react';
import { useRouter } from 'next/navigation';
import { useThemeMode } from '@/contexts/ThemeContext';
import { db } from '@/lib/firebase';
import { doc, onSnapshot, setDoc } from 'firebase/firestore';
import {
  Box,
  Card,
  CardHeader,
  CardContent,
  Typography,
  TextField,
  Switch,
  Button,
  Divider,
  Alert,
  Tab,
  Tabs,
  List,
  ListItem,
  ListItemText,
  ListItemSecondaryAction,
  Stack,
  Chip,
  LinearProgress,
  Grid,
  Skeleton,
  InputAdornment,
  ChipProps,
} from '@mui/material';
import {
  Save as SaveIcon,
  Refresh as RefreshIcon,
  Undo as UndoIcon,
  Notifications as NotificationsIcon,
  Security as SecurityIcon,
  Language as LanguageIcon,
  Palette as PaletteIcon,
  Email as EmailIcon,
  Phone as PhoneIcon,
  ArrowBack as ArrowBackIcon,
  CloudOff as CloudOffIcon,
  CloudDone as CloudDoneIcon,
  Bolt as BoltIcon,
  ColorLens as ThemeIcon,
} from '@mui/icons-material';
import type { SeasonalThemeMode, SystemSettings } from '@/services/userService';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';
import DashboardLayout from '@/components/layout/DashboardLayout';

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

function TabPanel(props: TabPanelProps) {
  const { children, value, index, ...other } = props;
  return (
    <div
      role="tabpanel"
      hidden={value !== index}
      id={`settings-tabpanel-${index}`}
      aria-labelledby={`settings-tab-${index}`}
      {...other}
    >
      {value === index && <Box sx={{ py: 3 }}>{children}</Box>}
    </div>
  );
}

export default function SettingsPage() {
  const router = useRouter();
  const { mode, setMode } = useThemeMode();
  const [tabValue, setTabValue] = useState(0);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [saveSuccess, setSaveSuccess] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [baselineSettings, setBaselineSettings] = useState<SystemSettings | null>(null);
  const [lastSavedAt, setLastSavedAt] = useState<Date | null>(null);
  const [syncSource, setSyncSource] = useState<'remote' | 'cache' | 'demo' | 'firestore'>('remote');
  const [missingRealtimeDoc, setMissingRealtimeDoc] = useState(false);

  // General Settings
  const [companyName, setCompanyName] = useState('');
  const [companyEmail, setCompanyEmail] = useState('');
  const [companyPhone, setCompanyPhone] = useState('');
  const [companyAddress, setCompanyAddress] = useState('');
  const [businessHours, setBusinessHours] = useState('');

  // Platform Settings
  const [serviceCommission, setServiceCommission] = useState('15');
  const [minBookingAmount, setMinBookingAmount] = useState('100');
  const [cancellationCharge, setCancellationCharge] = useState('10');
  const [maxServiceRadius, setMaxServiceRadius] = useState('25');

  // Notification Settings
  const [emailNotifications, setEmailNotifications] = useState(true);
  const [smsNotifications, setSmsNotifications] = useState(true);
  const [pushNotifications, setPushNotifications] = useState(true);
  const [bookingAlerts, setBookingAlerts] = useState(true);

  // Security Settings
  const [twoFactorAuth, setTwoFactorAuth] = useState(false);
  const [sessionTimeout, setSessionTimeout] = useState('30');

  // Appearance Settings
  const [language, setLanguage] = useState('English');
  const [timeZone, setTimeZone] = useState('IST');
  const [currency, setCurrency] = useState('INR');
  const [dateFormat, setDateFormat] = useState('DD/MM/YYYY');

  // Seasonal
  const [seasonalTheme, setSeasonalTheme] = useState<SeasonalThemeMode>('standard');
  const [snowEnabled, setSnowEnabled] = useState(false);

  const normalizeSettings = (settings: SystemSettings): SystemSettings => ({
    ...settings,
    seasonal: {
      themeMode: settings.seasonal?.themeMode ?? 'standard',
      snowEnabled: settings.seasonal?.snowEnabled ?? false,
    },
  });

  useEffect(() => {
    loadSettings();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useEffect(() => {
    if (!db) {
      return undefined;
    }

    const ref = doc(db, 'settings', 'system');
    const unsub = onSnapshot(ref, (snap) => {
      if (!snap.exists()) {
        setMissingRealtimeDoc(true);
        return;
      }
      setMissingRealtimeDoc(false);
      const data = snap.data();
      if (!data) {
        return;
      }
      const normalized = normalizeSettings(data as SystemSettings);
      applySettingsToState(normalized);
      setBaselineSettings(normalized);
      setSyncSource('firestore');
      setLastSavedAt(new Date());
    }, (err) => {
      console.warn('Realtime settings listener failed, falling back to API:', err);
    });

    return () => unsub();
  }, []);

  const applySettingsToState = (settings: SystemSettings) => {
    // Company
    setCompanyName(settings.company.name);
    setCompanyEmail(settings.company.email);
    setCompanyPhone(settings.company.phone);
    setCompanyAddress(settings.company.address);
    setBusinessHours(settings.company.businessHours);

    // Platform
    setServiceCommission(settings.platform.serviceCommission.toString());
    setMinBookingAmount(settings.platform.minBookingAmount.toString());
    setCancellationCharge(settings.platform.cancellationCharge.toString());
    setMaxServiceRadius(settings.platform.maxServiceRadius.toString());

    // Notifications
    setEmailNotifications(settings.notifications.email);
    setSmsNotifications(settings.notifications.sms);
    setPushNotifications(settings.notifications.push);
    setBookingAlerts(settings.notifications.bookingAlerts);

    // Security
    setTwoFactorAuth(settings.security.twoFactorAuth);
    setSessionTimeout(settings.security.sessionTimeout.toString());

    // Localization
    setLanguage(settings.localization.language);
    setTimeZone(settings.localization.timeZone);
    setCurrency(settings.localization.currency);
    setDateFormat(settings.localization.dateFormat);

    setSeasonalTheme(settings.seasonal?.themeMode ?? 'standard');
    setSnowEnabled(settings.seasonal?.snowEnabled ?? false);
  };

  const loadSettings = async () => {
    try {
      setLoading(true);
      setError(null);
      const settings = await import('@/services/userService').then(m => m.SettingsService.getSettings());
      const source = (settings as SystemSettings & { __source?: 'remote' | 'cache' | 'demo' | 'firestore' }).__source ?? 'remote';

      const normalized = normalizeSettings(settings);
      applySettingsToState(normalized);
      setBaselineSettings(normalized);
      setSyncSource(source);
      setLastSavedAt(new Date());

    } catch (err) {
      console.error('Failed to load settings:', err);
      setError('Failed to load settings. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const handleBack = () => {
    if (typeof window !== 'undefined' && window.history.length > 1) {
      router.back();
    } else {
      router.push('/dashboard');
    }
  };

  // Sync dark mode state with theme context
  useEffect(() => {
    // This effect ensures the switch reflects the current theme mode
  }, [mode]);

  const handleDarkModeToggle = (checked: boolean) => {
    setMode(checked ? 'dark' : 'light');
  };

  const handleTabChange = (event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  const currentSettings = useMemo<SystemSettings>(() => ({
    company: {
      name: companyName,
      email: companyEmail,
      phone: companyPhone,
      address: companyAddress,
      businessHours,
    },
    platform: {
      serviceCommission: Number(serviceCommission) || 0,
      minBookingAmount: Number(minBookingAmount) || 0,
      cancellationCharge: Number(cancellationCharge) || 0,
      maxServiceRadius: Number(maxServiceRadius) || 0,
    },
    notifications: {
      email: emailNotifications,
      sms: smsNotifications,
      push: pushNotifications,
      bookingAlerts,
    },
    security: {
      twoFactorAuth,
      sessionTimeout: Number(sessionTimeout) || 0,
    },
    localization: {
      language,
      timeZone,
      currency,
      dateFormat,
    },
    seasonal: {
      themeMode: seasonalTheme,
      snowEnabled,
    },
  }), [
    companyName,
    companyEmail,
    companyPhone,
    companyAddress,
    businessHours,
    serviceCommission,
    minBookingAmount,
    cancellationCharge,
    maxServiceRadius,
    emailNotifications,
    smsNotifications,
    pushNotifications,
    bookingAlerts,
    twoFactorAuth,
    sessionTimeout,
    language,
    timeZone,
    currency,
    dateFormat,
    seasonalTheme,
    snowEnabled,
  ]);

  const isDirty = useMemo(() => {
    if (!baselineSettings) {
      return false;
    }
    return JSON.stringify(baselineSettings) !== JSON.stringify(currentSettings);
  }, [baselineSettings, currentSettings]);

  const enabledChannels = useMemo(() => Object.values(currentSettings.notifications).filter(Boolean).length, [currentSettings.notifications]);

  const platformIssues = useMemo(() => {
    const issues: string[] = [];
    const commissionNum = Number(serviceCommission);
    const cancelNum = Number(cancellationCharge);
    const minAmountNum = Number(minBookingAmount);
    const radiusNum = Number(maxServiceRadius);

    if (Number.isNaN(commissionNum) || commissionNum < 0 || commissionNum > 100) {
      issues.push('Service commission must be between 0% and 100%.');
    }
    if (Number.isNaN(cancelNum) || cancelNum < 0 || cancelNum > 100) {
      issues.push('Cancellation charge must be between 0% and 100%.');
    }
    if (Number.isNaN(minAmountNum) || minAmountNum < 0) {
      issues.push('Minimum booking amount cannot be negative.');
    }
    if (Number.isNaN(radiusNum) || radiusNum <= 0) {
      issues.push('Maximum service radius must be greater than 0.');
    }

    return issues;
  }, [serviceCommission, cancellationCharge, minBookingAmount, maxServiceRadius]);

  const hasBlockingIssues = platformIssues.length > 0;

  const handleReset = () => {
    if (baselineSettings) {
      applySettingsToState(baselineSettings);
      setSaveSuccess(false);
      setError(null);
    }
  };

  const handleRefresh = () => {
    setSaveSuccess(false);
    loadSettings();
  };

  const handleSave = async () => {
    if (!currentSettings) {
      return;
    }

    try {
      setSaving(true);
      setError(null);

      const { SettingsService } = await import('@/services/userService');

      await SettingsService.updateSettings(currentSettings);

      if (db) {
        const ref = doc(db, 'settings', 'system');
        await setDoc(ref, currentSettings, { merge: true });

        // Save Seasonal Config for Customer App
        const globalConfigRef = doc(db, 'config', 'global');
        await setDoc(globalConfigRef, {
          themeMode: seasonalTheme,
          snowEnabled: snowEnabled,
          updatedAt: new Date(),
        }, { merge: true });

        setSyncSource('firestore');
      } else {
        setSyncSource('remote');
      }

      setSaveSuccess(true);
      setBaselineSettings(currentSettings);
      setLastSavedAt(new Date());
      setTimeout(() => setSaveSuccess(false), 3000);
    } catch (err) {
      console.error('Failed to save settings:', err);
      setError('Failed to save settings. Please try again.');
    } finally {
      setSaving(false);
    }
  };

  const lastSavedLabel = lastSavedAt ? lastSavedAt.toLocaleString() : 'Not saved yet';


  return (
    <DashboardLayout>
      <Box sx={{ p: 3 }}>
        <Box
          sx={{
            mb: 3,
            display: 'flex',
            flexDirection: { xs: 'column', md: 'row' },
            alignItems: { xs: 'flex-start', md: 'center' },
            justifyContent: 'space-between',
            gap: 2,
          }}
        >
          <Stack direction={{ xs: 'column', sm: 'row' }} spacing={2} alignItems={{ xs: 'flex-start', sm: 'center' }}>
            <Button
              variant="outlined"
              startIcon={<ArrowBackIcon />}
              onClick={handleBack}
            >
              Back
            </Button>
            <Box>
              <Typography variant="h4" sx={{ fontWeight: 600 }}>
                Settings
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Last synced: {lastSavedLabel}
              </Typography>
            </Box>
            {isDirty && (
              <Chip label="Unsaved changes" color="warning" variant="outlined" size="small" />
            )}
            <SyncChip source={syncSource} />
          </Stack>
          <Stack direction={{ xs: 'column', sm: 'row' }} spacing={1.5} alignItems={{ xs: 'stretch', sm: 'center' }}>
            <Button
              variant="outlined"
              startIcon={<RefreshIcon />}
              onClick={handleRefresh}
              disabled={loading}
            >
              Refresh
            </Button>
            <Button
              variant="outlined"
              color="inherit"
              startIcon={<UndoIcon />}
              onClick={handleReset}
              disabled={!isDirty}
            >
              Reset
            </Button>
            <Button
              variant="contained"
              startIcon={<SaveIcon />}
              onClick={handleSave}
              size="large"
              disabled={!isDirty || saving || hasBlockingIssues}
            >
              {saving ? 'Saving...' : 'Save Changes'}
            </Button>
          </Stack>
        </Box>

        <Box sx={{ mb: 2 }}>
          <ShadcnCallout
            title="Realtime, smoother admin"
            description="Lenis-powered scrolling, shadcn-inspired callouts, and hover tooltips keep this panel fluid while Firestore/API stay in sync."
            icon={<BoltIcon fontSize="small" />}
            badge={syncSource === 'firestore' ? 'Live Firestore' : syncSource === 'cache' ? 'Cached' : 'API linked'}
            tone={syncSource === 'cache' ? 'warn' : 'success'}
          />
        </Box>

        {(loading || saving) && <LinearProgress sx={{ mb: 2 }} />}

        <Stack direction={{ xs: 'column', md: 'row' }} spacing={1} sx={{ mb: 2 }} flexWrap="wrap" useFlexGap>
          <Chip icon={<SecurityIcon fontSize="small" />} label={twoFactorAuth ? '2FA enabled' : '2FA pending'} color={twoFactorAuth ? 'success' : 'warning'} variant="outlined" />
          <Chip icon={<NotificationsIcon fontSize="small" />} label={`${enabledChannels}/4 channels active`} color={enabledChannels >= 3 ? 'success' : 'info'} variant="outlined" />
          <Chip icon={<PaletteIcon fontSize="small" />} label={`Theme: ${mode}`} variant="outlined" />
          <Chip icon={<LanguageIcon fontSize="small" />} label={`${language.toUpperCase()} · ${timeZone}`} variant="outlined" />
        </Stack>

        {saveSuccess && (
          <Alert severity="success" sx={{ mb: 3 }}>
            Settings saved successfully!
          </Alert>
        )}

        {missingRealtimeDoc && (
          <Alert severity="info" sx={{ mb: 3 }}>
            Firestore realtime doc <code>settings/system</code> not found. Save once to create it and enable live sync.
          </Alert>
        )}

        {error && (
          <Alert severity="error" sx={{ mb: 3 }}>
            {error}
          </Alert>
        )}

        {hasBlockingIssues && (
          <Alert severity="warning" sx={{ mb: 3 }}>
            {platformIssues.join(' ')}
          </Alert>
        )}

        <Grid container spacing={3} alignItems="stretch">
          <Grid size={{ xs: 12, lg: 8, xl: 9 }}>
            <Card sx={{ height: '100%' }}>
              <Box sx={{ borderBottom: 1, borderColor: 'divider' }}>
                <Tabs value={tabValue} onChange={handleTabChange} aria-label="settings tabs">
                  <Tab icon={<LanguageIcon />} iconPosition="start" label="General" />
                  <Tab icon={<NotificationsIcon />} iconPosition="start" label="Notifications" />
                  <Tab icon={<SecurityIcon />} iconPosition="start" label="Security" />
                  <Tab icon={<PaletteIcon />} iconPosition="start" label="Appearance" />
                </Tabs>
              </Box>

              {/* General Settings Tab */}
              <TabPanel value={tabValue} index={0}>
                <CardContent>
                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Company Information
                  </Typography>
                  <Stack spacing={3}>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                      <TextField
                        fullWidth
                        label="Company Name"
                        value={companyName}
                        onChange={(e) => setCompanyName(e.target.value)}
                        variant="outlined"
                      />
                      <TextField
                        fullWidth
                        label="Email Address"
                        type="email"
                        value={companyEmail}
                        onChange={(e) => setCompanyEmail(e.target.value)}
                        variant="outlined"
                        InputProps={{
                          startAdornment: <EmailIcon sx={{ mr: 1, color: 'action.active' }} />,
                        }}
                      />
                    </Stack>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                      <TextField
                        fullWidth
                        label="Phone Number"
                        value={companyPhone}
                        onChange={(e) => setCompanyPhone(e.target.value)}
                        variant="outlined"
                        InputProps={{
                          startAdornment: <PhoneIcon sx={{ mr: 1, color: 'action.active' }} />,
                        }}
                      />
                      <TextField
                        fullWidth
                        label="Business Hours"
                        value={businessHours}
                        onChange={(e) => setBusinessHours(e.target.value)}
                        variant="outlined"
                      />
                    </Stack>
                    <TextField
                      fullWidth
                      label="Address"
                      value={companyAddress}
                      onChange={(e) => setCompanyAddress(e.target.value)}
                      variant="outlined"
                      multiline
                      rows={2}
                    />
                  </Stack>

                  <Divider sx={{ my: 4 }} />

                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Platform Settings
                  </Typography>
                  <Box sx={{ mb: 2 }}>
                    <ShadcnCallout
                      title="Policy guardrails"
                      description={hasBlockingIssues ? 'Fix the highlighted inputs before saving to keep payouts safe.' : 'All platform rules look healthy. You can save safely.'}
                      icon={<SecurityIcon fontSize="small" />}
                      badge={hasBlockingIssues ? 'Fix required' : 'Ready'}
                      tone={hasBlockingIssues ? 'warn' : 'success'}
                    />
                  </Box>
                  <Stack spacing={3}>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                      <TextField
                        fullWidth
                        label="Service Commission (%)"
                        type="number"
                        value={serviceCommission}
                        onChange={(e) => setServiceCommission(e.target.value)}
                        variant="outlined"
                        inputProps={{ min: 0, max: 100 }}
                        error={platformIssues.some((issue) => issue.includes('commission'))}
                        helperText="0-100"
                        InputProps={{
                          endAdornment: (
                            <InputAdornment position="end">
                              <InfoTooltip label="Marketplace fee taken on every booking before payout." />
                            </InputAdornment>
                          ),
                        }}
                      />
                      <TextField
                        fullWidth
                        label="Minimum Booking Amount (₹)"
                        type="number"
                        value={minBookingAmount}
                        onChange={(e) => setMinBookingAmount(e.target.value)}
                        variant="outlined"
                        inputProps={{ min: 0 }}
                      />
                    </Stack>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                      <TextField
                        fullWidth
                        label="Cancellation Charge (%)"
                        type="number"
                        value={cancellationCharge}
                        onChange={(e) => setCancellationCharge(e.target.value)}
                        variant="outlined"
                        inputProps={{ min: 0, max: 100 }}
                        error={platformIssues.some((issue) => issue.includes('Cancellation'))}
                        helperText="0-100"
                        InputProps={{
                          endAdornment: (
                            <InputAdornment position="end">
                              <InfoTooltip label="Penalty kept when a booking is cancelled late." />
                            </InputAdornment>
                          ),
                        }}
                      />
                      <TextField
                        fullWidth
                        label="Maximum Service Radius (km)"
                        type="number"
                        value={maxServiceRadius}
                        onChange={(e) => setMaxServiceRadius(e.target.value)}
                        variant="outlined"
                        inputProps={{ min: 1 }}
                        error={platformIssues.some((issue) => issue.includes('radius'))}
                        helperText="> 0"
                        InputProps={{
                          endAdornment: (
                            <InputAdornment position="end">
                              <InfoTooltip label="How far providers can travel for bookings." />
                            </InputAdornment>
                          ),
                        }}
                      />
                    </Stack>
                  </Stack>
                </CardContent>
              </TabPanel>

              {/* Notifications Tab */}
              <TabPanel value={tabValue} index={1}>
                <CardContent>
                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Notification Preferences
                  </Typography>
                  <List>
                    <ListItem>
                      <ListItemText
                        primary="Email Notifications"
                        secondary="Receive notifications via email"
                      />
                      <ListItemSecondaryAction>
                        <Switch
                          edge="end"
                          checked={emailNotifications}
                          onChange={(e) => setEmailNotifications(e.target.checked)}
                        />
                      </ListItemSecondaryAction>
                    </ListItem>
                    <Divider />
                    <ListItem>
                      <ListItemText
                        primary="SMS Notifications"
                        secondary="Receive SMS alerts for important updates"
                      />
                      <ListItemSecondaryAction>
                        <Switch
                          edge="end"
                          checked={smsNotifications}
                          onChange={(e) => setSmsNotifications(e.target.checked)}
                        />
                      </ListItemSecondaryAction>
                    </ListItem>
                    <Divider />
                    <ListItem>
                      <ListItemText
                        primary="Push Notifications"
                        secondary="Browser push notifications for real-time updates"
                      />
                      <ListItemSecondaryAction>
                        <Switch
                          edge="end"
                          checked={pushNotifications}
                          onChange={(e) => setPushNotifications(e.target.checked)}
                        />
                      </ListItemSecondaryAction>
                    </ListItem>
                    <Divider />
                    <ListItem>
                      <ListItemText
                        primary="New Booking Alerts"
                        secondary="Get notified when new bookings are placed"
                      />
                      <ListItemSecondaryAction>
                        <Switch
                          edge="end"
                          checked={bookingAlerts}
                          onChange={(e) => setBookingAlerts(e.target.checked)}
                        />
                      </ListItemSecondaryAction>
                    </ListItem>
                  </List>

                  <Divider sx={{ my: 4 }} />

                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Alert Categories
                  </Typography>
                  <Stack direction="row" spacing={1} flexWrap="wrap" useFlexGap>
                    <Chip label="New Bookings" color="primary" />
                    <Chip label="Cancellations" color="warning" />
                    <Chip label="Provider Verification" color="info" />
                    <Chip label="Payment Issues" color="error" />
                    <Chip label="Customer Support" color="success" />
                  </Stack>
                </CardContent>
              </TabPanel>

              {/* Security Tab */}
              <TabPanel value={tabValue} index={2}>
                <CardContent>
                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Security Settings
                  </Typography>
                  <List>
                    <ListItem>
                      <ListItemText
                        primary="Two-Factor Authentication"
                        secondary="Add an extra layer of security to your account"
                      />
                      <ListItemSecondaryAction>
                        <Switch
                          edge="end"
                          checked={twoFactorAuth}
                          onChange={(e) => setTwoFactorAuth(e.target.checked)}
                        />
                      </ListItemSecondaryAction>
                    </ListItem>
                  </List>

                  <Divider sx={{ my: 3 }} />

                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Session Management
                  </Typography>
                  <Stack spacing={3} sx={{ maxWidth: { md: '50%' } }}>
                    <TextField
                      fullWidth
                      label="Session Timeout (minutes)"
                      type="number"
                      value={sessionTimeout}
                      onChange={(e) => setSessionTimeout(e.target.value)}
                      variant="outlined"
                    />
                  </Stack>

                  <Divider sx={{ my: 4 }} />

                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Change Password
                  </Typography>
                  <Stack spacing={3}>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                      <TextField
                        fullWidth
                        label="Current Password"
                        type="password"
                        variant="outlined"
                      />
                      <TextField
                        fullWidth
                        label="New Password"
                        type="password"
                        variant="outlined"
                      />
                    </Stack>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                      <TextField
                        fullWidth
                        label="Confirm New Password"
                        type="password"
                        variant="outlined"
                      />
                      <Button variant="contained" color="primary" fullWidth sx={{ height: 56 }}>
                        Update Password
                      </Button>
                    </Stack>
                  </Stack>

                  <Divider sx={{ my: 4 }} />

                  <Typography variant="h6" sx={{ mb: 2, fontWeight: 600, color: 'error.main' }}>
                    Danger Zone
                  </Typography>
                  <Alert severity="warning" sx={{ mb: 2 }}>
                    These actions are irreversible. Please be certain before proceeding.
                  </Alert>
                  <Button variant="outlined" color="error">
                    Clear All Session Data
                  </Button>
                </CardContent>
              </TabPanel>

              {/* Appearance Tab */}
              <TabPanel value={tabValue} index={3}>
                <CardContent>
                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Theme & Display
                  </Typography>
                  <List>
                    <ListItem>
                      <ListItemText
                        primary="Dark Mode"
                        secondary="Use dark theme for the admin panel"
                      />
                      <ListItemSecondaryAction>
                        <Switch
                          edge="end"
                          checked={mode === 'dark'}
                          onChange={(e) => handleDarkModeToggle(e.target.checked)}
                        />
                      </ListItemSecondaryAction>
                    </ListItem>
                    <Divider />
                    <ListItem>
                      <ListItemText
                        primary="Christmas Theme"
                        secondary="Enable festive header & visuals"
                      />
                      <ListItemSecondaryAction>
                        <Switch
                          edge="end"
                          checked={seasonalTheme === 'christmas'}
                          onChange={(e) => setSeasonalTheme(e.target.checked ? 'christmas' : 'standard')}
                        />
                      </ListItemSecondaryAction>
                    </ListItem>
                    <ListItem>
                      <ListItemText
                        primary="Snowfall Effect"
                        secondary="Show falling snow/elements"
                      />
                      <ListItemSecondaryAction>
                        <Switch
                          edge="end"
                          checked={snowEnabled}
                          onChange={(e) => setSnowEnabled(e.target.checked)}
                        />
                      </ListItemSecondaryAction>
                    </ListItem>
                  </List>

                  <Divider sx={{ my: 3 }} />

                  <Typography variant="h6" sx={{ mb: 3, fontWeight: 600 }}>
                    Language & Region
                  </Typography>
                  <Stack spacing={3}>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                      <TextField
                        fullWidth
                        select
                        label="Language"
                        value={language}
                        onChange={(e) => setLanguage(e.target.value)}
                        variant="outlined"
                        inputProps={{
                          title: "Language",
                          id: "language-select",
                          "aria-label": "Language"
                        }}
                        SelectProps={{
                          native: true,
                        }}
                      >
                        <option value="English">English</option>
                        <option value="Hindi">Hindi</option>
                        <option value="Kannada">Kannada</option>
                        <option value="Tamil">Tamil</option>
                        <option value="Telugu">Telugu</option>
                      </TextField>
                      <TextField
                        fullWidth
                        select
                        label="Time Zone"
                        value={timeZone}
                        onChange={(e) => setTimeZone(e.target.value)}
                        variant="outlined"
                        inputProps={{
                          title: "Time Zone",
                          id: "timezone-select",
                          "aria-label": "Time Zone"
                        }}
                        SelectProps={{
                          native: true,
                        }}
                      >
                        <option value="IST">IST (GMT+5:30)</option>
                        <option value="UTC">UTC</option>
                        <option value="PST">PST (GMT-8)</option>
                        <option value="EST">EST (GMT-5)</option>
                      </TextField>
                    </Stack>
                    <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                      <TextField
                        fullWidth
                        select
                        label="Currency"
                        value={currency}
                        onChange={(e) => setCurrency(e.target.value)}
                        variant="outlined"
                        inputProps={{
                          title: "Currency",
                          id: "currency-select",
                          "aria-label": "Currency"
                        }}
                        SelectProps={{
                          native: true,
                        }}
                      >
                        <option value="INR">₹ INR (Rupee)</option>
                      </TextField>
                      <TextField
                        fullWidth
                        select
                        label="Date Format"
                        value={dateFormat}
                        onChange={(e) => setDateFormat(e.target.value)}
                        variant="outlined"
                        inputProps={{
                          title: "Date Format",
                          id: "date-format-select",
                          "aria-label": "Date Format"
                        }}
                        SelectProps={{
                          native: true,
                        }}
                      >
                        <option value="DD/MM/YYYY">DD/MM/YYYY</option>
                        <option value="MM/DD/YYYY">MM/DD/YYYY</option>
                        <option value="YYYY-MM-DD">YYYY-MM-DD</option>
                      </TextField>
                    </Stack>
                  </Stack>
                </CardContent>
              </TabPanel>
            </Card>
          </Grid>
          <Grid size={{ xs: 12, lg: 4, xl: 3 }}>
            <SettingsInsightsPanel settings={currentSettings} loading={loading} syncSource={syncSource} />
          </Grid>
        </Grid>
      </Box>
    </DashboardLayout >
  );
}

function SettingsInsightsPanel({ settings, loading, syncSource }: { settings: SystemSettings; loading: boolean; syncSource: 'remote' | 'cache' | 'demo' | 'firestore' }) {
  const enabledChannels = Object.values(settings.notifications).filter(Boolean).length;
  const localeSummary = `${settings.localization.language.toUpperCase()} · ${settings.localization.timeZone}`;
  const platformSummary = `${settings.platform.serviceCommission}% commission · ₹${settings.platform.minBookingAmount.toLocaleString()}`;
  const sessionCopy = `${settings.security.sessionTimeout} min timeout`;

  return (
    <Stack spacing={3}>
      <Card>
        <CardHeader title="Sync" subheader="Where settings are stored" action={<SyncChip source={syncSource} size="small" />} />
        <CardContent>
          {loading ? (
            <Skeleton variant="rounded" height={64} />
          ) : (
            <Stack spacing={1.5}>
              <Typography variant="body2" color="text.secondary">
                Settings are {syncSource === 'remote' ? 'kept in the API and cached locally.' : 'cached locally and will sync once connectivity returns.'}
              </Typography>
              <Stack direction="row" spacing={1} flexWrap="wrap" useFlexGap>
                <Chip size="small" icon={<ThemeIcon fontSize="small" />} label={settings.localization.language.toUpperCase()} />
                <Chip size="small" icon={<BoltIcon fontSize="small" />} label={`${settings.security.sessionTimeout}m session`} />
                <Chip size="small" icon={<NotificationsIcon fontSize="small" />} label={`${enabledChannels}/4 alerts`} />
              </Stack>
            </Stack>
          )}
        </CardContent>
      </Card>

      <ShadcnCallout
        title="UX refresh active"
        description="Smooth scrolling and gradient tooltips are live. Hover the info badges on policy fields to see guardrails."
        icon={<BoltIcon fontSize="small" />}
        badge="Visual upgrade"
        tone="info"
      />

      <Card>
        <CardHeader title="Settings Snapshot" subheader="Overview of top controls" />
        <CardContent>
          {loading ? (
            <Stack spacing={2}>
              <Skeleton variant="rounded" height={56} />
              <Skeleton variant="rounded" height={56} />
              <Skeleton variant="rounded" height={56} />
            </Stack>
          ) : (
            <Stack spacing={2}>
              <InsightStat label="Comms Coverage" value={`${enabledChannels}/4`} helper="Channels enabled" />
              <InsightStat label="Platform Policy" value={platformSummary} helper="Revenue & booking floor" />
              <InsightStat label="Security Posture" value={settings.security.twoFactorAuth ? '2FA enabled' : '2FA pending'} helper={sessionCopy} />
              <Divider />
              <Stack direction="row" spacing={1} flexWrap="wrap" useFlexGap>
                <Chip size="small" color={settings.security.twoFactorAuth ? 'success' : 'warning'} label={settings.security.twoFactorAuth ? 'Secure access' : 'Enable 2FA'} />
                <Chip size="small" color="info" label={localeSummary} />
                <Chip size="small" color={settings.notifications.push ? 'primary' : 'default'} label={settings.notifications.push ? 'Push live' : 'Push off'} />
              </Stack>
            </Stack>
          )}
        </CardContent>
      </Card>
    </Stack>
  );
}

function InsightStat({ label, value, helper }: { label: string; value: React.ReactNode; helper: string }) {
  return (
    <Box sx={{ p: 2, borderRadius: 2, border: (theme) => `1px solid ${theme.palette.divider}` }}>
      <Typography variant="body2" color="text.secondary">
        {label}
      </Typography>
      <Typography variant="subtitle1" sx={{ fontWeight: 600 }}>
        {value}
      </Typography>
      <Typography variant="caption" color="text.secondary">
        {helper}
      </Typography>
    </Box>
  );
}

function SyncChip({ source, size = 'medium' }: { source: 'remote' | 'cache' | 'demo' | 'firestore'; size?: ChipProps['size'] }) {
  const getVisuals = (): { label: string; color: ChipProps['color']; icon: React.ReactElement } => {
    if (source === 'firestore') {
      return { label: 'Firestore live', color: 'success', icon: <CloudDoneIcon fontSize="small" /> };
    }
    if (source === 'remote') {
      return { label: 'Live API', color: 'success', icon: <CloudDoneIcon fontSize="small" /> };
    }
    if (source === 'cache') {
      return { label: 'Cached', color: 'info', icon: <CloudOffIcon fontSize="small" /> };
    }
    return { label: 'Demo mode', color: 'warning', icon: <CloudOffIcon fontSize="small" /> };
  };

  const visuals = getVisuals();

  return (
    <Chip
      size={size}
      icon={visuals.icon}
      label={visuals.label}
      color={visuals.color}
      variant="outlined"
    />
  );
}
