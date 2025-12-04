'use client';

import React, { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useThemeMode } from '@/contexts/ThemeContext';
import {
  Box,
  Card,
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
} from '@mui/material';
import {
  Save as SaveIcon,
  Notifications as NotificationsIcon,
  Security as SecurityIcon,
  Language as LanguageIcon,
  Palette as PaletteIcon,
  Email as EmailIcon,
  Phone as PhoneIcon,
  ArrowBack as ArrowBackIcon,
} from '@mui/icons-material';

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

  useEffect(() => {
    loadSettings();
  }, []);

  const loadSettings = async () => {
    try {
      setLoading(true);
      const settings = await import('@/services/userService').then(m => m.SettingsService.getSettings());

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

  const handleSave = async () => {
    try {
      setSaving(true);
      setError(null);

      const { SettingsService } = await import('@/services/userService');

      await SettingsService.updateSettings({
        company: {
          name: companyName,
          email: companyEmail,
          phone: companyPhone,
          address: companyAddress,
          businessHours: businessHours,
        },
        platform: {
          serviceCommission: Number(serviceCommission),
          minBookingAmount: Number(minBookingAmount),
          cancellationCharge: Number(cancellationCharge),
          maxServiceRadius: Number(maxServiceRadius),
        },
        notifications: {
          email: emailNotifications,
          sms: smsNotifications,
          push: pushNotifications,
          bookingAlerts: bookingAlerts,
        },
        security: {
          twoFactorAuth: twoFactorAuth,
          sessionTimeout: Number(sessionTimeout),
        },
        localization: {
          language,
          timeZone,
          currency,
          dateFormat,
        },
      });

      setSaveSuccess(true);
      setTimeout(() => setSaveSuccess(false), 3000);
    } catch (err) {
      console.error('Failed to save settings:', err);
      setError('Failed to save settings. Please try again.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <Box sx={{ p: 3 }}>
      <Box
        sx={{
          mb: 3,
          display: 'flex',
          flexDirection: { xs: 'column', sm: 'row' },
          alignItems: { xs: 'flex-start', sm: 'center' },
          justifyContent: 'space-between',
          gap: 2,
        }}
      >
        <Stack direction="row" spacing={2} alignItems="center">
          <Button
            variant="outlined"
            startIcon={<ArrowBackIcon />}
            onClick={handleBack}
          >
            Back
          </Button>
          <Typography variant="h4" sx={{ fontWeight: 600 }}>
            Settings
          </Typography>
        </Stack>
        <Button
          variant="contained"
          startIcon={<SaveIcon />}
          onClick={handleSave}
          size="large"
        >
          Save Changes
        </Button>
      </Box>

      {saveSuccess && (
        <Alert severity="success" sx={{ mb: 3 }}>
          Settings saved successfully!
        </Alert>
      )}

      {error && (
        <Alert severity="error" sx={{ mb: 3 }}>
          {error}
        </Alert>
      )}

      <Card>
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
            <Stack spacing={3}>
              <Stack direction={{ xs: 'column', md: 'row' }} spacing={3}>
                <TextField
                  fullWidth
                  label="Service Commission (%)"
                  type="number"
                  value={serviceCommission}
                  onChange={(e) => setServiceCommission(e.target.value)}
                  variant="outlined"
                />
                <TextField
                  fullWidth
                  label="Minimum Booking Amount (₹)"
                  type="number"
                  value={minBookingAmount}
                  onChange={(e) => setMinBookingAmount(e.target.value)}
                  variant="outlined"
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
                />
                <TextField
                  fullWidth
                  label="Maximum Service Radius (km)"
                  type="number"
                  value={maxServiceRadius}
                  onChange={(e) => setMaxServiceRadius(e.target.value)}
                  variant="outlined"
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
    </Box>
  );
}
