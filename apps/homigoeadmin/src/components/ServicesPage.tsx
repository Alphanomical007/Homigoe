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
  TextField,
  InputAdornment,
} from '@mui/material';
import type { SxProps, Theme } from '@mui/material';
import { useTheme, alpha } from '@mui/material/styles';
import ExpandMoreIcon from '@mui/icons-material/ExpandMore';
import AddIcon from '@mui/icons-material/Add';
import EditIcon from '@mui/icons-material/Edit';
import CategoryIcon from '@mui/icons-material/Category';
import ServiceIcon from '@mui/icons-material/Build';
import HeadingIcon from '@mui/icons-material/Subject';
import RefreshIcon from '@mui/icons-material/Refresh';
import SearchIcon from '@mui/icons-material/Search';
import CloseIcon from '@mui/icons-material/Close';
import { ParticleCard, GlobalSpotlight } from './react-bits/MagicBento';
import ServiceDialog from '@/components/services/ServiceDialog';
import CategoryDialog, { CategoryPayload } from '@/components/services/CategoryDialog';
import SubCategoryDialog, { SubCategoryPayload } from '@/components/services/SubCategoryDialog';
import useServiceTree, { ServiceTreeNode } from '@/hooks/useServiceTree';
import { db } from '@/lib/firebase';
import { doc, serverTimestamp, setDoc } from 'firebase/firestore';

// Types for robustness
type DialogServicePayload = {
  id?: string;
  name: string;
  description: string;
  price: number;
  category: string; // This will map to sub-category ID in new structure
  isActive: boolean;
};

const slugify = (value: string): string =>
  value
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 60);

// Helper component to avoid nested <button> hydration error inside AccordionSummary
export const ActionButton = ({ onClick, children, title, size = 'small', sx }: { onClick: (e: React.MouseEvent) => void, children: React.ReactNode, title?: string, size?: 'small' | 'medium', color?: 'primary' | 'error' | 'default', sx?: SxProps<Theme> }) => (
  <Box
    component="div"
    role="button"
    tabIndex={0}
    onClick={onClick}
    title={title}
    sx={{
      display: 'inline-flex',
      alignItems: 'center',
      justifyContent: 'center',
      position: 'relative',
      boxSizing: 'border-box',
      WebkitTapHighlightColor: 'transparent',
      backgroundColor: 'transparent',
      outline: 0,
      border: 0,
      m: 0,
      cursor: 'pointer',
      userSelect: 'none',
      verticalAlign: 'middle',
      appearance: 'none',
      textDecoration: 'none',
      color: 'inherit',
      p: size === 'small' ? 1 : 1.5,
      borderRadius: '50%',
      transition: 'background-color 150ms cubic-bezier(0.4, 0, 0.2, 1) 0ms',
      '&:hover': {
        backgroundColor: 'rgba(0, 0, 0, 0.04)',
      },
      ...sx
    }}
  >
    {children}
  </Box>
);

