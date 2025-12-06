"use client";

import React, { useCallback, useEffect, useMemo, useState } from "react";
import {
  Alert,
  Box,
  Button,
  Card,
  CardContent,
  CardHeader,
  Chip,
  Divider,
  FormControl,
  FormHelperText,
  InputLabel,
  MenuItem,
  Select,
  SelectChangeEvent,
  Snackbar,
  Stack,
  TextField,
  Typography,
} from "@mui/material";
import {
  AdminBroadcastPayload,
  AdminNotificationAudience,
  AdminNotificationService,
} from "@/services/adminNotificationService";
import { checkDemoMode } from "@/lib/firebase";
import { CloudDone, CloudOff, Bolt } from "@mui/icons-material";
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

const toAudienceLabel = (audience: AdminNotificationAudience): string => {
  switch (audience) {
    case "customers":
      return "Customers";
    case "providers":
      return "Providers";
    case "all":
      return "All Users";
    default:
      return audience;
  }
};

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
  const isDemo = checkDemoMode();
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
  const [snackbarOpen, setSnackbarOpen] = useState(false);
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
      limit(6),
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

  const handleAudienceChange = useCallback(
    (event: SelectChangeEvent<AdminNotificationAudience[]>) => {
      const {
        target: { value },
      } = event;

      const nextValue = (
        typeof value === "string" ? value.split(",") : value
      ) as AdminNotificationAudience[];

      if (nextValue.includes("all")) {
        setAudience(["all"]);
        return;
      }

      setAudience(nextValue);
    },
    [],
  );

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
        setMetadataError("Metadata must be valid JSON.");
        setParsedMetadata(undefined);
      }
    },
    [],
  );

  const handleSubmit = useCallback(async () => {
    setError(null);
    if (metadataError) {
      setError(metadataError);
      return;
    }

    try {
      setIsSubmitting(true);
      const payload = buildPayload(title, body, audience, parsedMetadata);
      const response = await AdminNotificationService.sendBroadcast(payload);
      setResult(response);
      setSnackbarOpen(true);
      setTitle("");
      setBody("");
      setMetadataText("");
      setAudience(DEFAULT_AUDIENCE);
      setMetadataError(null);
      setParsedMetadata(undefined);
    } catch (err) {
      const message =
        err instanceof Error ? err.message : "Failed to send notification.";
      setError(message);
    } finally {
      setIsSubmitting(false);
    }
  }, [audience, body, metadataError, parsedMetadata, title]);

  const previewTargets = useMemo(() => {
    if (audience.includes("all")) {
      return ["All users"];
    }
    return audience.map(toAudienceLabel);
  }, [audience]);

  return (
    <Stack spacing={3} sx={{ maxWidth: 980, margin: "0 auto", pb: 6 }}>
      <Card
        elevation={6}
        sx={{
          background: "linear-gradient(135deg, #0ea5e9 0%, #6366f1 60%, #8b5cf6 100%)",
          color: "white",
          border: "1px solid rgba(255,255,255,0.15)",
        }}
      >
        <CardHeader
          title="Broadcast Notification"
          subheader="Compose once, stream everywhere in real time."
          sx={{
            '& .MuiCardHeader-subheader': { color: "rgba(255,255,255,0.8)" },
            '& .MuiCardHeader-title': { fontWeight: 700 },
          }}
        />
        <Divider sx={{ borderColor: "rgba(255,255,255,0.12)" }} />
        <CardContent>
          <Stack spacing={3} component="form" noValidate>
            <Stack direction="row" spacing={1} flexWrap="wrap" useFlexGap>
              <Chip
                size="small"
                icon={isDemo ? <CloudOff fontSize="small" /> : <CloudDone fontSize="small" />}
                label={isDemo ? "Demo mode" : "Live Firebase"}
                color={isDemo ? "warning" : "success"}
                variant="outlined"
                sx={{ color: "white", borderColor: "rgba(255,255,255,0.6)" }}
              />
              <Chip
                size="small"
                icon={<Bolt fontSize="small" />}
                label={isSubmitting ? "Sending…" : "Ready to send"}
                color={isSubmitting ? "info" : "default"}
                variant="outlined"
                sx={{ color: "white", borderColor: "rgba(255,255,255,0.6)" }}
              />
              {result && (
                <Chip
                  size="small"
                  label={`Last queued: ${result.delivered} recipient${result.delivered === 1 ? "" : "s"}`}
                  color="secondary"
                  variant="outlined"
                  sx={{ color: "white", borderColor: "rgba(255,255,255,0.6)" }}
                />
              )}
            </Stack>

            {error && (
              <Alert severity="error" data-testid="composer-error">
                {error}
              </Alert>
            )}

            <TextField
              label="Title"
              value={title}
              onChange={(event) => setTitle(event.target.value)}
              required
              fullWidth
              placeholder="System maintenance tonight"
              InputLabelProps={{ sx: { color: "rgba(255,255,255,0.8)" } }}
              InputProps={{ sx: { color: "white" } }}
            />

            <TextField
              label="Message"
              value={body}
              onChange={(event) => setBody(event.target.value)}
              required
              fullWidth
              placeholder="We will be undergoing scheduled maintenance at 11:30 PM IST."
              multiline
              minRows={4}
              InputLabelProps={{ sx: { color: "rgba(255,255,255,0.8)" } }}
              InputProps={{ sx: { color: "white" } }}
            />

            <FormControl
              fullWidth
              required
              sx={{
                '& .MuiInputBase-input': { color: 'white' },
                '& .MuiInputLabel-root': { color: 'rgba(255,255,255,0.8)' },
                '& .MuiSvgIcon-root': { color: 'white' },
              }}
            >
              <InputLabel id="audience-label">Audience</InputLabel>
              <Select<AdminNotificationAudience[]>
                labelId="audience-label"
                multiple
                value={audience}
                label="Audience"
                onChange={handleAudienceChange}
                renderValue={(selected) =>
                  (selected as AdminNotificationAudience[])
                    .map(toAudienceLabel)
                    .join(", ")
                }
              >
                <MenuItem value="all">All Users</MenuItem>
                <MenuItem value="providers">Providers</MenuItem>
                <MenuItem value="customers">Customers</MenuItem>
              </Select>
              <FormHelperText sx={{ color: "rgba(255,255,255,0.8)" }}>
                Select one or multiple audiences. Choosing &quot;All Users&quot; overrides other selections.
              </FormHelperText>
            </FormControl>

            <TextField
              label="Metadata (JSON optional)"
              value={metadataText}
              onChange={handleMetadataChange}
              placeholder='{"cta":"/dashboard"}'
              fullWidth
              multiline
              minRows={2}
              error={Boolean(metadataError)}
              helperText={
                metadataError ??
                "Optional JSON payload to include with the notification."
              }
              FormHelperTextProps={{ sx: { color: metadataError ? undefined : "rgba(255,255,255,0.85)" } }}
              InputLabelProps={{ sx: { color: "rgba(255,255,255,0.8)" } }}
              InputProps={{ sx: { color: "white" } }}
            />

            <Button
              variant="contained"
              color="secondary"
              size="large"
              disabled={!canSubmit || isSubmitting}
              onClick={handleSubmit}
              sx={{ alignSelf: "flex-start", px: 3 }}
            >
              {isSubmitting ? "Sending…" : "Send Notification"}
            </Button>
          </Stack>
        </CardContent>
      </Card>

      <Card variant="outlined">
        <CardHeader
          title="Preview"
          subheader="Recipients will see a message similar to this."
        />
        <Divider />
        <CardContent>
          <Stack spacing={2}>
            <Box>
              <Typography variant="overline" color="text.secondary">
                Targets
              </Typography>
              <Stack direction="row" spacing={1} flexWrap="wrap">
                {previewTargets.map((target) => (
                  <Chip
                    key={target}
                    label={target}
                    color="primary"
                    variant="outlined"
                    size="small"
                  />
                ))}
              </Stack>
            </Box>

            <Box>
              <Typography variant="subtitle1" fontWeight={600} gutterBottom>
                {title || "Notification title"}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                {body || "Notification message body will appear here."}
              </Typography>
            </Box>

            {parsedMetadata && (
              <Box>
                <Typography variant="overline" color="text.secondary">
                  Metadata
                </Typography>
                <Typography
                  component="pre"
                  sx={{
                    bgcolor: "grey.100",
                    p: 1.5,
                    borderRadius: 1,
                    fontFamily: "monospace",
                    fontSize: 13,
                  }}
                >
                  {JSON.stringify(parsedMetadata, null, 2)}
                </Typography>
              </Box>
            )}
          </Stack>
        </CardContent>
      </Card>

      <Card variant="outlined">
        <CardHeader title="Live activity" subheader={liveError ?? "Recent admin notifications (auto-refreshes)"} />
        <Divider />
        <CardContent>
          {liveNotifications.length === 0 && !liveError && (
            <Typography variant="body2" color="text.secondary">
              No broadcasts yet. Send one to see it stream in.
            </Typography>
          )}
          {liveError && (
            <Alert severity="warning">{liveError}</Alert>
          )}
          <Stack spacing={1.5}>
            {liveNotifications.map((item) => (
              <Box
                key={item.id}
                sx={{
                  p: 1.5,
                  borderRadius: 1.5,
                  border: "1px solid",
                  borderColor: "divider",
                  backgroundColor: "background.default",
                }}
              >
                <Stack direction="row" justifyContent="space-between" alignItems="center" spacing={1}>
                  <Typography variant="subtitle2" fontWeight={700}>{item.title}</Typography>
                  <Chip size="small" label={item.target || "—"} />
                </Stack>
                <Typography variant="body2" color="text.secondary">
                  {item.body}
                </Typography>
                {item.createdAt && (
                  <Typography variant="caption" color="text.secondary">
                    {item.createdAt.toLocaleString()}
                  </Typography>
                )}
              </Box>
            ))}
          </Stack>
        </CardContent>
      </Card>

      <Snackbar
        open={snackbarOpen}
        autoHideDuration={5000}
        onClose={() => setSnackbarOpen(false)}
        anchorOrigin={{ vertical: "bottom", horizontal: "center" }}
      >
        <Alert
          severity="success"
          variant="filled"
          onClose={() => setSnackbarOpen(false)}
        >
          {result && result.delivered > 0
            ? `Notification queued for ${result.delivered} recipient${result.delivered === 1 ? "" : "s"}.`
            : "Notification saved. No recipients matched the selected audience yet."}
        </Alert>
      </Snackbar>
    </Stack>
  );
}
