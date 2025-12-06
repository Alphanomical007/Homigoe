'use client';

import React, { useState, useEffect, useMemo } from 'react';
import {
  Box,
  Typography,
  Container,
  CircularProgress,
  Alert,
  Button,
  Accordion,
  AccordionSummary,
  AccordionDetails,
  Chip,
  IconButton,
  Stack,
  Snackbar,
} from '@mui/material';
import { useTheme, alpha } from '@mui/material/styles';
import ExpandMoreIcon from '@mui/icons-material/ExpandMore';
import AddIcon from '@mui/icons-material/Add';
import EditIcon from '@mui/icons-material/Edit';
import CategoryIcon from '@mui/icons-material/Category';
import ServiceIcon from '@mui/icons-material/Build'; // Using Build icon for service
import HeadingIcon from '@mui/icons-material/Subject'; // Using Subject icon for heading
import RefreshIcon from '@mui/icons-material/Refresh';
import { ParticleCard, GlobalSpotlight } from './react-bits/MagicBento';
import ServiceDialog from '@/components/services/ServiceDialog';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';
import useServiceTree, { ServiceTreeNode } from '@/hooks/useServiceTree';
import { db } from '@/lib/firebase';
import { doc, serverTimestamp, setDoc } from 'firebase/firestore';

type DialogServicePayload = {
  id?: string;
  name: string;
  description: string;
  price: number;
  category: string;
  isActive: boolean;
};

const slugify = (value: string): string =>
  value
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 60);

