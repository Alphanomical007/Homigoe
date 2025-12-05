"use client";

import React, { useCallback, useMemo, useState } from "react";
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

const DEFAULT_AUDIENCE: AdminNotificationAudience[] = ["providers"];

interface BroadcastResult {
  delivered: number;
  audience: AdminNotificationAudience[];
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

  const canSubmit = useMemo(() => {
    return (
      title.trim().length > 0 &&
      body.trim().length > 0 &&
      audience.length > 0 &&
      !metadataError
    );
  }, [audience, body, metadataError, title]);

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
    <Stack spacing={3} sx={{ maxWidth: 900, margin: "0 auto", pb: 6 }}>
      <Card elevation={3}>
        <CardHeader
          title="Broadcast Notification"
          subheader="Send a rich notification to selected audiences."
        />
        <Divider />
        <CardContent>
          <Stack spacing={3} component="form" noValidate>
            <Stack direction="row" spacing={1} flexWrap="wrap" useFlexGap>
              <Chip
                size="small"
                icon={isDemo ? <CloudOff fontSize="small" /> : <CloudDone fontSize="small" />}
                label={isDemo ? "Demo mode" : "Live API"}
                color={isDemo ? "warning" : "success"}
                variant="outlined"
              />
              <Chip
                size="small"
                icon={<Bolt fontSize="small" />}
                label={isSubmitting ? "Sending…" : "Ready to send"}
                color={isSubmitting ? "info" : "primary"}
                variant="outlined"
              />
              {result && (
                <Chip
                  size="small"
                  label={`Last queued: ${result.delivered} recipient${result.delivered === 1 ? "" : "s"}`}
                  color="secondary"
                  variant="outlined"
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
            />

            <FormControl fullWidth required>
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
              <FormHelperText>
                Select one or multiple audiences. Choosing &quot;All Users&quot;
                overrides other selections.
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
            />

            <Button
              variant="contained"
              color="primary"
              size="large"
              disabled={!canSubmit || isSubmitting}
              onClick={handleSubmit}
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
