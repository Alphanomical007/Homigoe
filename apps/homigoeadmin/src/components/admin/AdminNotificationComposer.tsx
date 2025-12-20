"use client";

import React, { useCallback, useEffect, useMemo, useState } from "react";
import {
  Alert,
  Box,
  Button,
  Chip,
  Container,
  FormHelperText,
  Paper,
  Stack,
  TextField,
  Typography,
  useTheme,
  alpha,
  IconButton,
  InputAdornment,
} from "@mui/material";
import {
  AdminBroadcastPayload,
  AdminNotificationAudience,
  AdminNotificationService,
} from "@/services/adminNotificationService";

import {
  Bolt,
  CheckCircle,
  CloudDone,
  Code as CodeIcon,
  Groups,
  Person,
  Send,
  Work,
  Refresh,
} from "@mui/icons-material";
import { collection, limit, onSnapshot, orderBy, query, Timestamp } from "firebase/firestore";
import { db } from "@/lib/firebase";

const DEFAULT_AUDIENCE: AdminNotificationAudience[] = ["providers"];

interface BroadcastResult {
  delivered: number;
  audience: AdminNotificationAudience[];
}

interface LiveNotification {
  id: string;
  title: string;
  body: string;
  target: string;
  createdAt?: Date | null;
}

const buildPayload = (
  title: string,
  body: string,
  audience: AdminNotificationAudience[],
  metadata: Record<string, unknown> | undefined,
): AdminBroadcastPayload => {
  if (!title.trim() || !body.trim()) {
    throw new Error("Title and message body are required.");
  }

  return {
    title: title.trim(),
    body: body.trim(),
    target: audience,
    metadata,
  };
};

