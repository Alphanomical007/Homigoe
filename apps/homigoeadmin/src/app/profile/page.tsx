'use client';

import React, { useCallback, useEffect, useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import Grid from "@mui/material/Grid";
import {
  Alert,
  Avatar,
  Box,
  Button,
  Card,
  CardContent,
  CardHeader,
  Chip,
  CircularProgress,
  Divider,
  IconButton,
  LinearProgress,
  MenuItem,
  Stack,
  Switch,
  TextField,
  Tooltip,
  Typography,
  ChipProps,
} from "@mui/material";
import {
  ArrowBack as ArrowBackIcon,
  Save as SaveIcon,
  Refresh as RefreshIcon,
  Undo as UndoIcon,
  Upload as UploadIcon,
  Link as LinkIcon,
  Edit as EditIcon,
  Work as WorkIcon,
  LocationOn as LocationIcon,
  Phone as PhoneIcon,
  Email as EmailIcon,
  CloudDone as CloudDoneIcon,
  CloudOff as CloudOffIcon,
  CheckCircle as CheckCircleIcon,
  Schedule as ScheduleIcon,
} from "@mui/icons-material";
import { AdminProfile, AdminProfileService } from "@/services/userService";
import { db } from "@/lib/firebase";
import { doc, onSnapshot, setDoc } from "firebase/firestore";
import { ShadcnCallout } from "@/components/ui/ShadcnCallout";
import { InfoTooltip } from "@/components/ui/InfoTooltip";

const digestOptions: Array<{ label: string; value: AdminProfile["preferences"]["digestSchedule"] }> = [
  { label: "Daily", value: "daily" },
  { label: "Weekly", value: "weekly" },
  { label: "Monthly", value: "monthly" },
];

export default function ProfilePage() {
  const router = useRouter();
  const [profile, setProfile] = useState<AdminProfile | null>(null);
  const [formData, setFormData] = useState<AdminProfile | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [syncSource, setSyncSource] = useState<"remote" | "cache" | "firestore">("remote");
  const [missingRealtimeDoc, setMissingRealtimeDoc] = useState(false);
  const [isEditing, setIsEditing] = useState(false);

  const loadProfile = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await AdminProfileService.getProfile();
      const source = (data as AdminProfile & { __source?: "remote" | "cache" }).__source ?? "remote";
      setProfile(data);
      setFormData(data);
      setSyncSource(source);
    } catch (err) {
      console.error("Failed to load profile", err);
      setError("Unable to load profile details. Please try again.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadProfile();
  }, [loadProfile]);

  useEffect(() => {
    if (!db) {
      return undefined;
    }

    const ref = doc(db, "adminProfiles", "default");
    const unsub = onSnapshot(ref, (snap) => {
      if (!snap.exists()) {
        setMissingRealtimeDoc(true);
        return;
      }
      setMissingRealtimeDoc(false);
      const data = snap.data();
      if (!data) return;
      const merged = data as AdminProfile;
      setProfile(merged);
      setFormData(merged);
      setSyncSource("firestore");
    }, (err) => {
      console.warn("Realtime profile listener failed, fallback to API:", err);
    });

    return () => unsub();
  }, []);

  const isDirty = useMemo(() => {
    if (!profile || !formData) {
      return false;
    }
    return JSON.stringify(profile) !== JSON.stringify(formData);
  }, [profile, formData]);

  const handleBack = () => {
    if (typeof window !== "undefined" && window.history.length > 1) {
      router.back();
    } else {
      router.push("/dashboard");
    }
  };

  const updateForm = (updater: (prev: AdminProfile) => AdminProfile) => {
    setFormData((prev) => (prev ? updater(prev) : prev));
  };

  const handleBasicChange = (field: keyof AdminProfile, value: string) => {
    updateForm((prev) => ({
      ...prev,
      [field]: value,
    }));
  };

  const handleLinkChange = (field: keyof AdminProfile["links"], value: string) => {
    updateForm((prev) => ({
      ...prev,
      links: {
        ...prev.links,
        [field]: value,
      },
    }));
  };

  const handleNotificationToggle = (field: keyof AdminProfile["preferences"]["notifications"], value: boolean) => {
    updateForm((prev) => ({
      ...prev,
      preferences: {
        ...prev.preferences,
        notifications: {
          ...prev.preferences.notifications,
          [field]: value,
        },
      },
    }));
  };

  const handlePreferenceChange = (field: keyof AdminProfile["preferences"], value: string) => {
    updateForm((prev) => ({
      ...prev,
      preferences: {
        ...prev.preferences,
        [field]: value,
      },
    }));
  };

  const handlePhotoUpload = async (event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    if (!file) {
      return;
    }

    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === "string") {
        handleBasicChange("photoUrl", reader.result);
      }
    };
    reader.readAsDataURL(file);
  };

  const handleReset = () => {
    if (profile) {
      setFormData(profile);
      setSuccess(null);
    }
  };

  const handleRefresh = () => {
    loadProfile();
  };

  const handleSave = async () => {
    if (!formData) {
      return;
    }

    try {
      setSaving(true);
      setError(null);
      setSuccess(null);
      const updated = await AdminProfileService.updateProfile(formData);
      const source = (updated as AdminProfile & { __source?: "remote" | "cache" | "firestore" }).__source ?? "remote";
      setProfile(updated);
      setFormData(updated);

      if (db) {
        const ref = doc(db, "adminProfiles", "default");
        await setDoc(ref, updated, { merge: true });
        setSyncSource("firestore");
      } else {
        setSyncSource(source);
      }
      setSuccess("Profile updated successfully.");
    } catch (err) {
      console.error("Failed to update profile", err);
      setError("Failed to save profile. Please try again.");
    } finally {
      setSaving(false);
    }
  };

  const syncTone: "info" | "success" | "warn" = syncSource === "firestore" ? "success" : syncSource === "remote" ? "info" : "warn";
  const syncBadge = syncSource === "firestore" ? "Live" : syncSource === "remote" ? "API" : "Cached";
  const syncDescription = syncSource === "firestore"
    ? "Profile is streaming live from Firestore and auto-updates here."
    : syncSource === "remote"
      ? "Profile is coming from the API with local cache ready."
      : "You are viewing cached data; save once back online to resync.";

  if (loading && !formData) {
    return (
      <Box sx={{ p: 4, display: "flex", justifyContent: "center" }}>
        <CircularProgress />
      </Box>
    );
  }

  return (
    <Box sx={{ p: 3 }}>
      <Stack direction={{ xs: "column", md: "row" }} justifyContent="space-between" alignItems={{ xs: "flex-start", md: "center" }} spacing={2} sx={{ mb: 3 }}>
        <Stack direction="row" spacing={2} alignItems="center">
          <Button startIcon={<ArrowBackIcon />} onClick={handleBack} variant="outlined">
            Back
          </Button>
          <Box>
            <Typography variant="h4" sx={{ fontWeight: 600 }}>
              Admin Profile
            </Typography>
            {formData?.title && (
              <Typography variant="subtitle1" color="text.secondary">
                {formData.title}
              </Typography>
            )}
          </Box>
        </Stack>
        <Stack direction={{ xs: "column", sm: "row" }} spacing={1.5} alignItems={{ xs: "stretch", sm: "center" }}>
          <Button startIcon={<RefreshIcon />} onClick={handleRefresh} variant="outlined" disabled={loading}>
            Refresh
          </Button>
          <Button startIcon={<UndoIcon />} onClick={handleReset} variant="outlined" color="warning" disabled={!isDirty}>
            Reset
          </Button>
          <Button startIcon={<SaveIcon />} onClick={handleSave} variant="contained" disabled={!isDirty || saving}>
            {saving ? "Saving..." : "Save Changes"}
          </Button>
        </Stack>
      </Stack>

      <Box sx={{ mb: 2 }}>
        <ShadcnCallout
          title="Realtime profile"
          description={syncDescription}
          icon={<CloudDoneIcon fontSize="small" />}
          badge={`${syncBadge} sync`}
          tone={syncTone}
        />
      </Box>

      <Stack direction={{ xs: "column", md: "row" }} spacing={1} sx={{ mb: 2 }} flexWrap="wrap" useFlexGap>
        <SyncChip source={syncSource} />
        <Chip icon={<CheckCircleIcon fontSize="small" />} label={`${computeProfileCompletion(formData ?? profile)}% complete`} color="success" variant="outlined" />
        <Chip icon={<ScheduleIcon fontSize="small" />} label={`Digest: ${formData?.preferences?.digestSchedule ?? "daily"}`} variant="outlined" />
        <Chip icon={<EmailIcon fontSize="small" />} label={`Channels: ${Object.values(formData?.preferences?.notifications ?? {}).filter(Boolean).length}/4`} variant="outlined" />
      </Stack>

      {success && (
        <Alert severity="success" sx={{ mb: 2 }}>
          {success}
        </Alert>
      )}

      {error && (
        <Alert severity="error" sx={{ mb: 2 }}>
          {error}
        </Alert>
      )}

      {saving && <LinearProgress sx={{ mb: 2 }} />}

      {missingRealtimeDoc && (
        <Alert severity="info" sx={{ mb: 2 }}>
          Firestore realtime doc <code>adminProfiles/default</code> not found. Save once to create it and enable live sync.
        </Alert>
      )}

      <Grid container spacing={3}>
        <Grid size={{ xs: 12, md: 4 }}>
          <Stack spacing={3}>
            <Card>
              <CardContent>
                <Stack spacing={2} alignItems="center">
                  <Box sx={{ position: "relative" }}>
                    <Avatar src={formData?.photoUrl} alt={formData?.displayName} sx={{ width: 112, height: 112, fontSize: 48 }}>
                      {formData?.displayName?.charAt(0) ?? "A"}
                    </Avatar>
                    <Tooltip title="Upload new photo">
                      <IconButton component="label" size="small" sx={{ position: "absolute", bottom: 0, right: 0, bgcolor: "background.paper", boxShadow: 1 }}>
                        <UploadIcon fontSize="small" />
                        <input type="file" accept="image/*" hidden onChange={handlePhotoUpload} />
                      </IconButton>
                    </Tooltip>
                  </Box>
                  <Box textAlign="center">
                    <Typography variant="h6">{formData?.displayName}</Typography>
                    <Typography variant="body2" color="text.secondary">
                      {formData?.title}
                    </Typography>
                  </Box>
                  <Divider flexItem />
                  <Stack spacing={1} sx={{ width: "100%" }}>
                    <Stack direction="row" spacing={1} alignItems="center">
                      <EmailIcon fontSize="small" color="action" />
                      <Typography variant="body2">{formData?.email}</Typography>
                    </Stack>
                    <Stack direction="row" spacing={1} alignItems="center">
                      <PhoneIcon fontSize="small" color="action" />
                      <Typography variant="body2">{formData?.phone}</Typography>
                    </Stack>
                    <Stack direction="row" spacing={1} alignItems="center">
                      <LocationIcon fontSize="small" color="action" />
                      <Typography variant="body2">{formData?.location}</Typography>
                    </Stack>
                  </Stack>
                </Stack>
              </CardContent>
            </Card>

            <Card>
              <CardHeader
                title={
                  <Stack direction="row" spacing={1} alignItems="center">
                    <Typography variant="subtitle1">Availability</Typography>
                    <InfoTooltip label="Let teammates know when you are reachable." />
                  </Stack>
                }
                subheader="How team sees your status"
                action={<WorkIcon color="action" />}
              />
              <CardContent>
                <Chip label={formData?.availability ?? "online"} color="primary" variant="outlined" sx={{ textTransform: "capitalize" }} />
                <Typography variant="body2" color="text.secondary" sx={{ mt: 2 }}>
                  Use the availability selector on the right to let everyone know when you are reachable.
                </Typography>
              </CardContent>
            </Card>

            <Card>
              <CardHeader
                title={
                  <Stack direction="row" spacing={1} alignItems="center">
                    <Typography variant="subtitle1">Notifications</Typography>
                    <InfoTooltip label="Toggle which channels you want for admin alerts." />
                  </Stack>
                }
                subheader="Quick overview"
                action={<EditIcon color="action" />}
              />
              <CardContent>
                <Stack spacing={1}>
                  {formData && formData.preferences?.notifications && Object.entries(formData.preferences.notifications).map(([key, value]) => (
                    <Stack direction="row" alignItems="center" justifyContent="space-between" key={key}>
                      <Typography variant="body2" sx={{ textTransform: "capitalize" }}>
                        {key}
                      </Typography>
                      <Switch checked={value} onChange={(event) => handleNotificationToggle(key as keyof AdminProfile["preferences"]["notifications"], event.target.checked)} />
                    </Stack>
                  ))}
                </Stack>
              </CardContent>
            </Card>

            <Card>
              <CardHeader title="Links" subheader="Public contact points" action={<LinkIcon color="action" />} />
              <CardContent>
                <Stack spacing={2}>
                  <TextField label="Website" value={formData?.links?.website ?? ""} onChange={(event) => handleLinkChange("website", event.target.value)} fullWidth size="small" />
                  <TextField label="LinkedIn" value={formData?.links?.linkedin ?? ""} onChange={(event) => handleLinkChange("linkedin", event.target.value)} fullWidth size="small" />
                  <TextField label="Twitter" value={formData?.links?.twitter ?? ""} onChange={(event) => handleLinkChange("twitter", event.target.value)} fullWidth size="small" />
                </Stack>
              </CardContent>
            </Card>
          </Stack>
        </Grid>

        <Grid size={{ xs: 12, md: 8 }}>
          <Stack spacing={3}>
            <ProfileHealthCard
              syncSource={syncSource}
              completion={computeProfileCompletion(formData ?? profile)}
              notificationsOn={Object.values(formData?.preferences.notifications ?? {}).filter(Boolean).length}
              updatedAt={formData?.lastUpdated ?? profile?.lastUpdated}
              updatedBy={formData?.updatedBy ?? profile?.updatedBy}
            />
            <Card>
              <CardHeader title="Personal Details" subheader="Visible to the Homigoe team" />
              <Divider />
              <CardContent>
                <Grid container spacing={3}>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField label="Full Name" value={formData?.displayName ?? ""} onChange={(event) => handleBasicChange("displayName", event.target.value)} fullWidth required />
                  </Grid>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField label="Title" value={formData?.title ?? ""} onChange={(event) => handleBasicChange("title", event.target.value)} fullWidth />
                  </Grid>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField label="Email" value={formData?.email ?? ""} onChange={(event) => handleBasicChange("email", event.target.value)} fullWidth type="email" InputProps={{ startAdornment: <EmailIcon sx={{ mr: 1, color: "action.active" }} /> }} />
                  </Grid>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField label="Phone" value={formData?.phone ?? ""} onChange={(event) => handleBasicChange("phone", event.target.value)} fullWidth InputProps={{ startAdornment: <PhoneIcon sx={{ mr: 1, color: "action.active" }} /> }} />
                  </Grid>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField label="Location" value={formData?.location ?? ""} onChange={(event) => handleBasicChange("location", event.target.value)} fullWidth InputProps={{ startAdornment: <LocationIcon sx={{ mr: 1, color: "action.active" }} /> }} />
                  </Grid>
                  <Grid size={12}>
                    <TextField label="Short Bio" value={formData?.bio ?? ""} onChange={(event) => handleBasicChange("bio", event.target.value)} multiline rows={4} fullWidth />
                  </Grid>
                </Grid>
              </CardContent>
            </Card>

            <Card>
              <CardHeader title="Availability & Preferences" subheader="Controls how reminders reach you" />
              <Divider />
              <CardContent>
                <Grid container spacing={3}>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField label="Availability" value={formData?.availability ?? ""} onChange={(event) => handleBasicChange("availability", event.target.value)} helperText="Examples: online, in meetings, traveling" fullWidth />
                  </Grid>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField select label="Digest Schedule" value={formData?.preferences?.digestSchedule ?? "daily"} onChange={(event) => handlePreferenceChange("digestSchedule", event.target.value)} fullWidth>
                      {digestOptions.map((option) => (
                        <MenuItem key={option.value} value={option.value}>
                          {option.label}
                        </MenuItem>
                      ))}
                    </TextField>
                  </Grid>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField label="Primary Language" value={formData?.preferences?.language ?? ""} onChange={(event) => handlePreferenceChange("language", event.target.value)} fullWidth />
                  </Grid>
                  <Grid size={{ xs: 12, md: 6 }}>
                    <TextField label="Timezone" value={formData?.preferences?.timezone ?? ""} onChange={(event) => handlePreferenceChange("timezone", event.target.value)} fullWidth />
                  </Grid>
                </Grid>
              </CardContent>
            </Card>

            <Card>
              <CardHeader title="Activity Snapshot" subheader="Autosync from profile service" />
              <Divider />
              <CardContent>
                <Grid container spacing={3}>
                  <Grid size={{ xs: 12, md: 4 }}>
                    <SnapshotStat label="Notifications" value={Object.values(formData?.preferences?.notifications ?? {}).filter(Boolean).length} helper="channels enabled" />
                  </Grid>
                  <Grid size={{ xs: 12, md: 4 }}>
                    <SnapshotStat label="Links" value={Object.values(formData?.links ?? {}).filter(Boolean).length} helper="public profiles" />
                  </Grid>
                  <Grid size={{ xs: 12, md: 4 }}>
                    <SnapshotStat label="Last Updated" value={formData?.lastUpdated ? new Date(formData.lastUpdated).toLocaleDateString() : "Just now"} helper={formData?.updatedBy ? `by ${formData.updatedBy}` : "Automatic"} />
                  </Grid>
                </Grid>
              </CardContent>
            </Card>
          </Stack>
        </Grid>
      </Grid>
    </Box>
  );
}