export default function ServicesPage() {
  const theme = useTheme();
  const { tree, counts, loading, error, live, refresh, lastUpdated } = useServiceTree();
  const [treeData, setTreeData] = useState<ServiceTreeNode | null>(null);
  const [expanded, setExpanded] = useState<string[]>([]);

  // Dialog State
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editingService, setEditingService] = useState<DialogServicePayload | undefined>(undefined);
  const [categories, setCategories] = useState<string[]>([]);
  const hasServices = Boolean(treeData?.children?.length);
  const [toast, setToast] = useState<{ open: boolean; message: string; severity: 'success' | 'error' }>(
    { open: false, message: '', severity: 'success' },
  );

  const syncBadge = error ? 'Attention' : live ? 'Live' : 'Syncing';
  const syncTone: 'info' | 'success' | 'warn' = error ? 'warn' : live ? 'success' : 'info';
  const syncDescription = error
    ? 'Service tree failed to load. Retry to refresh live data.'
    : live
      ? 'Service tree streams directly from Firestore. Updates appear in real time.'
      : 'Connecting to Firestore for live service data…';

  const lastUpdatedLabel = useMemo(() => {
    if (lastUpdated) {
      return `Last updated ${lastUpdated.toLocaleString('en-US', {
        month: 'short',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit',
      })}`;
    }
    return 'Last updated: waiting for sync';
  }, [lastUpdated]);

  const containerRef = React.useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (tree) {
      setTreeData(tree);
      if (tree.children) {
        setCategories(tree.children.map((child) => child.name));
      }
    }
  }, [tree]);

  const handleAccordionChange = (nodeId: string) => (event: React.SyntheticEvent, isExpanded: boolean) => {
    setExpanded(prev =>
      isExpanded ? [...prev, nodeId] : prev.filter(id => id !== nodeId)
    );
  };

  const handleAddService = () => {
    setEditingService(undefined);
    setDialogOpen(true);
  };

  const handleEditService = (service: ServiceTreeNode) => {
    const serviceItem: DialogServicePayload = {
      id: service.id,
      name: service.name,
      description: service.description || '',
      price: service.price || 0,
      category: service.categoryName || '',
      isActive: service.isActive ?? true,
    };
    setEditingService(serviceItem);
    setDialogOpen(true);
  };

  const handleSaveService = async (payload: DialogServicePayload) => {
    const trimmedName = payload.name.trim();
    const trimmedDescription = payload.description.trim();
    const trimmedCategory = payload.category.trim();
    const normalizedPrice = Number.isFinite(payload.price) ? Number(payload.price) : 0;

    if (!trimmedName || !trimmedDescription || !trimmedCategory || normalizedPrice <= 0) {
      setToast({ open: true, message: 'Name, description, category, and a price above 0 are required.', severity: 'error' });
      return;
    }

    try {
      if (!db) {
        throw new Error('Firebase is not configured.');
      }

      const categoryName = trimmedCategory || 'Uncategorised';
      const categoryId = `category-${slugify(categoryName)}`;
      const serviceId = payload.id || `service-${slugify(trimmedName || categoryName)}-${Date.now()}`;
      const serviceRef = doc(db, 'services', serviceId);

      await setDoc(
        serviceRef,
        {
          serviceName: trimmedName,
          name: trimmedName,
          description: trimmedDescription,
          basePrice: normalizedPrice,
          price: normalizedPrice,
          category: categoryName,
          categoryId,
          isActive: payload.isActive,
          order: Date.now(),
          updatedAt: serverTimestamp(),
          ...(payload.id ? {} : { createdAt: serverTimestamp() }),
        },
        { merge: true },
      );

      setDialogOpen(false);
      setEditingService(undefined);
      setToast({ open: true, message: 'Service saved', severity: 'success' });
    } catch (error) {
      console.error('Failed to save service:', error);
      setToast({ open: true, message: 'Failed to save service', severity: 'error' });
    }
  };

  const renderTree = (node: ServiceTreeNode, level: number = 0) => {
    if (!node.children || node.children.length === 0) {
      // Leaf node (Service)
      if (node.type === 'service') {
        return (
          <ParticleCard
            key={node.id}
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{
              marginBottom: 8,
              marginLeft: level * 16,
              border: `1px solid ${alpha(theme.palette.divider, 0.1)}`,
              borderRadius: 8,
              background: alpha(theme.palette.background.paper, 0.5),
            }}
          >
            <Box sx={{ p: 2, display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                <Box
                  sx={{
                    width: 40,
                    height: 40,
                    borderRadius: 1,
                    bgcolor: alpha(theme.palette.primary.main, 0.1),
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    color: theme.palette.primary.main
                  }}
                >
                  <ServiceIcon fontSize="small" />
                </Box>
                <Box>
                  <Typography variant="subtitle2" sx={{ fontWeight: 600 }}>
                    {node.name}
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    {node.duration ? `${node.duration} mins` : 'Duration N/A'} • ₹{node.price || 0}
                  </Typography>
                </Box>
              </Box>

              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Chip
                  label={node.isActive ? 'Active' : 'Inactive'}
                  size="small"
                  color={node.isActive ? 'success' : 'default'}
                  variant="outlined"
                  sx={{ mr: 1 }}
                />
                <IconButton size="small" onClick={() => handleEditService(node)}>
                  <EditIcon fontSize="small" />
                </IconButton>
                <InfoTooltip label="Edit opens the service dialog; saving writes to Firestore and updates live." />
              </Box>
            </Box>
          </ParticleCard>
        );
      }
      return null;
    }

    // Branch node (Category or Heading)
    const isCategory = node.type === 'category';

    return (
      <Accordion
        key={node.id}
        expanded={expanded.includes(node.id)}
        onChange={handleAccordionChange(node.id)}
        disableGutters
        elevation={0}
        sx={{
          mb: 1,
          ml: level > 0 ? 2 : 0,
          borderRadius: 2,
          '&:before': { display: 'none' },
          background: isCategory ? theme.palette.background.paper : 'transparent',
          border: isCategory ? `1px solid ${alpha(theme.palette.divider, 0.1)}` : 'none'
        }}
      >
        <AccordionSummary
          expandIcon={<ExpandMoreIcon />}
          sx={{
            borderRadius: 2,
            '&:hover': { bgcolor: alpha(theme.palette.action.hover, 0.05) }
          }}
        >
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, width: '100%' }}>
            {isCategory && (
              <Box
                sx={{
                  width: 32,
                  height: 32,
                  borderRadius: '50%',
                  bgcolor: alpha(theme.palette.secondary.main, 0.1),
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  color: theme.palette.secondary.main
                }}
              >
                <CategoryIcon fontSize="small" />
              </Box>
            )}
            {!isCategory && (
              <HeadingIcon fontSize="small" color="action" sx={{ opacity: 0.7 }} />
            )}

            <Box sx={{ flex: 1 }}>
              <Typography variant={isCategory ? 'subtitle1' : 'subtitle2'} sx={{ fontWeight: isCategory ? 700 : 600 }}>
                {node.name}
              </Typography>
              {isCategory && (
                <Typography variant="caption" color="text.secondary">
                  {node.children?.length || 0} items
                </Typography>
              )}
            </Box>
          </Box>
        </AccordionSummary>
        <AccordionDetails sx={{ pt: 0, pb: 2, pr: 0 }}>
          {node.children.map(child => renderTree(child, level + 1))}
        </AccordionDetails>
      </Accordion>
    );

  };

  if (loading) {
    return (
      <Container maxWidth="lg" sx={{ mt: 4, display: 'flex', justifyContent: 'center' }}>
        <CircularProgress />
      </Container>
    );
  }

  if (error) {
    return (
      <Container maxWidth="lg" sx={{ mt: 4 }}>
        <Alert severity="error" action={
          <Button color="inherit" size="small" onClick={refresh}>
            Retry
          </Button>
        }>
          {error}
        </Alert>
      </Container>
    );
  }

  return (
    <Container maxWidth="lg" sx={{ py: 4 }} ref={containerRef} className="bento-section">
      <GlobalSpotlight gridRef={containerRef} />

      <Box sx={{ mb: 4, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <Box>
          <Typography variant="h4" sx={{ fontWeight: 800, mb: 1, background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
            Service Management
          </Typography>
          <Stack direction="row" spacing={1} alignItems="center">
            <Typography variant="body1" color="text.secondary">
              Manage your service categories, subcategories, and offerings
            </Typography>
            <InfoTooltip label="Edits save to Firestore; the tree reflects changes in real time." />
          </Stack>
          <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mt: 0.5 }}>
            {lastUpdatedLabel}
          </Typography>
        </Box>
        <Button
          variant="contained"
          startIcon={<AddIcon />}
          onClick={handleAddService}
          sx={{
            borderRadius: 2,
            textTransform: 'none',
            px: 3,
            background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)',
            boxShadow: '0 3px 5px 2px rgba(33, 203, 243, .3)'
          }}
        >
          Add Service
        </Button>
        <IconButton aria-label="Refresh services" onClick={refresh} sx={{ ml: 1 }}>
          <RefreshIcon />
        </IconButton>
      </Box>

      <Box sx={{ mb: 3 }}>
        <ShadcnCallout
          title="Structured service tree"
          description={syncDescription}
          icon={<CategoryIcon fontSize="small" />}
          badge={syncBadge}
          tone={syncTone}
        />
      </Box>

      <Box sx={{ mb: 3, display: 'grid', gridTemplateColumns: { xs: '1fr', sm: 'repeat(2, 1fr)', md: 'repeat(4, 1fr)' }, gap: 2 }}>
        <ParticleCard
          className="magic-bento-card magic-bento-card--border-glow"
          enableTilt={false}
          style={{ borderRadius: 12, border: `1px solid ${alpha(theme.palette.primary.main, 0.1)}`, background: alpha(theme.palette.primary.main, 0.05) }}
        >
          <Box sx={{ p: 2, display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 1 }}>
            <Box>
              <Typography variant="overline" color="text.secondary" sx={{ fontWeight: 600 }}>
                Total Categories
              </Typography>
              <Typography variant="h4" sx={{ fontWeight: 700, color: theme.palette.primary.main }}>
                {counts?.categories || 0}
              </Typography>
            </Box>
            <InfoTooltip label="Count of top-level categories fetched from live tree." />
          </Box>
        </ParticleCard>

        <ParticleCard
          className="magic-bento-card magic-bento-card--border-glow"
          enableTilt={false}
          style={{ borderRadius: 12, border: `1px solid ${alpha(theme.palette.secondary.main, 0.1)}`, background: alpha(theme.palette.secondary.main, 0.05) }}
        >
          <Box sx={{ p: 2, display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 1 }}>
            <Box>
              <Typography variant="overline" color="text.secondary" sx={{ fontWeight: 600 }}>
                Total Services
              </Typography>
              <Typography variant="h4" sx={{ fontWeight: 700, color: theme.palette.secondary.main }}>
                {counts?.services || 0}
              </Typography>
            </Box>
            <InfoTooltip label="Sum of leaf services; stays in sync after edits." />
          </Box>
        </ParticleCard>
      </Box>

      <Box sx={{ mb: 3 }}>
        <ShadcnCallout
          title="Live edits"
          description="Expand a category, edit a service, and save—Firestore broadcasts the update to every admin instantly."
          badge="Guidance"
          tone="info"
        />
      </Box>

      <Box>
        {hasServices ? (
          treeData?.children?.map(category => renderTree(category))
        ) : (
          <ParticleCard
            className="magic-bento-card magic-bento-card--border-glow"
            enableTilt={false}
            style={{ padding: 24, borderRadius: 12, textAlign: 'center' }}
          >
            <Stack spacing={1.5} alignItems="center">
              <Typography variant="h6" sx={{ fontWeight: 700 }}>No services yet</Typography>
              <Typography variant="body2" color="text.secondary">
                Start by adding a category and your first service. Changes save to Firestore instantly.
              </Typography>
              <Stack direction="row" spacing={1}>
                <Button variant="contained" startIcon={<AddIcon />} onClick={handleAddService}>
                  Add Service
                </Button>
                <Button variant="outlined" startIcon={<RefreshIcon />} onClick={refresh}>
                  Refresh
                </Button>
              </Stack>
            </Stack>
          </ParticleCard>
        )}
      </Box>

      <ServiceDialog
        open={dialogOpen}
        onClose={() => setDialogOpen(false)}
        onSave={handleSaveService}
        onValidationError={(message) => setToast({ open: true, message, severity: 'error' })}
        service={editingService}
        categories={categories}
      />

      <Snackbar
        open={toast.open}
        autoHideDuration={4000}
        onClose={() => setToast((prev) => ({ ...prev, open: false }))}
        anchorOrigin={{ vertical: 'bottom', horizontal: 'center' }}
      >
        <Alert
          onClose={() => setToast((prev) => ({ ...prev, open: false }))}
          severity={toast.severity}
          sx={{ width: '100%' }}
        >
          {toast.message}
        </Alert>
      </Snackbar>
    </Container>
  );
}