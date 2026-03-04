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
  Switch,
  MenuItem,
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
import { doc, onSnapshot, serverTimestamp, setDoc } from 'firebase/firestore';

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

const parseUniqueNames = (rawInput: string): string[] => {
  const names = rawInput
    .split(/[\n,]+/)
    .map((item) => item.trim())
    .filter((item) => item.length > 0);

  const seen = new Set<string>();
  const uniqueNames: string[] = [];
  for (const name of names) {
    const key = name.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    uniqueNames.push(name);
  }

  return uniqueNames;
};

const upsertByNames = async (
  names: string[],
  writer: (name: string, index: number) => Promise<void>,
) => {
  await Promise.all(names.map((name, index) => writer(name, index)));
};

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

const AddNamesRow = ({
  value,
  onChange,
  placeholder,
  onSubmit,
  isLoading,
  buttonLabel,
  mb = 3,
  containerSx,
}: {
  value: string;
  onChange: (value: string) => void;
  placeholder: string;
  onSubmit: () => void;
  isLoading: boolean;
  buttonLabel: string;
  mb?: number;
  containerSx?: SxProps<Theme>;
}) => (
  <Box sx={{ mb, display: 'flex', gap: 1.5, alignItems: 'center', flexWrap: 'wrap', ...containerSx }}>
    <TextField
      size="small"
      value={value}
      onChange={(e) => onChange(e.target.value)}
      placeholder={placeholder}
      sx={{ minWidth: { xs: 220, sm: 320 }, flex: 1 }}
    />
    <Button
      variant="outlined"
      onClick={onSubmit}
      disabled={isLoading}
      startIcon={<AddIcon />}
    >
      {isLoading ? 'Adding...' : buttonLabel}
    </Button>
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
  const [busySwitches, setBusySwitches] = useState<Set<string>>(new Set());
  const [searchQuery, setSearchQuery] = useState('');
  const [isBootstrapping, setIsBootstrapping] = useState(false);
  const [showInactiveOnly, setShowInactiveOnly] = useState(false);
  const [categoryInput, setCategoryInput] = useState('');
  const [isAddingCategories, setIsAddingCategories] = useState(false);
  const [subCategoryInput, setSubCategoryInput] = useState('');
  const [subCategoryParentId, setSubCategoryParentId] = useState('');
  const [isAddingSubCategories, setIsAddingSubCategories] = useState(false);
  const [serviceInput, setServiceInput] = useState('');
  const [serviceSubCategoryId, setServiceSubCategoryId] = useState('');
  const [servicePrice, setServicePrice] = useState('499');
  const [isAddingServices, setIsAddingServices] = useState(false);
  const [offerMetrics, setOfferMetrics] = useState<{
    totalAccepted: number;
    totalDeclined: number;
    totalExpired: number;
    todayAccepted: number;
    todayDeclined: number;
    todayExpired: number;
  }>({
    totalAccepted: 0,
    totalDeclined: 0,
    totalExpired: 0,
    todayAccepted: 0,
    todayDeclined: 0,
    todayExpired: 0,
  });

  const containerRef = React.useRef<HTMLDivElement>(null);

  const filteredCategories = useMemo(() => {
    const categories = treeData?.children ?? [];
    const query = searchQuery.trim().toLowerCase();
    const matchesNode = (node: ServiceTreeNode) => {
      const nodeName = node.name?.toLowerCase() ?? '';
      const nodeDesc = node.description?.toLowerCase() ?? '';
      return nodeName.includes(query) || nodeDesc.includes(query);
    };

    const hasInactiveNode = (node: ServiceTreeNode): boolean => {
      if (!(node.isActive ?? true)) return true;
      return (node.children ?? []).some(hasInactiveNode);
    };

    const searched = query
      ? categories.filter((category) => {
          if (matchesNode(category)) return true;
          return (category.children ?? []).some((subCategory) => {
            if (matchesNode(subCategory)) return true;
            return (subCategory.children ?? []).some(matchesNode);
          });
        })
      : categories;

    if (!showInactiveOnly) {
      return searched;
    }

    return searched.filter(hasInactiveNode);
  }, [treeData, searchQuery, showInactiveOnly]);

  const statusSummary = useMemo(() => {
    let activeCategories = 0;
    let inactiveCategories = 0;
    let activeSubCategories = 0;
    let inactiveSubCategories = 0;
    let activeServices = 0;
    let inactiveServices = 0;

    for (const category of filteredCategories) {
      if (category.isActive ?? true) {
        activeCategories += 1;
      } else {
        inactiveCategories += 1;
      }

      for (const subCategory of category.children ?? []) {
        if (subCategory.isActive ?? true) {
          activeSubCategories += 1;
        } else {
          inactiveSubCategories += 1;
        }

        for (const service of subCategory.children ?? []) {
          if (service.isActive ?? true) {
            activeServices += 1;
          } else {
            inactiveServices += 1;
          }
        }
      }
    }

    return {
      activeCategories,
      inactiveCategories,
      activeSubCategories,
      inactiveSubCategories,
      activeServices,
      inactiveServices,
    };
  }, [filteredCategories]);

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

  useEffect(() => {
    const summaryRef = doc(db, 'ops_metrics', 'job_offer_status_summary');
    const today = new Date();
    const dayKey = `${today.getUTCFullYear()}-${String(today.getUTCMonth() + 1).padStart(2, '0')}-${String(today.getUTCDate()).padStart(2, '0')}`;
    const dayRef = doc(db, 'ops_metrics', 'job_offer_status_daily', 'days', dayKey);

    const unsubscribeSummary = onSnapshot(summaryRef, (snapshot) => {
      const data = snapshot.data() as { totals?: Record<string, unknown> } | undefined;
      const totals = data?.totals ?? {};
      setOfferMetrics((prev) => ({
        ...prev,
        totalAccepted: Number(totals.accepted ?? 0),
        totalDeclined: Number(totals.declined ?? 0),
        totalExpired: Number(totals.expired ?? 0),
      }));
    }, (snapshotError) => {
      console.error('Error fetching service-page offer summary metrics:', snapshotError);
    });

    const unsubscribeDaily = onSnapshot(dayRef, (snapshot) => {
      const data = snapshot.data() as { counts?: Record<string, unknown> } | undefined;
      const counts = data?.counts ?? {};
      setOfferMetrics((prev) => ({
        ...prev,
        todayAccepted: Number(counts.accepted ?? 0),
        todayDeclined: Number(counts.declined ?? 0),
        todayExpired: Number(counts.expired ?? 0),
      }));
    }, (snapshotError) => {
      console.error('Error fetching service-page daily offer metrics:', snapshotError);
    });

    return () => {
      unsubscribeSummary();
      unsubscribeDaily();
    };
  }, []);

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

  const updateNodeActive = async (
    nodeType: 'category' | 'heading' | 'service',
    node: ServiceTreeNode,
    parentCategoryId?: string,
    parentHeadingId?: string,
  ) => {
    const key = `${nodeType}:${node.id}`;
    setBusySwitches((prev) => new Set(prev).add(key));

    try {
      const nextIsActive = !(node.isActive ?? true);

      if (nodeType === 'category') {
        await setDoc(
          doc(db, 'categories', node.id),
          {
            isActive: nextIsActive,
            updatedAt: serverTimestamp(),
          },
          { merge: true },
        );
      } else if (nodeType === 'heading') {
        if (!parentCategoryId) throw new Error('Missing parent category');
        await setDoc(
          doc(db, 'categories', parentCategoryId, 'subcategories', node.id),
          {
            isActive: nextIsActive,
            updatedAt: serverTimestamp(),
          },
          { merge: true },
        );
      } else {
        if (!parentCategoryId || !parentHeadingId) {
          throw new Error('Missing hierarchy for service');
        }
        await setDoc(
          doc(db, 'categories', parentCategoryId, 'subcategories', parentHeadingId, 'services', node.id),
          {
            isActive: nextIsActive,
            updatedAt: serverTimestamp(),
          },
          { merge: true },
        );
      }

      setToast({
        open: true,
        message: `${node.name} is now ${nextIsActive ? 'ON' : 'OFF'}`,
        severity: 'success',
      });
      refresh();
    } catch (e) {
      console.error(e);
      setToast({
        open: true,
        message: `Failed to update ${node.name}`,
        severity: 'error',
      });
    } finally {
      setBusySwitches((prev) => {
        const next = new Set(prev);
        next.delete(key);
        return next;
      });
    }
  };

  const bootstrapStarterCategories = async () => {
    const starterCategories: Array<{ id: string; name: string; order: number }> = [
      { id: 'cleaning', name: 'Home Cleaning', order: 1 },
      { id: 'appliance', name: 'Appliance Services', order: 2 },
      { id: 'beauty', name: 'Beauty & Salon', order: 3 },
      { id: 'food-delivery', name: 'Food Delivery', order: 4 },
      { id: 'grocery', name: 'Grocery & Convenience', order: 5 },
      { id: 'mobility', name: 'Taxi & Ride', order: 6 },
      { id: 'medicine', name: 'Medicine & Pharmacy', order: 7 },
      { id: 'travel', name: 'Hotel & Travel', order: 8 },
    ];

    try {
      setIsBootstrapping(true);
      await Promise.all(
        starterCategories.map((category) =>
          setDoc(
            doc(db, 'categories', category.id),
            {
              name: category.name,
              order: category.order,
              isActive: true,
              updatedAt: serverTimestamp(),
              createdAt: serverTimestamp(),
            },
            { merge: true },
          ),
        ),
      );

      setToast({
        open: true,
        message: `Starter categories synced (${starterCategories.length})`,
        severity: 'success',
      });
      refresh();
    } catch (e) {
      console.error(e);
      setToast({
        open: true,
        message: 'Failed to sync starter categories',
        severity: 'error',
      });
    } finally {
      setIsBootstrapping(false);
    }
  };

  const runAddFlow = async ({
    setLoading,
    upsert,
    onSuccess,
    successMessage,
    failureMessage,
  }: {
    setLoading: React.Dispatch<React.SetStateAction<boolean>>;
    upsert: () => Promise<void>;
    onSuccess: () => void;
    successMessage: string;
    failureMessage: string;
  }) => {
    try {
      setLoading(true);
      await upsert();
      onSuccess();
      setToast({ open: true, message: successMessage, severity: 'success' });
      refresh();
    } catch (error) {
      console.error(error);
      setToast({ open: true, message: failureMessage, severity: 'error' });
    } finally {
      setLoading(false);
    }
  };

  const addCategories = async () => {
    const raw = categoryInput.trim();
    if (!raw) {
      setToast({ open: true, message: 'Enter category names to add', severity: 'error' });
      return;
    }

    const uniqueNames = parseUniqueNames(raw);
    if (uniqueNames.length === 0) {
      setToast({ open: true, message: 'No valid category names found', severity: 'error' });
      return;
    }

    await runAddFlow({
      setLoading: setIsAddingCategories,
      upsert: () =>
        upsertByNames(uniqueNames, (name) =>
          setDoc(
            doc(db, 'categories', slugify(name)),
            {
              name,
              isActive: true,
              updatedAt: serverTimestamp(),
              createdAt: serverTimestamp(),
            },
            { merge: true },
          ),
        ),
      onSuccess: () => setCategoryInput(''),
      successMessage: `Added/updated ${uniqueNames.length} categories`,
      failureMessage: 'Category add failed',
    });
  };

  const addSubCategories = async () => {
    if (!subCategoryParentId.trim()) {
      setToast({ open: true, message: 'Select a parent category first', severity: 'error' });
      return;
    }

    const raw = subCategoryInput.trim();
    if (!raw) {
      setToast({ open: true, message: 'Enter sub-category names to add', severity: 'error' });
      return;
    }

    const uniqueNames = parseUniqueNames(raw);
    if (uniqueNames.length === 0) {
      setToast({ open: true, message: 'No valid sub-category names found', severity: 'error' });
      return;
    }

    await runAddFlow({
      setLoading: setIsAddingSubCategories,
      upsert: () =>
        upsertByNames(uniqueNames, (name, index) =>
          setDoc(
            doc(db, 'categories', subCategoryParentId, 'subcategories', slugify(name)),
            {
              name,
              description: '',
              order: index + 1,
              isActive: true,
              updatedAt: serverTimestamp(),
              createdAt: serverTimestamp(),
            },
            { merge: true },
          ),
        ),
      onSuccess: () => setSubCategoryInput(''),
      successMessage: `Added/updated ${uniqueNames.length} sub-categories`,
      failureMessage: 'Sub-category add failed',
    });
  };

  const addServices = async () => {
    const selectedSubCategoryId = serviceSubCategoryId.trim();
    if (!selectedSubCategoryId) {
      setToast({ open: true, message: 'Select a sub-category first', severity: 'error' });
      return;
    }

    const subCategory = subCategoriesList.find((item) => item.id === selectedSubCategoryId);
    if (!subCategory) {
      setToast({ open: true, message: 'Invalid sub-category selection', severity: 'error' });
      return;
    }

    const parsedPrice = Number(servicePrice);
    if (!Number.isFinite(parsedPrice) || parsedPrice < 0) {
      setToast({ open: true, message: 'Enter a valid default price', severity: 'error' });
      return;
    }

    const raw = serviceInput.trim();
    if (!raw) {
      setToast({ open: true, message: 'Enter service names to add', severity: 'error' });
      return;
    }

    const uniqueNames = parseUniqueNames(raw);
    if (uniqueNames.length === 0) {
      setToast({ open: true, message: 'No valid service names found', severity: 'error' });
      return;
    }

    await runAddFlow({
      setLoading: setIsAddingServices,
      upsert: () =>
        upsertByNames(uniqueNames, (name) =>
          setDoc(
            doc(db, 'categories', subCategory.categoryId, 'subcategories', subCategory.id, 'services', slugify(name)),
            {
              name,
              description: '',
              price: parsedPrice,
              categoryId: subCategory.categoryId,
              headingId: subCategory.id,
              isActive: true,
              updatedAt: serverTimestamp(),
              createdAt: serverTimestamp(),
            },
            { merge: true },
          ),
        ),
      onSuccess: () => setServiceInput(''),
      successMessage: `Added/updated ${uniqueNames.length} services`,
      failureMessage: 'Service add failed',
    });
  };


  // --- Render Helpers ---

  // 1. Root: List of Categories
  // 2. Expand Category: List of Sub-Categories
  // 3. Expand Sub-Category: List of Services

  const renderServiceNode = (
    node: ServiceTreeNode,
    parentCategoryId: string,
    parentHeadingId: string,
  ) => (
    <ParticleCard
      key={node.id}
      className="magic-bento-card magic-bento-card--border-glow"
      enableTilt={false}
      style={{
        marginBottom: 8,
        marginLeft: 32,
        border: `1px solid ${alpha(theme.palette.divider, 0.1)}`,
        borderRadius: 8,
        opacity: node.isActive ?? true ? 1 : 0.6,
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
            <Stack direction="row" spacing={1} alignItems="center">
              <Typography variant="caption" color="text.secondary">₹{node.price}</Typography>
              <Chip
                size="small"
                label={(node.isActive ?? true) ? 'ON' : 'OFF'}
                color={(node.isActive ?? true) ? 'success' : 'default'}
                variant="outlined"
              />
            </Stack>
          </Box>
        </Box>
        <Stack direction="row" spacing={0.5} alignItems="center">
          <Switch
            size="small"
            checked={node.isActive ?? true}
            disabled={busySwitches.has(`service:${node.id}`)}
            onChange={(e) => {
              e.stopPropagation();
              void updateNodeActive('service', node, parentCategoryId, parentHeadingId);
            }}
          />
          <IconButton size="small" onClick={() => handleEditService(node, parentHeadingId)}>
            <EditIcon fontSize="small" />
          </IconButton>
        </Stack>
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
          <Chip
            size="small"
            label={(node.isActive ?? true) ? 'ON' : 'OFF'}
            color={(node.isActive ?? true) ? 'success' : 'default'}
            variant="outlined"
          />
          <Switch
            size="small"
            checked={node.isActive ?? true}
            disabled={busySwitches.has(`heading:${node.id}`)}
            onClick={(e) => e.stopPropagation()}
            onChange={(e) => {
              e.stopPropagation();
              void updateNodeActive('heading', node, parentId);
            }}
          />
          <ActionButton size="small" onClick={(e) => { e.stopPropagation(); handleEditSubCategory(node, parentId); }}>
            <EditIcon fontSize="small" />
          </ActionButton>
        </Box>
      </AccordionSummary>
      <AccordionDetails sx={{ pt: 1, pb: 2 }}>
        {node.children?.map(service => renderServiceNode(service, parentId, node.id))}
        {(!node.children || node.children.length === 0) && null}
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
          <Chip
            size="small"
            label={(node.isActive ?? true) ? 'ON' : 'OFF'}
            color={(node.isActive ?? true) ? 'success' : 'default'}
            variant="outlined"
          />
          <Switch
            size="small"
            checked={node.isActive ?? true}
            disabled={busySwitches.has(`category:${node.id}`)}
            onClick={(e) => e.stopPropagation()}
            onChange={(e) => {
              e.stopPropagation();
              void updateNodeActive('category', node);
            }}
          />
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
    <Container maxWidth="xl" sx={{ py: { xs: 2.5, md: 4 } }} ref={containerRef}>
      <GlobalSpotlight gridRef={containerRef} />

      <Box sx={{ mb: 4, maxWidth: 1200, mx: 'auto' }}>
        <Box
          sx={{
            display: 'flex',
            flexWrap: 'wrap',
            gap: 2,
            justifyContent: 'space-between',
            alignItems: { xs: 'flex-start', md: 'center' },
          }}
        >
          <Box>
            <Typography variant="h4" sx={{ fontWeight: 800, color: 'text.primary' }}>
              Service Management
            </Typography>
            <Typography variant="body1" color="text.secondary">
              Robust Categories, Sub-categories & Services
            </Typography>
          </Box>
          <Stack direction="row" spacing={1.25} useFlexGap flexWrap="wrap">
            <Button variant="outlined" onClick={refresh} startIcon={<RefreshIcon />}>Refresh</Button>
            <Button
              variant="outlined"
              onClick={bootstrapStarterCategories}
              disabled={isBootstrapping}
              startIcon={<CategoryIcon />}
            >
              {isBootstrapping ? 'Syncing...' : 'Sync Starter Categories'}
            </Button>
            <Button variant="contained" onClick={handleAddCategory} startIcon={<AddIcon />}>Add Category</Button>
          </Stack>
        </Box>
      </Box>

      <Box sx={{ maxWidth: 1200, mx: 'auto' }}>
        <AddNamesRow
          mb={2}
          value={categoryInput}
          onChange={setCategoryInput}
          placeholder="Add category names (one or many, comma or newline separated)"
          onSubmit={addCategories}
          isLoading={isAddingCategories}
          buttonLabel="Add Categories"
        />

      <Box sx={{ mb: 3, display: 'flex', gap: 1.5, alignItems: 'center', flexWrap: 'wrap' }}>
        <TextField
          size="small"
          select
          value={subCategoryParentId}
          onChange={(e) => setSubCategoryParentId(e.target.value)}
          label="Parent Category"
          sx={{ minWidth: { xs: 180, sm: 220 } }}
        >
          {categoriesList.map((category) => (
            <MenuItem key={category.id} value={category.id}>
              {category.name}
            </MenuItem>
          ))}
        </TextField>
        <TextField
          size="small"
          value={subCategoryInput}
          onChange={(e) => setSubCategoryInput(e.target.value)}
          placeholder="Add sub-category names (one or many, comma or newline separated)"
          sx={{ minWidth: { xs: 220, sm: 320 }, flex: 1 }}
        />
        <Button
          variant="outlined"
          onClick={addSubCategories}
          disabled={isAddingSubCategories}
          startIcon={<AddIcon />}
        >
          {isAddingSubCategories ? 'Adding...' : 'Add Sub-categories'}
        </Button>
      </Box>

      <Box sx={{ mb: 3, display: 'flex', gap: 1.5, alignItems: 'center', flexWrap: 'wrap' }}>
        <TextField
          size="small"
          select
          value={serviceSubCategoryId}
          onChange={(e) => setServiceSubCategoryId(e.target.value)}
          label="Sub-category"
          sx={{ minWidth: { xs: 180, sm: 220 } }}
        >
          {subCategoriesList.map((subCategory) => (
            <MenuItem key={subCategory.id} value={subCategory.id}>
              {subCategory.name}
            </MenuItem>
          ))}
        </TextField>
        <TextField
          size="small"
          type="number"
          label="Default Price"
          value={servicePrice}
          onChange={(e) => setServicePrice(e.target.value)}
          sx={{ width: 150 }}
          inputProps={{ min: 0 }}
        />
        <AddNamesRow
          mb={0}
          containerSx={{ flex: 1, minWidth: { xs: 220, sm: 320 } }}
          value={serviceInput}
          onChange={setServiceInput}
          placeholder="Add service names (one or many, comma or newline separated)"
          onSubmit={addServices}
          isLoading={isAddingServices}
          buttonLabel="Add Services"
        />
      </Box>

      <Box sx={{ mb: 3, display: 'flex', gap: 2, alignItems: 'center', flexWrap: 'wrap' }}>
        <TextField
          size="small"
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          placeholder="Search categories, sub-categories, or services"
          sx={{ minWidth: { xs: 220, sm: 320 }, flex: 1 }}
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
        <Chip
          label={`ON ${statusSummary.activeCategories}/${statusSummary.activeSubCategories}/${statusSummary.activeServices}`}
          color="success"
          variant="outlined"
        />
        <Chip
          label={`OFF ${statusSummary.inactiveCategories}/${statusSummary.inactiveSubCategories}/${statusSummary.inactiveServices}`}
          color="default"
          variant="outlined"
        />
        <Chip
          clickable
          onClick={() => setShowInactiveOnly((prev) => !prev)}
          label={showInactiveOnly ? 'Showing Inactive Only' : 'Show Inactive Only'}
          color={showInactiveOnly ? 'warning' : 'default'}
          variant={showInactiveOnly ? 'filled' : 'outlined'}
        />
      </Box>

      <Box sx={{ mb: 3, display: 'flex', gap: 1.5, alignItems: 'center', flexWrap: 'wrap' }}>
        <Chip label={`Bookings Accepted (Today/Total): ${offerMetrics.todayAccepted}/${offerMetrics.totalAccepted}`} color="success" variant="outlined" />
        <Chip label={`Bookings Declined (Today/Total): ${offerMetrics.todayDeclined}/${offerMetrics.totalDeclined}`} color="warning" variant="outlined" />
        <Chip label={`Bookings Expired (Today/Total): ${offerMetrics.todayExpired}/${offerMetrics.totalExpired}`} color="error" variant="outlined" />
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