export default function AdminNotificationComposer(): React.ReactElement {
  const theme = useTheme();
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [audience, setAudience] =
    useState<AdminNotificationAudience[]>(DEFAULT_AUDIENCE);
  const [metadataText, setMetadataText] = useState("");
  const [metadataError, setMetadataError] = useState<string | null>(null);
  const [parsedMetadata, setParsedMetadata] = useState<
    Record<string, unknown> | undefined
  >(undefined);
  const [error, setError] = useState<string | null>(null);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [result, setResult] = useState<BroadcastResult | null>(null);
  const [liveNotifications, setLiveNotifications] = useState<LiveNotification[]>([]);
  const [liveError, setLiveError] = useState<string | null>(null);

  const canSubmit = useMemo(() => {
    return (
      title.trim().length > 0 &&
      body.trim().length > 0 &&
      audience.length > 0 &&
      !metadataError
    );
  }, [audience, body, metadataError, title]);

  useEffect(() => {
    if (!db) {
      setLiveError("Firebase not configured; live feed unavailable.");
      return undefined;
    }

    const q = query(
      collection(db, "admin_notifications"),
      orderBy("createdAt", "desc"),
      limit(5),
    );

    const unsub = onSnapshot(
      q,
      (snapshot) => {
        const next = snapshot.docs.map((doc) => {
          const data = doc.data() ?? {};
          const ts = data.createdAt as Timestamp | undefined;
          return {
            id: doc.id,
            title: (data.title as string) ?? "Untitled",
            body: (data.body as string) ?? "",
            target: Array.isArray(data.target)
              ? (data.target as string[]).join(", ")
              : (data.target as string) ?? "",
            createdAt: ts?.toDate() ?? null,
          } as LiveNotification;
        });
        setLiveNotifications(next);
        setLiveError(null);
      },
      (err) => setLiveError(err.message),
    );

    return () => unsub();
  }, []);

  const toggleAudience = (target: AdminNotificationAudience) => {
    setAudience((prev) => {
      if (target === "all") return ["all"];

      let next = [...prev];
      if (next.includes("all")) next = []; // Clear 'all' if selecting others

      if (next.includes(target)) {
        next = next.filter((t) => t !== target);
      } else {
        next.push(target);
      }

      return next.length ? next : [];
    });
  };

  const handleMetadataChange = useCallback(
    (event: React.ChangeEvent<HTMLInputElement>) => {
      const { value } = event.target;
      setMetadataText(value);
      if (!value.trim()) {
        setMetadataError(null);
        setParsedMetadata(undefined);
        return;
      }

      try {
        const parsed = JSON.parse(value) as Record<string, unknown>;
        setMetadataError(null);
        setParsedMetadata(parsed);
      } catch {
        setMetadataError("Invalid JSON format.");
        setParsedMetadata(undefined);
      }
    },
    [],
  );

  const handleSubmit = useCallback(async () => {
    setError(null);
    if (metadataError) return;

    try {
      setIsSubmitting(true);
      const payload = buildPayload(title, body, audience, parsedMetadata);
      const response = await AdminNotificationService.sendBroadcast(payload);
      setResult(response);
      setTitle("");
      setBody("");
      setMetadataText("");
      setAudience(DEFAULT_AUDIENCE);
      setParsedMetadata(undefined);

      setTimeout(() => setResult(null), 5000);
    } catch (err) {
      const message =
        err instanceof Error ? err.message : "Failed to send notification.";
      setError(message);
    } finally {
      setIsSubmitting(false);
    }
  }, [audience, body, metadataError, parsedMetadata, title]);

  return (
    <Container maxWidth="xl" sx={{ py: 4 }}>
      <Box sx={{ mb: 4 }}>
        <Typography
          variant="h4"
          sx={{
            fontWeight: 800,
            mb: 1,
            background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)',
            WebkitBackgroundClip: 'text',
            WebkitTextFillColor: 'transparent'
          }}
        >
          Push Composer
        </Typography>
        <Typography variant="body1" color="text.secondary">
          Design and broadcast notifications to your Homigo mobile users.
        </Typography>
      </Box>

      <Stack direction={{ xs: 'column', lg: 'row' }} spacing={4}>
        {/* Left Column: Composer */}
        <Box sx={{ flex: 7 }}>
          <Paper
            elevation={0}
            sx={{
              p: 3,
              border: 1,
              borderColor: 'divider',
              borderRadius: 3,
              backgroundColor: theme.palette.background.paper
            }}
          >
            <Stack spacing={3}>
              {/* Audience Selection */}
              <Box>
                <Typography variant="subtitle2" fontWeight={700} sx={{ mb: 1.5, textTransform: 'uppercase', letterSpacing: 0.5 }}>
                  Target Audience
                </Typography>
                <Stack direction="row" spacing={2} flexWrap="wrap">
                  {[
                    { id: 'all', label: 'All Users', icon: <Groups /> },
                    { id: 'providers', label: 'Providers', icon: <Work /> },
                    { id: 'customers', label: 'Customers', icon: <Person /> },
                  ].map((option) => {
                    const isSelected = audience.includes(option.id as AdminNotificationAudience);
                    return (
                      <Paper
                        component="button"
                        key={option.id}
                        onClick={() => toggleAudience(option.id as AdminNotificationAudience)}
                        elevation={0}
                        sx={{
                          flex: 1,
                          minWidth: 120,
                          py: 2,
                          px: 1,
                          cursor: 'pointer',
                          display: 'flex',
                          flexDirection: 'column',
                          alignItems: 'center',
                          gap: 1,
                          border: 2,
                          borderColor: isSelected ? 'primary.main' : 'divider',
                          bgcolor: isSelected ? alpha(theme.palette.primary.main, 0.04) : 'background.paper',
                          borderRadius: 2,
                          transition: 'all 0.2s',
                          '&:hover': {
                            borderColor: isSelected ? 'primary.main' : 'text.disabled',
                          },
                          outline: 'none',
                        }}
                      >
                        <Box sx={{ color: isSelected ? 'primary.main' : 'text.secondary' }}>
                          {option.icon}
                        </Box>
                        <Typography
                          variant="body2"
                          fontWeight={isSelected ? 600 : 500}
                          color={isSelected ? 'primary.main' : 'text.secondary'}
                        >
                          {option.label}
                        </Typography>
                      </Paper>
                    );
                  })}
                </Stack>
                {audience.length === 0 && (
                  <FormHelperText error>Please select at least one audience.</FormHelperText>
                )}
              </Box>

              {/* Content Inputs */}
              <Box>
                <TextField
                  label="Notification Title"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  fullWidth
                  placeholder="e.g., Seasonal Offer Alert!"
                  variant="outlined"
                  sx={{ mb: 2 }}
                />
                <TextField
                  label="Message Body"
                  value={body}
                  onChange={(e) => setBody(e.target.value)}
                  fullWidth
                  multiline
                  minRows={4}
                  placeholder="Type your message here..."
                  variant="outlined"
                  helperText={`${body.length} characters`}
                />
              </Box>

              {/* Advanced / Metadata */}
              <Box>
                <Typography variant="subtitle2" fontWeight={700} sx={{ mb: 1, color: 'text.secondary', display: 'flex', alignItems: 'center', gap: 1 }}>
                  <CodeIcon fontSize="small" /> JSON Metadata (Optional)
                </Typography>
                <TextField
                  value={metadataText}
                  onChange={handleMetadataChange}
                  fullWidth
                  multiline
                  minRows={2}
                  placeholder='{"screen": "profile", "id": "123"}'
                  error={!!metadataError}
                  helperText={metadataError}
                  InputProps={{
                    sx: { fontFamily: 'monospace', fontSize: 13 }
                  }}
                />
              </Box>

              <Box sx={{ pt: 2 }}>
                <Button
                  variant="contained"
                  size="large"
                  fullWidth
                  disabled={!canSubmit || isSubmitting}
                  onClick={handleSubmit}
                  startIcon={isSubmitting ? <Bolt className="animate-pulse" /> : <Send />}
                  sx={{
                    py: 1.5,
                    borderRadius: 2,
                    fontWeight: 700,
                    textTransform: 'none',
                    fontSize: '1rem'
                  }}
                >
                  {isSubmitting ? "Broadcasting..." : "Send Notification"}
                </Button>
                {error && (
                  <Alert severity="error" sx={{ mt: 2 }}>{error}</Alert>
                )}
                {result && (
                  <Alert severity="success" icon={<CheckCircle />} sx={{ mt: 2 }}>
                    Successfully queued for {result.delivered} {result.delivered === 1 ? 'device' : 'devices'} ({result.audience.join(', ')}).
                  </Alert>
                )}
              </Box>
            </Stack>
          </Paper>
        </Box>

        {/* Right Column: Preview & History */}
        <Box sx={{ flex: 5 }}>
          <Stack spacing={4}>
            {/* Live Preview */}
            <Box>
              <Typography variant="h6" fontWeight={700} sx={{ mb: 2 }}>
                Preview
              </Typography>
              <Box
                sx={{
                  position: 'relative',
                  width: '100%',
                  maxWidth: 360,
                  mx: 'auto',
                  height: 600,
                  bgcolor: 'grey.900',
                  borderRadius: 4,
                  border: '8px solid #333',
                  overflow: 'hidden',
                  boxShadow: theme.shadows[10]
                }}
              >
                {/* Phone UI Background */}
                <Box
                  sx={{
                    position: 'absolute',
                    inset: 0,
                    opacity: 0.4,
                    backgroundImage: 'url("https://images.unsplash.com/photo-1557683316-973673baf926?q=80&w=2629&auto=format&fit=crop")',
                    backgroundSize: 'cover',
                    backgroundPosition: 'center',
                    bgcolor: '#1a1a1a', // Fallback color
                  }}
                />

                {/* Lock Screen Notification */}
                <Box sx={{ position: 'relative', zIndex: 1, p: 2, pt: 8 }}>
                  <Paper
                    elevation={3}
                    sx={{
                      bgcolor: 'rgba(255, 255, 255, 0.95)',
                      backdropFilter: 'blur(10px)',
                      borderRadius: 2,
                      p: 2,
                      mb: 1,
                      border: '1px solid rgba(255,255,255,0.2)'
                    }}
                  >
                    <Stack direction="row" alignItems="center" spacing={1} sx={{ mb: 1 }}>
                      <Box sx={{ width: 20, height: 20, bgcolor: theme.palette.primary.main, borderRadius: 0.5 }} />
                      <Typography variant="caption" fontWeight={600} sx={{ color: '#000' }}>HOMIGOE</Typography>
                      <Typography variant="caption" sx={{ ml: 'auto !important', color: 'rgba(0,0,0,0.6)' }}>Now</Typography>
                    </Stack>
                    <Typography variant="subtitle2" fontWeight={700} sx={{ lineHeight: 1.2, mb: 0.5, color: '#000' }}>
                      {title || "Notification Title"}
                    </Typography>
                    <Typography variant="body2" sx={{ fontSize: '0.8rem', color: 'rgba(0,0,0,0.7)' }}>
                      {body || "Your notification message will be displayed here."}
                    </Typography>
                  </Paper>
                </Box>
              </Box>
            </Box>

            {/* History Feed */}
            <Box>
              <Stack direction="row" alignItems="center" justifyContent="space-between" sx={{ mb: 2 }}>
                <Typography variant="h6" fontWeight={700}>
                  Recent Activity
                </Typography>
                <Chip icon={<CloudDone />} label="Live" size="small" color="success" variant="outlined" />
              </Stack>

              {liveError ? (
                <Alert severity="warning">{liveError}</Alert>
              ) : (
                <Stack spacing={2}>
                  {liveNotifications.map((notif) => (
                    <Paper key={notif.id} sx={{ p: 2, borderRadius: 2 }} variant="outlined">
                      <Stack direction="row" justifyContent="space-between" alignItems="flex-start">
                        <Box>
                          <Typography variant="subtitle2" fontWeight={700}>
                            {notif.title}
                          </Typography>
                          <Typography variant="caption" color="text.secondary" display="block" sx={{ mb: 0.5 }}>
                            to {notif.target}
                          </Typography>
                          <Typography variant="body2" sx={{ color: 'text.secondary', display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}>
                            {notif.body}
                          </Typography>
                        </Box>
                        {notif.createdAt && (
                          <Typography variant="caption" color="text.disabled" sx={{ whiteSpace: 'nowrap', ml: 1 }}>
                            {notif.createdAt.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                          </Typography>
                        )}
                      </Stack>
                    </Paper>
                  ))}
                  {liveNotifications.length === 0 && (
                    <Typography variant="body2" color="text.secondary" textAlign="center" sx={{ py: 4 }}>
                      No recent notifications found.
                    </Typography>
                  )}
                </Stack>
              )}
            </Box>
          </Stack>
        </Box>
      </Stack>
    </Container>
  );
}