function SnapshotStat({ label, value, helper }: { label: string; value: React.ReactNode; helper: string }) {
  return (
    <Box sx={{ p: 2, borderRadius: 2, bgcolor: "action.hover", border: (theme) => `1px solid ${theme.palette.divider}` }}>
      <Typography variant="body2" color="text.secondary">
        {label}
      </Typography>
      <Typography variant="h5" sx={{ fontWeight: 600, color: 'text.primary', my: 0.5 }}>
        {value}
      </Typography>
      <Typography variant="caption" color="text.secondary">
        {helper}
      </Typography>
    </Box>
  );
}

function computeProfileCompletion(profile?: AdminProfile | null): number {
  if (!profile) {
    return 0;
  }

  const fields = [
    profile.displayName,
    profile.title,
    profile.email,
    profile.phone,
    profile.location,
    profile.bio,
    profile.availability,
    profile.links?.website,
    profile.links?.linkedin,
    profile.links?.twitter,
  ];

  const filled = fields.filter((field) => Boolean(field && String(field).trim().length > 0)).length;
  return Math.min(100, Math.round((filled / fields.length) * 100));
}

function ProfileHealthCard({
  syncSource,
  completion,
  notificationsOn,
  updatedAt,
  updatedBy,
}: {
  syncSource: "remote" | "cache" | "firestore";
  completion: number;
  notificationsOn: number;
  updatedAt?: string;
  updatedBy?: string;
}) {
  const updatedLabel = updatedAt ? new Date(updatedAt).toLocaleString() : "Not synced yet";

  return (
    <Card>
      <CardHeader title="Profile Health" subheader="Sync status and completeness" action={<SyncChip source={syncSource} size="small" />} />
      <CardContent>
        <Stack spacing={2}>
          <Box>
            <Typography variant="body2" color="text.secondary" sx={{ mb: 0.5 }}>
              Completeness
            </Typography>
            <LinearProgress variant="determinate" value={completion} sx={{ borderRadius: 2 }} />
            <Typography variant="caption" color="text.secondary">
              {completion}% fields filled
            </Typography>
          </Box>

          <Stack direction="row" spacing={1} flexWrap="wrap" useFlexGap>
            <Chip icon={<CheckCircleIcon fontSize="small" />} label={`${notificationsOn}/4 notifications on`} size="small" color={notificationsOn >= 3 ? "success" : "warning"} variant="outlined" />
            <Chip icon={<ScheduleIcon fontSize="small" />} label={updatedLabel} size="small" variant="outlined" />
            {updatedBy && <Chip icon={<EmailIcon fontSize="small" />} label={`Updated by ${updatedBy}`} size="small" variant="outlined" />}
          </Stack>
        </Stack>
      </CardContent>
    </Card>
  );
}

function SyncChip({ source, size = "medium" }: { source: "remote" | "cache" | "firestore"; size?: ChipProps["size"] }) {
  const visuals = (): { label: string; color: ChipProps["color"]; icon: React.ReactElement } => {
    if (source === "firestore") {
      return { label: "Firestore live", color: "success", icon: <CloudDoneIcon fontSize="small" /> };
    }
    if (source === "remote") {
      return { label: "Live API", color: "success", icon: <CloudDoneIcon fontSize="small" /> };
    }
    if (source === "cache") {
      return { label: "Cached", color: "info", icon: <CloudOffIcon fontSize="small" /> };
    }
    return { label: "Offline", color: "warning", icon: <CloudOffIcon fontSize="small" /> };
  };

  const { label, color, icon } = visuals();

  return <Chip size={size} icon={icon} label={label} color={color} variant="outlined" />;
}