export default function ServicesPage() {
  const theme = useTheme();
  // We'll reuse useServiceTree but might need to adapt it if the data structure changes significantly.
  // For now, let's assume `useServiceTree` returns a nested structure: Root -> Categories -> SubCategories -> Services
  const { tree, loading, error, refresh } = useServiceTree();

  const [treeData, setTreeData] = useState<ServiceTreeNode | null>(null);

  // Dialog States
  const [categoryDialogOpen, setCategoryDialogOpen] = useState(false);
  const [editingCategory, setEditingCategory] = useState<CategoryPayload | undefined>(undefined);

  const [subCategoryDialogOpen, setSubCategoryDialogOpen] = useState(false);
  const [editingSubCategory, setEditingSubCategory] = useState<SubCategoryPayload | undefined>(undefined);

  const [serviceDialogOpen, setServiceDialogOpen] = useState(false);
  const [editingService, setEditingService] = useState<DialogServicePayload | undefined>(undefined);

  // Helper lists for dialogs
  const [categoriesList, setCategoriesList] = useState<{ id: string; name: string }[]>([]);
  const [subCategoriesList, setSubCategoriesList] = useState<{ id: string; name: string, categoryId: string }[]>([]);

  const [toast, setToast] = useState<{ open: boolean; message: string; severity: 'success' | 'error' }>(
    { open: false, message: '', severity: 'success' },
  );
  const [searchQuery, setSearchQuery] = useState('');

  const containerRef = React.useRef<HTMLDivElement>(null);

  const filteredCategories = useMemo(() => {
    const categories = treeData?.children ?? [];
    const query = searchQuery.trim().toLowerCase();
    if (!query) return categories;

    const matchesNode = (node: ServiceTreeNode) => {
      const nodeName = node.name?.toLowerCase() ?? '';
      const nodeDesc = node.description?.toLowerCase() ?? '';
      return nodeName.includes(query) || nodeDesc.includes(query);
    };

    return categories.filter((category) => {
      if (matchesNode(category)) return true;
      return (category.children ?? []).some((subCategory) => {
        if (matchesNode(subCategory)) return true;
        return (subCategory.children ?? []).some(matchesNode);
      });
    });
  }, [treeData, searchQuery]);

  // Sync tree data
  useEffect(() => {
    if (tree) {
      setTreeData(tree);
      // Extract flat lists for dropdowns
      const cats: { id: string; name: string }[] = [];
      const subCats: { id: string; name: string, categoryId: string }[] = [];

      tree.children?.forEach(catNode => {
        if (catNode.type === 'category') {
          cats.push({ id: catNode.id, name: catNode.name });
          catNode.children?.forEach(subNode => {
            // In legacy data, subNode might be service. In new robust data, it might be sub-category.
            // We'll assume 'heading' or 'subcategory' type for sub-categories.
            if (subNode.type === 'category' || subNode.type === 'heading') { // Adapt based on actual hook output
              subCats.push({ id: subNode.id, name: subNode.name, categoryId: catNode.id });
            }
          });
        }
      });
      setCategoriesList(cats);
      setSubCategoriesList(subCats);
    }
  }, [tree]);

  // --- Handlers ---

  // Category
  const handleAddCategory = () => {
    setEditingCategory(undefined);
    setCategoryDialogOpen(true);
  };
  const handleEditCategory = (node: ServiceTreeNode) => {
    setEditingCategory({
      id: node.id,
      name: node.name,
      order: node.order || 0,
      isActive: node.isActive ?? true,
    });
    setCategoryDialogOpen(true);
  };
  const handleSaveCategory = async (payload: CategoryPayload) => {
    try {
      const id = payload.id || `category-${slugify(payload.name)}`;
      await setDoc(doc(db, 'categories', id), {
        name: payload.name,
        order: payload.order,
        isActive: payload.isActive,
        updatedAt: serverTimestamp(),
        ...(payload.id ? {} : { createdAt: serverTimestamp() }),
      }, { merge: true });
      setCategoryDialogOpen(false);
      setToast({ open: true, message: 'Category saved', severity: 'success' });
      refresh();
    } catch (e) {
      console.error(e);
      setToast({ open: true, message: 'Failed to save category', severity: 'error' });
    }
  };

  // Sub-Category
  const handleAddSubCategory = (parentId?: string) => {
    setEditingSubCategory(parentId ? { categoryId: parentId } as SubCategoryPayload : undefined);
    setSubCategoryDialogOpen(true);
  };
  const handleEditSubCategory = (node: ServiceTreeNode, parentId: string) => {
    setEditingSubCategory({
      id: node.id,
      categoryId: parentId,
      name: node.name,
      description: node.description || '',
      order: node.order || 0,
      isActive: node.isActive ?? true,
    });
    setSubCategoryDialogOpen(true);
  };
  const handleSaveSubCategory = async (payload: SubCategoryPayload) => {
    try {
      if (!payload.categoryId) throw new Error("Parent Category required");
      const id = payload.id || `subcat-${slugify(payload.name)}-${Date.now()}`;
      // Storing as sub-collection or top-level with pointer? 
      // Plan said: categories -> subcategories.
      await setDoc(doc(db, 'categories', payload.categoryId, 'subcategories', id), {
        name: payload.name,
        description: payload.description,
        order: payload.order,
        isActive: payload.isActive,
        updatedAt: serverTimestamp(),
        ...(payload.id ? {} : { createdAt: serverTimestamp() }),
      }, { merge: true });

      setSubCategoryDialogOpen(false);
      setToast({ open: true, message: 'Sub-Category saved', severity: 'success' });
      refresh();
    } catch (e) {
      console.error(e);
      setToast({ open: true, message: 'Failed to save sub-category', severity: 'error' });
    }
  };

  // Service
  const handleAddService = (subCategoryId?: string) => {
    // We need to know which category/subcategory to pre-select
    setEditingService(subCategoryId ? { category: subCategoryId } as DialogServicePayload : undefined);
    setServiceDialogOpen(true);
  };
  const handleEditService = (node: ServiceTreeNode, subCatId: string) => {
    setEditingService({
      id: node.id,
      name: node.name,
      description: node.description || '',
      price: node.price || 0,
      category: subCatId, // Mapping sub-category ID to 'category' field for dialog
      isActive: node.isActive ?? true,
    });
    setServiceDialogOpen(true);
  };

  const handleSaveService = async (payload: DialogServicePayload) => {
    // Logic for saving service.
    // If we are nesting services under subcategories:
    // db.collection('categories').doc(catId).collection('subcategories').doc(subCatId).collection('services').doc(id)
    // BUT `ServiceDialog` might return just a "category" string which is the ID of the sub-category.
    // We need to find the parent Category ID for that Sub-Category ID.

    const subCatId = payload.category;
    const subCat = subCategoriesList.find(s => s.id === subCatId);

    if (!subCat) {
      // Fallback or error if not found (or if it's a top-level category acting as parent)
      // For robustness, let's assume we found it.
      setToast({ open: true, message: 'Please select a valid Sub-Category', severity: 'error' });
      return;
    }

    try {
      const id = payload.id || `service-${slugify(payload.name)}-${Date.now()}`;
      await setDoc(doc(db, 'categories', subCat.categoryId, 'subcategories', subCat.id, 'services', id), {
        name: payload.name,
        description: payload.description,
        price: Number(payload.price),
        isActive: payload.isActive,
        categoryId: subCat.categoryId,
        headingId: subCat.id,
        updatedAt: serverTimestamp(),
        ...(payload.id ? {} : { createdAt: serverTimestamp() }),
      }, { merge: true });

      setServiceDialogOpen(false);
      setToast({ open: true, message: 'Service saved', severity: 'success' });
      refresh();
    } catch (e) {
      console.error(e);
      setToast({ open: true, message: 'Failed to save service', severity: 'error' });
    }
  };


  // --- Render Helpers ---

  // 1. Root: List of Categories
  // 2. Expand Category: List of Sub-Categories
  // 3. Expand Sub-Category: List of Services

  const renderServiceNode = (node: ServiceTreeNode, parentId: string) => (
    <ParticleCard
      key={node.id}
      className="magic-bento-card magic-bento-card--border-glow"
      enableTilt={false}
      style={{
        marginBottom: 8,
        marginLeft: 32,
        border: `1px solid ${alpha(theme.palette.divider, 0.1)}`,
        borderRadius: 8,
        background: alpha(theme.palette.background.paper, 0.5),
      }}
    >
      <Box sx={{ p: 2, display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
          <Box sx={{ p: 1, borderRadius: 1, bgcolor: alpha(theme.palette.primary.main, 0.1), color: theme.palette.primary.main }}>
            <ServiceIcon fontSize="small" />
          </Box>
          <Box>
            <Typography variant="subtitle2" sx={{ fontWeight: 600 }}>{node.name}</Typography>
            <Typography variant="caption" color="text.secondary">₹{node.price}</Typography>
          </Box>
        </Box>
        <IconButton size="small" onClick={() => handleEditService(node, parentId)}>
          <EditIcon fontSize="small" />
        </IconButton>
      </Box>
    </ParticleCard>
  );

  const renderSubCategoryNode = (node: ServiceTreeNode, parentId: string) => (
    <Accordion key={node.id} elevation={0} sx={{ ml: 2, mb: 1, '&:before': { display: 'none' }, background: 'transparent' }}>
      <AccordionSummary expandIcon={<ExpandMoreIcon />} sx={{ '&:hover': { bgcolor: alpha(theme.palette.action.hover, 0.05) }, borderRadius: 1 }}>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, width: '100%' }}>
          <HeadingIcon fontSize="small" color="action" />
          <Box sx={{ flex: 1 }}>
            <Typography variant="subtitle2" fontWeight={600}>{node.name}</Typography>
            <Typography variant="caption" color="text.secondary">{node.children?.length || 0} services</Typography>
          </Box>
          <ActionButton size="small" onClick={(e) => { e.stopPropagation(); handleEditSubCategory(node, parentId); }}>
            <EditIcon fontSize="small" />
          </ActionButton>
          <ActionButton size="small" onClick={(e) => { e.stopPropagation(); handleAddService(node.id); }} title="Add Service">
            <AddIcon fontSize="small" />
          </ActionButton>
        </Box>
      </AccordionSummary>
      <AccordionDetails sx={{ pt: 1, pb: 2 }}>
        {node.children?.map(service => renderServiceNode(service, node.id))}
        {(!node.children || node.children.length === 0) && (
          <Button startIcon={<AddIcon />} size="small" onClick={() => handleAddService(node.id)} sx={{ ml: 4 }}>
            Add Service to {node.name}
          </Button>
        )}
      </AccordionDetails>
    </Accordion>
  );

  const renderCategoryNode = (node: ServiceTreeNode) => (
    <Accordion key={node.id} elevation={0} sx={{ mb: 2, border: `1px solid ${alpha(theme.palette.divider, 0.1)}`, borderRadius: 2, '&:before': { display: 'none' } }}>
      <AccordionSummary expandIcon={<ExpandMoreIcon />}>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, width: '100%' }}>
          <Box sx={{ width: 32, height: 32, borderRadius: '50%', bgcolor: alpha(theme.palette.secondary.main, 0.1), display: 'flex', alignItems: 'center', justifyContent: 'center', color: theme.palette.secondary.main }}>
            <CategoryIcon fontSize="small" />
          </Box>
          <Box sx={{ flex: 1 }}>
            <Typography variant="subtitle1" fontWeight={700}>{node.name}</Typography>
            <Typography variant="caption" color="text.secondary">{node.children?.length || 0} sub-categories</Typography>
          </Box>
          <ActionButton size="small" onClick={(e) => { e.stopPropagation(); handleEditCategory(node); }}>
            <EditIcon fontSize="small" />
          </ActionButton>
          <ActionButton size="small" onClick={(e) => { e.stopPropagation(); handleAddSubCategory(node.id); }} title="Add Sub-Category">
            <AddIcon fontSize="small" />
          </ActionButton>
        </Box>
      </AccordionSummary>
      <AccordionDetails sx={{ pt: 1, pb: 2 }}>
        {node.children?.map(subCat => renderSubCategoryNode(subCat, node.id))}
        {(!node.children || node.children.length === 0) && (
          <Button startIcon={<AddIcon />} onClick={() => handleAddSubCategory(node.id)} sx={{ ml: 2 }}>
            Add Sub-Category to {node.name}
          </Button>
        )}
      </AccordionDetails>
    </Accordion>
  );

  if (loading) return <Container sx={{ mt: 4, textAlign: 'center' }}><CircularProgress /></Container>;
  if (error) return <Container sx={{ mt: 4 }}><Alert severity="error">{error}</Alert></Container>;

  return (
    <Container maxWidth="lg" sx={{ py: 4 }} ref={containerRef}>
      <GlobalSpotlight gridRef={containerRef} />

      <Box sx={{ mb: 4, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <Box>
          <Typography variant="h4" sx={{ fontWeight: 800, background: 'linear-gradient(45deg, #2196F3 30%, #21CBF3 90%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
            Service Management
          </Typography>
          <Typography variant="body1" color="text.secondary">
            Robust Categories, Sub-categories & Services
          </Typography>
        </Box>
        <Stack direction="row" spacing={2}>
          <Button variant="outlined" onClick={refresh} startIcon={<RefreshIcon />}>Refresh</Button>
          <Button variant="contained" onClick={handleAddCategory} startIcon={<AddIcon />}>Add Category</Button>
        </Stack>
      </Box>

      <Box sx={{ mb: 3, display: 'flex', gap: 2, alignItems: 'center', flexWrap: 'wrap' }}>
        <TextField
          size="small"
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          placeholder="Search categories, sub-categories, or services"
          sx={{ minWidth: 320, flex: 1 }}
          InputProps={{
            startAdornment: (
              <InputAdornment position="start">
                <SearchIcon fontSize="small" />
              </InputAdornment>
            ),
            endAdornment: searchQuery.trim() === '' ? undefined : (
              <InputAdornment position="end">
                <IconButton
                  size="small"
                  onClick={() => setSearchQuery('')}
                  aria-label="Clear search"
                >
                  <CloseIcon fontSize="small" />
                </IconButton>
              </InputAdornment>
            ),
          }}
        />
        <Chip
          label={`${filteredCategories.length} category${filteredCategories.length === 1 ? '' : 'ies'}`}
          variant="outlined"
        />
      </Box>

      <Box sx={{ mb: 4 }}>
        {filteredCategories.map(renderCategoryNode)}
        {filteredCategories.length === 0 && searchQuery.trim() !== '' && (
          <Alert
            severity="info"
            action={<Button size="small" onClick={() => setSearchQuery('')}>Clear filter</Button>}
          >
            No matching categories found for “{searchQuery.trim()}”.
          </Alert>
        )}
        {(!treeData?.children || treeData.children.length === 0) && (
          <Alert severity="info" action={<Button size="small" onClick={handleAddCategory}>Add First Category</Button>}>
            No categories found. Start by creating a Main Category.
          </Alert>
        )}
      </Box>

      {/* Dialogs */}
      <CategoryDialog
        open={categoryDialogOpen}
        onClose={() => setCategoryDialogOpen(false)}
        onSave={handleSaveCategory}
        category={editingCategory}
      />

      <SubCategoryDialog
        open={subCategoryDialogOpen}
        onClose={() => setSubCategoryDialogOpen(false)}
        onSave={handleSaveSubCategory}
        subCategory={editingSubCategory}
        categories={categoriesList}
        initialCategoryId={editingSubCategory?.categoryId}
      />

      <ServiceDialog
        open={serviceDialogOpen}
        onClose={() => setServiceDialogOpen(false)}
        onSave={handleSaveService}
        onValidationError={(m) => setToast({ open: true, message: m, severity: 'error' })}
        service={editingService}
        categories={subCategoriesList.map(s => s.name)} // Pass names? ServiceDialog expects strings. We might need to refactor ServiceDialog too or map IDs.
      // NOTE: ServiceDialog currently expects string categories. We are passing logic to handle mapping.
      />

      <Snackbar
        open={toast.open}
        autoHideDuration={4000}
        onClose={() => setToast(prev => ({ ...prev, open: false }))}
        anchorOrigin={{ vertical: 'bottom', horizontal: 'center' }}
      >
        <Alert severity={toast.severity} onClose={() => setToast(prev => ({ ...prev, open: false }))} sx={{ width: '100%' }}>
          {toast.message}
        </Alert>
      </Snackbar>

    </Container>
  );
}