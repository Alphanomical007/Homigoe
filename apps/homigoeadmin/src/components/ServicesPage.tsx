'use client';

import React, { useState, useEffect, useCallback } from 'react';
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
  Paper,
} from '@mui/material';
import { useTheme, alpha } from '@mui/material/styles';
import ExpandMoreIcon from '@mui/icons-material/ExpandMore';
import AddIcon from '@mui/icons-material/Add';
import EditIcon from '@mui/icons-material/Edit';
import CategoryIcon from '@mui/icons-material/Category';
import ServiceIcon from '@mui/icons-material/Build'; // Using Build icon for service
import HeadingIcon from '@mui/icons-material/Subject'; // Using Subject icon for heading
import { useAuth } from '@/contexts/AuthContext';
import { ParticleCard, GlobalSpotlight } from './react-bits/MagicBento';
import ServiceDialog from '@/components/services/ServiceDialog';
import { ServicesService, ServicePayload, ServiceItem } from '@/services/userService';
import { ShadcnCallout } from '@/components/ui/ShadcnCallout';
import { InfoTooltip } from '@/components/ui/InfoTooltip';

type NodeType = 'category' | 'service' | 'heading';

interface ServiceTreeNode {
  id: string;
  name: string;
  type: NodeType;
  image?: string | null;
  description?: string;
  price?: number;
  duration?: number;
  isActive?: boolean;
  expanded?: boolean;
  order?: number;
  children?: ServiceTreeNode[];
}

interface ServiceTreeResponse {
  tree: ServiceTreeNode;
  counts: {
    categories: number;
    services: number;
  };
}

export default function ServicesPage() {
  const theme = useTheme();
  const { token } = useAuth();

  const [treeData, setTreeData] = useState<ServiceTreeNode | null>(null);
  const [serviceCounts, setServiceCounts] = useState<{ categories: number; services: number } | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [expanded, setExpanded] = useState<string[]>([]);

  // Dialog State
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editingService, setEditingService] = useState<ServiceItem | undefined>(undefined);
  const [categories, setCategories] = useState<string[]>([]);

  const syncBadge = error ? 'Attention' : 'Live-ready';
  const syncTone: 'info' | 'success' | 'warn' = error ? 'warn' : 'info';
  const syncDescription = error
    ? 'Service tree failed to load. Retry to refresh live data.'
    : 'Service tree is ready. Changes save via API and reflect across the admin.';

  const containerRef = React.useRef<HTMLDivElement>(null);

  const fetchServiceTree = useCallback(async () => {
    if (!token) return;

    try {
      setLoading(true);
      setError(null);
      const response = await fetch('/api/service-tree', {
        headers: {
          'Authorization': `Bearer ${token}`
        }
      });

      if (!response.ok) {
        throw new Error('Failed to fetch services');
      }

      const data: ServiceTreeResponse = await response.json();
      setTreeData(data.tree);
      setServiceCounts(data.counts);

      // Extract categories for the dialog
      if (data.tree && data.tree.children) {
        setCategories(data.tree.children.map(child => child.name));
      }
    } catch (err) {
      console.error('Error fetching service tree:', err);
      setError('Failed to load services. Please try again.');
    } finally {
      setLoading(false);
    }
  }, [token]);

  useEffect(() => {
    fetchServiceTree();
  }, [fetchServiceTree]);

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
    // Map ServiceTreeNode to ServiceItem for the dialog
    const serviceItem: ServiceItem = {
      id: service.id,
      name: service.name,
      description: service.description || '',
      basePrice: service.price || 0,
      category: '', // This needs to be found from parent, but for now let's leave empty or try to infer
      isActive: service.isActive || false,
      createdAt: new Date(), // Mock
      icon: service.image || undefined,
    };
    setEditingService(serviceItem);
    setDialogOpen(true);
  };

  const handleSaveService = async (payload: ServicePayload) => {
    try {
      if (editingService) {
        await ServicesService.updateService(editingService.id, payload);
      } else {
        await ServicesService.createService(payload);
      }
      await fetchServiceTree(); // Refresh tree
      setDialogOpen(false);
    } catch (error) {
      console.error('Failed to save service:', error);
      // Ideally show a snackbar here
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
            glowColor={theme.palette.primary.main}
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
                <InfoTooltip label="Edit opens the service dialog; saving persists via the API and refreshes the tree." />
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
      <Box sx={{ display: 'flex', justifyContent: 'center', alignItems: 'center', height: '50vh' }}>
        <CircularProgress />
      </Box>
    );
  }

  if (error) {
    return (
      <Container maxWidth="lg" sx={{ mt: 4 }}>
        <Alert severity="error" action={
          <Button color="inherit" size="small" onClick={fetchServiceTree}>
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
            <InfoTooltip label="Edits save through the API; tree renders from live responses." />
          </Stack>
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
          glowColor={theme.palette.primary.main}
          style={{ borderRadius: 12, border: `1px solid ${alpha(theme.palette.primary.main, 0.1)}`, background: alpha(theme.palette.primary.main, 0.05) }}
        >
          <Box sx={{ p: 2, display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 1 }}>
            <Box>
              <Typography variant="overline" color="text.secondary" sx={{ fontWeight: 600 }}>
                Total Categories
              </Typography>
              <Typography variant="h4" sx={{ fontWeight: 700, color: theme.palette.primary.main }}>
                {serviceCounts?.categories || 0}
              </Typography>
            </Box>
            <InfoTooltip label="Count of top-level categories fetched from live tree." />
          </Box>
        </ParticleCard>

        <ParticleCard
          className="magic-bento-card magic-bento-card--border-glow"
          enableTilt={false}
          glowColor={theme.palette.secondary.main}
          style={{ borderRadius: 12, border: `1px solid ${alpha(theme.palette.secondary.main, 0.1)}`, background: alpha(theme.palette.secondary.main, 0.05) }}
        >
          <Box sx={{ p: 2, display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 1 }}>
            <Box>
              <Typography variant="overline" color="text.secondary" sx={{ fontWeight: 600 }}>
                Total Services
              </Typography>
              <Typography variant="h4" sx={{ fontWeight: 700, color: theme.palette.secondary.main }}>
                {serviceCounts?.services || 0}
              </Typography>
            </Box>
            <InfoTooltip label="Sum of leaf services; stays in sync after edits." />
          </Box>
        </ParticleCard>
      </Box>

      <Box sx={{ mb: 3 }}>
        <ShadcnCallout
          title="Live edits"
          description="Expand a category, edit a service, and save—updates flow via the API and refresh the tree here."
          badge="Guidance"
          tone="info"
        />
      </Box>

      <Box>
        {treeData?.children?.map(category => renderTree(category))}
      </Box>

      <ServiceDialog
        open={dialogOpen}
        onClose={() => setDialogOpen(false)}
        onSave={handleSaveService}
        initialData={editingService}
        categories={categories}
      />
    </Container>
  );
}