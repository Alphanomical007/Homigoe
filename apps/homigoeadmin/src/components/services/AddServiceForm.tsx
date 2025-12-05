'use client';

import React, { useCallback, useEffect, useRef, useState } from 'react';
import { useRouter } from 'next/navigation';
import {
  Box,
  Paper,
  Typography,
  Button,
  TextField,
  IconButton,
  Stack,
  Card,
  CardContent,
  Collapse,
  Divider,
  Avatar,
  Menu,
  MenuItem,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Chip,
  Switch,
  FormControlLabel,
  InputAdornment,
  Alert,
  Tooltip,
  CircularProgress,
  Snackbar,
} from '@mui/material';
import {
  ArrowBack as ArrowBackIcon,
  Add as AddIcon,
  Delete as DeleteIcon,
  Edit as EditIcon,
  Image as ImageIcon,
  ExpandMore as ExpandMoreIcon,
  ExpandLess as ExpandLessIcon,
  Category as CategoryIcon,
  Label as LabelIcon,
  AttachMoney as MoneyIcon,
  Save as SaveIcon,
  MoreVert as MoreVertIcon,
  DragIndicator as DragIcon,
  Folder as FolderIcon,
  FolderOpen as FolderOpenIcon,
  CheckCircle as CheckCircleIcon,
} from '@mui/icons-material';
import { useAuth } from '@/contexts/AuthContext';
import useServiceTree from '@/hooks/useServiceTree';
import { db } from '@/lib/firebase';
import { collection, doc, serverTimestamp, setDoc } from 'firebase/firestore';

// Types for our hierarchical structure
interface ServiceNode {
  id: string;
  name: string;
  type: 'category' | 'heading' | 'service';
  image?: string;
  children?: ServiceNode[];
  // Service-specific fields
  price?: number;
  description?: string;
  duration?: number;
  isActive?: boolean;
  // UI state
  expanded?: boolean;
  order?: number;
}

// Initial demo structure
const initialTree: ServiceNode = {
  id: 'root',
  name: 'Root',
  type: 'category',
  expanded: true,
  children: [],
};

interface HeadingPayload {
  id: string;
  categoryId: string;
  name: string;
  image?: string;
  order: number;
}

interface CategoryPayload {
  id: string;
  name: string;
  image?: string;
  order: number;
  headings: HeadingPayload[];
}

interface ServicePayload {
  id: string;
  name: string;
  image?: string;
  description?: string;
  price: number;
  duration: number;
  isActive: boolean;
  categoryId: string;
  categoryName: string;
  headingId?: string | null;
  headingName?: string | null;
  order: number;
}

interface ServiceTreePayload {
  categories: CategoryPayload[];
  services: ServicePayload[];
}

const slugify = (value: string): string => {
  return value
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 60);
};

const cloneTree = (node: ServiceNode): ServiceNode => {
  return {
    ...node,
    children: node.children?.map(cloneTree),
  };
};

const idExistsInTree = (node: ServiceNode, id: string): boolean => {
  if (node.id === id) {
    return true;
  }

  return Boolean(node.children?.some((child) => idExistsInTree(child, id)));
};

const generateNodeId = (root: ServiceNode, type: ServiceNode['type'], name: string): string => {
  const baseSlug = slugify(name);
  const baseId = baseSlug ? `${type}-${baseSlug}` : `${type}-${Date.now()}`;

  if (!idExistsInTree(root, baseId)) {
    return baseId;
  }

  let counter = 1;
  let candidate = `${baseId}-${counter}`;
  while (idExistsInTree(root, candidate)) {
    counter += 1;
    candidate = `${baseId}-${counter}`;
  }

  return candidate;
};

const normalizeIncomingTree = (incoming: ServiceNode | null | undefined): ServiceNode => {
  if (!incoming) {
    return cloneTree(initialTree);
  }

  if (incoming.id !== 'root') {
    return {
      ...cloneTree(initialTree),
      children: incoming.children?.map(cloneTree) ?? [],
    };
  }

  return cloneTree(incoming);
};

const validateTree = (root: ServiceNode): string | null => {
  if (!root.children || root.children.length === 0) {
    return 'Add at least one category with services before saving.';
  }

  let serviceCount = 0;
  let invalidRootNode = false;

  const traverse = (node: ServiceNode, context: { categoryName?: string }) => {
    if (node.type === 'service') {
      serviceCount += 1;
      if (!context.categoryName) {
        invalidRootNode = true;
      }
      return;
    }

    if (node.type === 'category' && (!node.children || node.children.length === 0)) {
      invalidRootNode = true;
    }

    node.children?.forEach((child) => {
      const nextCategoryName = node.type === 'category'
        ? node.name
        : node.type === 'heading' && !context.categoryName
          ? node.name
          : context.categoryName;
      traverse(child, {
        categoryName: nextCategoryName,
      });
    });
  };

  root.children.forEach((child) => {
    const isCategoryLike = child.type === 'category' || child.type === 'heading';
    if (!isCategoryLike) {
      invalidRootNode = true;
    }
    traverse(child, { categoryName: isCategoryLike ? child.name : undefined });
  });

  if (invalidRootNode) {
    return 'Ensure services are nested inside categories before saving.';
  }

  if (serviceCount === 0) {
    return 'Add at least one service before saving.';
  }

  return null;
};

const buildPayloadFromTree = (root: ServiceNode): ServiceTreePayload => {
  const categories: CategoryPayload[] = [];
  const services: ServicePayload[] = [];
  const categoryMap = new Map<string, CategoryPayload>();

  const traverse = (
    node: ServiceNode,
    context: { categoryId?: string; categoryName?: string; headingId?: string | null; headingName?: string | null },
    order: number,
  ) => {
    if (node.type === 'heading' && !context.categoryId) {
      const syntheticCategory: ServiceNode = {
        ...node,
        id: node.id?.startsWith('heading-') ? `category-${slugify(node.name)}` : node.id,
        type: 'category',
      };
      traverse(syntheticCategory, context, order);
      return;
    }

    if (node.type === 'category') {
      const categoryId = node.id || generateNodeId(root, 'category', node.name);
      const categoryPayload: CategoryPayload = {
        id: categoryId,
        name: node.name.trim(),
        image: node.image,
        order,
        headings: [],
      };

      categories.push(categoryPayload);
      categoryMap.set(categoryId, categoryPayload);

      node.children?.forEach((child, index) => {
        traverse(child, { categoryId, categoryName: node.name.trim() }, index);
      });

      return;
    }

    if (node.type === 'heading') {
      if (!context.categoryId) {
        return;
      }

      const headingId = node.id || generateNodeId(root, 'heading', node.name);
      const category = categoryMap.get(context.categoryId);

      if (category) {
        category.headings.push({
          id: headingId,
          categoryId: context.categoryId,
          name: node.name.trim(),
          image: node.image,
          order,
        });
      }

      node.children?.forEach((child, index) => {
        traverse(
          child,
          {
            categoryId: context.categoryId,
            categoryName: context.categoryName,
            headingId,
            headingName: node.name.trim(),
          },
          index,
        );
      });

      return;
    }

    if (node.type === 'service') {
      if (!context.categoryId || !context.categoryName) {
        return;
      }

      services.push({
        id: node.id,
        name: node.name.trim(),
        image: node.image,
        description: node.description || '',
        price: Number.isFinite(node.price) ? Number(node.price) : 0,
        duration: Number.isFinite(node.duration) ? Number(node.duration) : 0,
        isActive: node.isActive ?? true,
        categoryId: context.categoryId,
        categoryName: context.categoryName,
        headingId: context.headingId ?? null,
        headingName: context.headingName ?? null,
        order,
      });

      return;
    }
  };

  root.children?.forEach((child, index) => {
    traverse(child, {}, index);
  });

  // Ensure headings are ordered for each category
  categories.forEach((category) => {
    category.headings.sort((a, b) => a.order - b.order);
  });

  services.sort((a, b) => {
    if (a.categoryId === b.categoryId) {
      if (a.headingId === b.headingId) {
        return a.order - b.order;
      }

      if (!a.headingId || !b.headingId) {
        if (!a.headingId && !b.headingId) {
          return a.order - b.order;
        }
        return a.headingId ? 1 : -1;
      }

      return a.headingId.localeCompare(b.headingId);
    }

    return a.categoryId.localeCompare(b.categoryId);
  });

  return { categories, services };
};

export default function AddServiceForm() {
  const router = useRouter();
  const { token, refreshToken, isDemo, loading: authLoading } = useAuth();
  const isMountedRef = useRef(true);
  const [tree, setTree] = useState<ServiceNode>(() => cloneTree(initialTree));
  const [selectedNode, setSelectedNode] = useState<ServiceNode | null>(null);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const [menuNode, setMenuNode] = useState<ServiceNode | null>(null);
  const [addDialogOpen, setAddDialogOpen] = useState(false);
  const [addType, setAddType] = useState<'category' | 'heading' | 'service'>('category');
  const [editDialogOpen, setEditDialogOpen] = useState(false);
  const [imageDialogOpen, setImageDialogOpen] = useState(false);
  const [serviceDetailDialogOpen, setServiceDetailDialogOpen] = useState(false);
  const [newNodeName, setNewNodeName] = useState('');
  const [newNodeImage, setNewNodeImage] = useState('');
  const [serviceDetails, setServiceDetails] = useState({
    price: 0,
    description: '',
    duration: 30,
    isActive: true,
  });
  const [loadingTree, setLoadingTree] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);
  const [saveError, setSaveError] = useState<string | null>(null);
  const [saveSuccess, setSaveSuccess] = useState(false);
  const [addSuccess, setAddSuccess] = useState<string | null>(null);

  const { tree: liveTree, loading: liveLoading, error: liveError } = useServiceTree();

  useEffect(() => {
    return () => {
      isMountedRef.current = false;
    };
  }, []);

  // Mirror the live Firestore tree into the builder so changes stream in real time.
  useEffect(() => {
    if (liveLoading) {
      setLoadingTree(true);
    }

    if (liveError) {
      setLoadError(liveError);
    }

    if (liveTree) {
      setTree(normalizeIncomingTree(liveTree as unknown as ServiceNode));
      setSelectedNode(null);
      setMenuNode(null);
      setLoadingTree(false);
      setLoadError(null);
    }
  }, [liveTree, liveLoading, liveError]);

  const authenticatedFetch = useCallback(
    async (input: RequestInfo | URL, init?: RequestInit, retryOn401 = true) => {
      const execute = async (forceRefreshToken: boolean): Promise<Response> => {
        const authToken = forceRefreshToken ? await refreshToken() : token || (await refreshToken());

        if (!authToken) {
          throw new Error('Unable to authenticate. Please sign in again.');
        }

        const headers = new Headers(init?.headers ?? undefined);
        headers.set('Authorization', `Bearer ${authToken}`);

        return fetch(input, {
          ...init,
          headers,
        });
      };

      let response = await execute(false);

      if (response.status === 401 && retryOn401) {
        console.warn('[AddServiceForm] Token rejected, retrying with a fresh token...');
        response = await execute(true);
      }

      return response;
    },
    [refreshToken, token],
  );

  const loadServiceTree = useCallback(async () => {
    if (liveTree) {
      setTree(normalizeIncomingTree(liveTree as unknown as ServiceNode));
      setLoadingTree(false);
      setLoadError(null);
      return;
    }

    if (authLoading) {
      return;
    }

    try {
      if (!isMountedRef.current) {
        return;
      }

      setLoadingTree(true);
      setLoadError(null);

      if (isDemo) {
        if (typeof window !== 'undefined') {
          const stored = window.localStorage.getItem('homigo_service_tree');
          if (stored) {
            try {
              const parsed = JSON.parse(stored);
              if (isMountedRef.current) {
                setTree(normalizeIncomingTree(parsed));
                setSelectedNode(null);
                setMenuNode(null);
              }
            } catch (parseError) {
              console.error('Failed to parse stored service tree', parseError);
            }
          } else if (isMountedRef.current) {
            setTree(cloneTree(initialTree));
            setSelectedNode(null);
            setMenuNode(null);
          }
        }

        return;
      }

      const response = await authenticatedFetch('/api/service-tree');

      if (response.status === 204) {
        if (isMountedRef.current) {
          setTree(cloneTree(initialTree));
          setSelectedNode(null);
          setMenuNode(null);
        }
        return;
      }

      const result = await response.json().catch(() => ({}));

      if (!response.ok) {
        throw new Error(result?.error ?? 'Failed to load service setup.');
      }

      if (result?.tree && isMountedRef.current) {
        setTree(normalizeIncomingTree(result.tree));
        setSelectedNode(null);
        setMenuNode(null);
      }
    } catch (error) {
      console.error('Failed to load service tree', error);
      if (isMountedRef.current) {
        setLoadError(error instanceof Error ? error.message : 'Failed to load services.');
      }
    } finally {
      if (isMountedRef.current) {
        setLoadingTree(false);
      }
    }
  }, [authLoading, authenticatedFetch, isDemo, liveTree]);

  useEffect(() => {
    loadServiceTree();
  }, [loadServiceTree]);

  // Add new node to tree
  const handleAddNode = (parentId: string, type: 'category' | 'heading' | 'service') => {
    setAddType(type);
    setNewNodeName('');
    setNewNodeImage('');
    setServiceDetails({
      price: 0,
      description: '',
      duration: 30,
      isActive: true,
    });
    
    // Find and set the parent node
    const findNode = (node: ServiceNode): ServiceNode | null => {
      if (node.id === parentId) return node;
      if (node.children) {
        for (const child of node.children) {
          const found = findNode(child);
          if (found) return found;
        }
      }
      return null;
    };
    
    const parent = findNode(tree);
    if (parent) {
      setSelectedNode(parent);
      setAddDialogOpen(true);
    }
  };

  // Confirm add node
  const confirmAddNode = () => {
    if (!newNodeName.trim() || !selectedNode) return;

    setTree((currentTree) => {
      const newNodeId = generateNodeId(currentTree, addType, newNodeName);
      const newNode: ServiceNode = {
        id: newNodeId,
        name: newNodeName.trim(),
        type: addType,
        image: newNodeImage || undefined,
        expanded: true,
        children: addType !== 'service' ? [] : undefined,
        ...(addType === 'service' ? serviceDetails : {}),
      };

      const addChild = (node: ServiceNode): ServiceNode => {
        if (node.id === selectedNode.id) {
          return {
            ...node,
            children: [...(node.children || []), newNode],
          };
        }

        if (node.children) {
          return {
            ...node,
            children: node.children.map(addChild),
          };
        }

        return node;
      };

      return addChild(currentTree);
    });

    setAddDialogOpen(false);
    setNewNodeName('');
    setNewNodeImage('');
    
    // Show success notification
    setAddSuccess(`${addType.charAt(0).toUpperCase() + addType.slice(1)} "${newNodeName}" added successfully!`);
    setTimeout(() => setAddSuccess(null), 3000);
  };

  // Delete node
  const handleDeleteNode = (nodeId: string) => {
    const deleteFromTree = (node: ServiceNode): ServiceNode => {
      if (node.children) {
        return {
          ...node,
          children: node.children.filter(child => child.id !== nodeId).map(deleteFromTree),
        };
      }
      return node;
    };

    setTree((currentTree) => deleteFromTree(currentTree));
    handleCloseMenu();
  };

  // Toggle node expansion
  const toggleExpanded = (nodeId: string) => {
    const toggleInTree = (node: ServiceNode): ServiceNode => {
      if (node.id === nodeId) {
        return { ...node, expanded: !node.expanded };
      }
      if (node.children) {
        return {
          ...node,
          children: node.children.map(toggleInTree),
        };
      }
      return node;
    };

    setTree((currentTree) => toggleInTree(currentTree));
  };

  // Edit node
  const handleEditNode = (node: ServiceNode) => {
    setSelectedNode(node);
    setNewNodeName(node.name);
    setNewNodeImage(node.image || '');
    if (node.type === 'service') {
      setServiceDetails({
        price: node.price || 0,
        description: node.description || '',
        duration: node.duration || 30,
        isActive: node.isActive ?? true,
      });
    }
    setEditDialogOpen(true);
    handleCloseMenu();
  };

  // Confirm edit
  const confirmEditNode = () => {
    if (!newNodeName.trim() || !selectedNode) return;

    const updateInTree = (node: ServiceNode): ServiceNode => {
      if (node.id === selectedNode.id) {
        return {
          ...node,
          name: newNodeName,
          image: newNodeImage || undefined,
          ...(node.type === 'service' ? serviceDetails : {}),
        };
      }
      if (node.children) {
        return {
          ...node,
          children: node.children.map(updateInTree),
        };
      }
      return node;
    };

  setTree((currentTree) => updateInTree(currentTree));
    setEditDialogOpen(false);
    
    // Show success notification
    setAddSuccess(`Updated "${newNodeName}" successfully!`);
    setTimeout(() => setAddSuccess(null), 3000);
  };

  // Update image
  const handleUpdateImage = (nodeId: string) => {
    const findNode = (node: ServiceNode): ServiceNode | null => {
      if (node.id === nodeId) return node;
      if (node.children) {
        for (const child of node.children) {
          const found = findNode(child);
          if (found) return found;
        }
      }
      return null;
    };

    const node = findNode(tree);
    if (node) {
      setSelectedNode(node);
      setNewNodeImage(node.image || '');
      setImageDialogOpen(true);
    }
    handleCloseMenu();
  };

  // Confirm image update
  const confirmUpdateImage = () => {
    if (!selectedNode) return;

    const updateInTree = (node: ServiceNode): ServiceNode => {
      if (node.id === selectedNode.id) {
        return {
          ...node,
          image: newNodeImage || undefined,
        };
      }
      if (node.children) {
        return {
          ...node,
          children: node.children.map(updateInTree),
        };
      }
      return node;
    };

  setTree((currentTree) => updateInTree(currentTree));
    setImageDialogOpen(false);
  };

  // Open service details
  const handleOpenServiceDetails = (node: ServiceNode) => {
    setSelectedNode(node);
    setServiceDetails({
      price: node.price || 0,
      description: node.description || '',
      duration: node.duration || 30,
      isActive: node.isActive ?? true,
    });
    setServiceDetailDialogOpen(true);
    handleCloseMenu();
  };

  // Update service details
  const confirmServiceDetails = () => {
    if (!selectedNode) return;

    const updateInTree = (node: ServiceNode): ServiceNode => {
      if (node.id === selectedNode.id) {
        return {
          ...node,
          ...serviceDetails,
        };
      }
      if (node.children) {
        return {
          ...node,
          children: node.children.map(updateInTree),
        };
      }
      return node;
    };

  setTree((currentTree) => updateInTree(currentTree));
    setServiceDetailDialogOpen(false);
  };

  // Menu handlers
  const handleOpenMenu = (event: React.MouseEvent<HTMLElement>, node: ServiceNode) => {
    event.stopPropagation();
    setAnchorEl(event.currentTarget);
    setMenuNode(node);
  };

  const handleCloseMenu = () => {
    setAnchorEl(null);
    setMenuNode(null);
  };

  // Save entire service structure
  const handleSave = async () => {
    if (saving || loadingTree) {
      return;
    }

    setSaveSuccess(false);

    const validationResult = validateTree(tree);
    if (validationResult) {
      setSaveError(validationResult);
      return;
    }

    const payload = buildPayloadFromTree(tree);

    if (payload.services.length === 0) {
      setSaveError('Add at least one service before saving.');
      return;
    }

    try {
      setSaving(true);
      setSaveError(null);

      if (!db) {
        throw new Error('Firebase is not configured.');
      }

      // Write categories, headings, and services directly to Firestore for instant realtime sync
      const categoryWrites = payload.categories.map((category, idx) =>
        setDoc(
          doc(db, 'serviceCategories', category.id),
          {
            name: category.name,
            imageUrl: category.image ?? null,
            order: category.order ?? idx,
            updatedAt: serverTimestamp(),
          },
          { merge: true },
        ),
      );

      const headingWrites = payload.categories.flatMap((category) =>
        category.headings.map((heading, idx) =>
          setDoc(
            doc(collection(doc(db, 'serviceCategories', category.id), 'headings'), heading.id),
            {
              name: heading.name,
              imageUrl: heading.image ?? null,
              order: heading.order ?? idx,
              categoryId: category.id,
              updatedAt: serverTimestamp(),
            },
            { merge: true },
          ),
        ),
      );

      const serviceWrites = payload.services.map((service, idx) =>
        setDoc(
          doc(db, 'services', service.id || generateNodeId(tree, 'service', service.name)),
          {
            serviceName: service.name,
            name: service.name,
            description: service.description ?? '',
            basePrice: service.price,
            price: service.price,
            duration: service.duration,
            isActive: service.isActive,
            categoryId: service.categoryId,
            category: service.categoryName,
            headingId: service.headingId ?? null,
            headingName: service.headingName ?? null,
            order: service.order ?? idx,
            updatedAt: serverTimestamp(),
          },
          { merge: true },
        ),
      );

      await Promise.all([...categoryWrites, ...headingWrites, ...serviceWrites]);

      setSaveSuccess(true);

      // Let listeners propagate before navigating back to the services grid
      setTimeout(() => {
        router.push('/services');
      }, 300);
    } catch (error) {
      console.error('Failed to save service tree', error);
      setSaveError(error instanceof Error ? error.message : 'Failed to save service catalog.');
    } finally {
      setSaving(false);
    }
  };

  // Render tree node recursively
  const renderTreeNode = (node: ServiceNode, depth: number = 0): React.ReactNode => {
    if (node.id === 'root') {
      return node.children?.map((child) => renderTreeNode(child, depth));
    }

    const indentWidth = depth * 40;

    const getNodeIcon = () => {
      if (node.type === 'category') return node.expanded ? <FolderOpenIcon /> : <FolderIcon />;
      if (node.type === 'heading') return <LabelIcon />;
      return <CategoryIcon />;
    };

    const getNodeColor = () => {
      if (node.type === 'category') return 'primary';
      if (node.type === 'heading') return 'secondary';
      return 'success';
    };

    return (
      <Box key={node.id}>
        <Card
          sx={{
            ml: `${indentWidth}px`,
            mb: 1,
            background: 'linear-gradient(135deg, #0f172a 0%, #1e293b 100%)',
            border: '1px solid rgba(99, 102, 241, 0.2)',
            '&:hover': {
              border: '1px solid rgba(99, 102, 241, 0.5)',
              transform: 'translateX(4px)',
              transition: 'all 0.2s',
            },
          }}
        >
          <CardContent sx={{ py: 1.5, px: 2, '&:last-child': { pb: 1.5 } }}>
            <Stack direction="row" alignItems="center" spacing={2}>
              {/* Drag Handle */}
              <DragIcon sx={{ color: 'rgba(255, 255, 255, 0.3)', cursor: 'grab' }} />

              {/* Expand/Collapse for categories and headings */}
              {node.type !== 'service' && (
                <IconButton
                  size="small"
                  onClick={() => toggleExpanded(node.id)}
                  sx={{ color: 'rgba(255, 255, 255, 0.7)' }}
                >
                  {node.expanded ? <ExpandLessIcon /> : <ExpandMoreIcon />}
                </IconButton>
              )}

              {/* Node Icon/Image */}
              <Avatar
                src={node.image}
                sx={{
                  bgcolor: node.image ? 'transparent' : 'rgba(99, 102, 241, 0.2)',
                  color: 'white',
                  width: 40,
                  height: 40,
                }}
              >
                {!node.image && getNodeIcon()}
              </Avatar>

              {/* Node Name and Type */}
              <Box sx={{ flex: 1 }}>
                <Typography variant="body1" sx={{ color: 'white', fontWeight: 600 }}>
                  {node.name}
                </Typography>
                <Stack direction="row" spacing={1} alignItems="center">
                  <Chip
                    label={node.type}
                    size="small"
                    color={getNodeColor()}
                    sx={{ height: 20, fontSize: '0.7rem' }}
                  />
                  {node.type === 'service' && (
                    <>
                      <Chip
                        label={`₹${node.price || 0}`}
                        size="small"
                        sx={{
                          height: 20,
                          fontSize: '0.7rem',
                          bgcolor: 'rgba(34, 197, 94, 0.2)',
                          color: '#4ade80',
                        }}
                      />
                      <Chip
                        label={`${node.duration || 0} min`}
                        size="small"
                        sx={{
                          height: 20,
                          fontSize: '0.7rem',
                          bgcolor: 'rgba(59, 130, 246, 0.2)',
                          color: '#60a5fa',
                        }}
                      />
                      <Chip
                        label={node.isActive ? 'Active' : 'Inactive'}
                        size="small"
                        color={node.isActive ? 'success' : 'default'}
                        sx={{ height: 20, fontSize: '0.7rem' }}
                      />
                    </>
                  )}
                </Stack>
              </Box>

              {/* Action Buttons */}
              <Stack direction="row" spacing={0.5}>
                {node.type !== 'service' && (
                  <>
                    <Tooltip title="Add Category">
                      <IconButton
                        size="small"
                        onClick={(e) => {
                          e.stopPropagation();
                          handleAddNode(node.id, 'category');
                        }}
                        sx={{
                          color: 'white',
                          bgcolor: 'rgba(99, 102, 241, 0.2)',
                          '&:hover': { bgcolor: 'rgba(99, 102, 241, 0.3)' },
                        }}
                      >
                        <FolderIcon fontSize="small" />
                      </IconButton>
                    </Tooltip>
                    <Tooltip title="Add Heading">
                      <IconButton
                        size="small"
                        onClick={(e) => {
                          e.stopPropagation();
                          handleAddNode(node.id, 'heading');
                        }}
                        sx={{
                          color: 'white',
                          bgcolor: 'rgba(139, 92, 246, 0.2)',
                          '&:hover': { bgcolor: 'rgba(139, 92, 246, 0.3)' },
                        }}
                      >
                        <LabelIcon fontSize="small" />
                      </IconButton>
                    </Tooltip>
                    <Tooltip title="Add Service">
                      <IconButton
                        size="small"
                        onClick={(e) => {
                          e.stopPropagation();
                          handleAddNode(node.id, 'service');
                        }}
                        sx={{
                          color: 'white',
                          bgcolor: 'rgba(34, 197, 94, 0.2)',
                          '&:hover': { bgcolor: 'rgba(34, 197, 94, 0.3)' },
                        }}
                      >
                        <AddIcon fontSize="small" />
                      </IconButton>
                    </Tooltip>
                  </>
                )}

                {node.type === 'service' && (
                  <Tooltip title="Edit Details">
                    <IconButton
                      size="small"
                      onClick={(e) => {
                        e.stopPropagation();
                        handleOpenServiceDetails(node);
                      }}
                      sx={{
                        color: 'white',
                        bgcolor: 'rgba(59, 130, 246, 0.2)',
                        '&:hover': { bgcolor: 'rgba(59, 130, 246, 0.3)' },
                      }}
                    >
                      <EditIcon fontSize="small" />
                    </IconButton>
                  </Tooltip>
                )}

                <IconButton
                  size="small"
                  onClick={(e) => handleOpenMenu(e, node)}
                  sx={{ color: 'rgba(255, 255, 255, 0.7)' }}
                >
                  <MoreVertIcon fontSize="small" />
                </IconButton>
              </Stack>
            </Stack>
          </CardContent>
        </Card>

        {/* Render children */}
        {node.type !== 'service' && (
          <Collapse in={node.expanded}>
            <Box>{node.children?.map((child) => renderTreeNode(child, depth + 1))}</Box>
          </Collapse>
        )}
      </Box>
    );
  };

  return (
    <Box sx={{ p: 3 }}>
      {/* Header */}
      <Paper
        sx={{
          p: 3,
          mb: 3,
          background: 'linear-gradient(135deg, #0f172a 0%, #1e293b 100%)',
          border: '1px solid rgba(99, 102, 241, 0.3)',
        }}
      >
        <Stack direction="row" alignItems="center" spacing={2}>
          <IconButton
            onClick={() => router.push('/services')}
            sx={{
              color: 'white',
              bgcolor: 'rgba(99, 102, 241, 0.2)',
              '&:hover': { bgcolor: 'rgba(99, 102, 241, 0.3)' },
            }}
          >
            <ArrowBackIcon />
          </IconButton>
          <Box sx={{ flex: 1 }}>
            <Typography variant="h4" sx={{ color: 'white', fontWeight: 700, mb: 0.5 }}>
              Add New Service
            </Typography>
            <Typography variant="body2" sx={{ color: 'rgba(255, 255, 255, 0.7)' }}>
              Create a hierarchical service structure with categories, headings, and services
            </Typography>
          </Box>
          <Button
            variant="contained"
            startIcon={saving ? undefined : <SaveIcon />}
            onClick={handleSave}
            disabled={saving || loadingTree}
            sx={{
              background: 'linear-gradient(135deg, #6366f1 0%, #8b5cf6 100%)',
              color: 'white',
              fontWeight: 600,
              px: 3,
              '&:hover': {
                background: 'linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%)',
              },
            }}
          >
            {saving ? (
              <Stack direction="row" spacing={1} alignItems="center">
                <CircularProgress size={18} sx={{ color: 'white' }} />
                <span>Saving...</span>
              </Stack>
            ) : (
              'Save Service'
            )}
          </Button>
        </Stack>
      </Paper>

      {loadError && (
        <Alert
          severity="error"
          action={
            <Button color="inherit" size="small" onClick={loadServiceTree}>
              Retry
            </Button>
          }
          sx={{
            mb: 3,
            bgcolor: 'rgba(239, 68, 68, 0.1)',
            color: 'white',
            '& .MuiAlert-icon': { color: '#f87171' },
          }}
        >
          {loadError}
        </Alert>
      )}

      {saveError && (
        <Alert
          severity="error"
          onClose={() => setSaveError(null)}
          sx={{
            mb: 3,
            bgcolor: 'rgba(239, 68, 68, 0.1)',
            color: 'white',
            '& .MuiAlert-icon': { color: '#f87171' },
          }}
        >
          {saveError}
        </Alert>
      )}

      {/* Info Alert */}
      <Alert
        severity="info"
        sx={{
          mb: 3,
          bgcolor: 'rgba(59, 130, 246, 0.1)',
          color: 'white',
          '& .MuiAlert-icon': { color: '#60a5fa' },
        }}
      >
        <Typography variant="body2" sx={{ fontWeight: 600, mb: 1 }}>
          How to structure your services:
        </Typography>
        <Typography variant="body2" component="div">
          • <strong>Categories</strong> - Main service groups (e.g., Salon, Spa, Repairs)
          <br />
          • <strong>Headings</strong> - Subgroups within categories (e.g., Men, Women, Kids)
          <br />
          • <strong>Services</strong> - Individual services with pricing and details
          <br />
          <br />
          Click the folder, label, or + icons to add children at any level!
        </Typography>
      </Alert>

      {/* Quick Start Buttons */}
      <Paper
        sx={{
          p: 2,
          mb: 3,
          background: 'linear-gradient(135deg, #1e293b 0%, #334155 100%)',
          border: '1px solid rgba(99, 102, 241, 0.2)',
        }}
      >
        <Typography variant="subtitle2" sx={{ color: 'white', mb: 2, fontWeight: 600 }}>
          Quick Start
        </Typography>
        <Stack direction="row" spacing={2}>
          <Button
            variant="outlined"
            startIcon={<FolderIcon />}
            onClick={() => handleAddNode('root', 'category')}
            sx={{
              color: 'white',
              borderColor: 'rgba(99, 102, 241, 0.5)',
              '&:hover': {
                borderColor: 'rgba(99, 102, 241, 1)',
                bgcolor: 'rgba(99, 102, 241, 0.1)',
              },
            }}
          >
            Add Root Category
          </Button>
          <Button
            variant="outlined"
            startIcon={<LabelIcon />}
            onClick={() => handleAddNode('root', 'heading')}
            sx={{
              color: 'white',
              borderColor: 'rgba(139, 92, 246, 0.5)',
              '&:hover': {
                borderColor: 'rgba(139, 92, 246, 1)',
                bgcolor: 'rgba(139, 92, 246, 0.1)',
              },
            }}
          >
            Add Root Heading
          </Button>
        </Stack>
      </Paper>

      {/* Service Tree */}
      <Paper
        sx={{
          p: 3,
          background: 'linear-gradient(135deg, #1e293b 0%, #334155 100%)',
          border: '1px solid rgba(99, 102, 241, 0.2)',
          minHeight: 400,
        }}
      >
        {loadingTree ? (
          <Box
            sx={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              minHeight: 350,
              color: 'rgba(255, 255, 255, 0.5)',
            }}
          >
            <CircularProgress size={32} sx={{ color: 'rgba(255, 255, 255, 0.7)' }} />
          </Box>
        ) : tree.children && tree.children.length > 0 ? (
          <Box>{renderTreeNode(tree)}</Box>
        ) : (
          <Box
            sx={{
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              justifyContent: 'center',
              minHeight: 350,
              color: 'rgba(255, 255, 255, 0.5)',
            }}
          >
            <CategoryIcon sx={{ fontSize: 80, mb: 2 }} />
            <Typography variant="h6" sx={{ mb: 1 }}>
              No services added yet
            </Typography>
            <Typography variant="body2" sx={{ mb: 3 }}>
              Start by adding a root category or heading
            </Typography>
          </Box>
        )}
      </Paper>

      <Snackbar
        open={saveSuccess}
        autoHideDuration={4000}
        onClose={() => setSaveSuccess(false)}
        anchorOrigin={{ vertical: 'bottom', horizontal: 'center' }}
      >
        <Alert
          onClose={() => setSaveSuccess(false)}
          severity="success"
          sx={{ width: '100%' }}
        >
          Service catalog saved. Customer apps will pick this up in real time.
        </Alert>
      </Snackbar>

      {/* Add/Edit Success Notification */}
      <Snackbar
        open={!!addSuccess}
        autoHideDuration={3000}
        onClose={() => setAddSuccess(null)}
        anchorOrigin={{ vertical: 'top', horizontal: 'center' }}
      >
        <Alert
          onClose={() => setAddSuccess(null)}
          severity="success"
          icon={<CheckCircleIcon />}
          sx={{
            width: '100%',
            bgcolor: 'rgba(34, 197, 94, 0.95)',
            color: 'white',
            '& .MuiAlert-icon': { color: 'white' },
            boxShadow: '0 8px 24px rgba(34, 197, 94, 0.4)',
          }}
        >
          {addSuccess}
        </Alert>
      </Snackbar>

      {/* Context Menu */}
      <Menu
        anchorEl={anchorEl}
        open={Boolean(anchorEl)}
        onClose={handleCloseMenu}
        PaperProps={{
          sx: {
            bgcolor: '#1e293b',
            border: '1px solid rgba(99, 102, 241, 0.3)',
          },
        }}
      >
        <MenuItem
          onClick={() => menuNode && handleEditNode(menuNode)}
          sx={{ color: 'white', '&:hover': { bgcolor: 'rgba(99, 102, 241, 0.2)' } }}
        >
          <EditIcon fontSize="small" sx={{ mr: 1 }} />
          Edit Name
        </MenuItem>
        <MenuItem
          onClick={() => menuNode && handleUpdateImage(menuNode.id)}
          sx={{ color: 'white', '&:hover': { bgcolor: 'rgba(99, 102, 241, 0.2)' } }}
        >
          <ImageIcon fontSize="small" sx={{ mr: 1 }} />
          Update Image
        </MenuItem>
        <Divider sx={{ bgcolor: 'rgba(255, 255, 255, 0.1)' }} />
        <MenuItem
          onClick={() => menuNode && handleDeleteNode(menuNode.id)}
          sx={{ color: '#ef4444', '&:hover': { bgcolor: 'rgba(239, 68, 68, 0.1)' } }}
        >
          <DeleteIcon fontSize="small" sx={{ mr: 1 }} />
          Delete
        </MenuItem>
      </Menu>

      {/* Add Node Dialog */}
      <Dialog
        open={addDialogOpen}
        onClose={() => setAddDialogOpen(false)}
        maxWidth="sm"
        fullWidth
        PaperProps={{
          sx: {
            bgcolor: '#0f172a',
            border: '1px solid rgba(99, 102, 241, 0.3)',
          },
        }}
      >
        <DialogTitle sx={{ color: 'white' }}>
          Add New {addType.charAt(0).toUpperCase() + addType.slice(1)}
        </DialogTitle>
        <DialogContent>
          <Stack spacing={2} sx={{ mt: 2 }}>
            <TextField
              autoFocus
              fullWidth
              label="Name"
              value={newNodeName}
              onChange={(e) => setNewNodeName(e.target.value)}
              sx={{
                '& .MuiOutlinedInput-root': {
                  color: 'white',
                  '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                  '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                  '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                },
                '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
              }}
            />
            <TextField
              fullWidth
              label="Image URL (optional)"
              value={newNodeImage}
              onChange={(e) => setNewNodeImage(e.target.value)}
              placeholder="https://images.unsplash.com/..."
              helperText="Paste an image URL from Unsplash or any image hosting service"
              sx={{
                '& .MuiOutlinedInput-root': {
                  color: 'white',
                  '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                  '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                  '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                },
                '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
                '& .MuiFormHelperText-root': { color: 'rgba(255, 255, 255, 0.5)' },
              }}
            />
            {newNodeImage && (
              <Box
                sx={{
                  width: '100%',
                  height: 200,
                  borderRadius: 2,
                  overflow: 'hidden',
                  border: '2px solid rgba(99, 102, 241, 0.3)',
                  position: 'relative',
                  bgcolor: 'rgba(30, 41, 59, 0.5)',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                }}
              >
                <Box
                  component="img"
                  src={newNodeImage}
                  alt="Preview"
                  onError={(e) => {
                    const target = e.target as HTMLImageElement;
                    target.style.display = 'none';
                  }}
                  sx={{
                    width: '100%',
                    height: '100%',
                    objectFit: 'cover',
                  }}
                />
              </Box>
            )}

            {addType === 'service' && (
              <>
                <TextField
                  fullWidth
                  label="Price (₹)"
                  type="number"
                  value={serviceDetails.price}
                  onChange={(e) =>
                    setServiceDetails({ ...serviceDetails, price: parseFloat(e.target.value) || 0 })
                  }
                  InputProps={{
                    startAdornment: (
                      <InputAdornment position="start">
                        <MoneyIcon sx={{ color: 'rgba(255, 255, 255, 0.5)' }} />
                      </InputAdornment>
                    ),
                  }}
                  sx={{
                    '& .MuiOutlinedInput-root': {
                      color: 'white',
                      '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                      '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                      '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                    },
                    '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
                  }}
                />
                <TextField
                  fullWidth
                  label="Duration (minutes)"
                  type="number"
                  value={serviceDetails.duration}
                  onChange={(e) =>
                    setServiceDetails({ ...serviceDetails, duration: parseInt(e.target.value) || 0 })
                  }
                  sx={{
                    '& .MuiOutlinedInput-root': {
                      color: 'white',
                      '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                      '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                      '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                    },
                    '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
                  }}
                />
                <TextField
                  fullWidth
                  label="Description"
                  multiline
                  rows={3}
                  value={serviceDetails.description}
                  onChange={(e) =>
                    setServiceDetails({ ...serviceDetails, description: e.target.value })
                  }
                  sx={{
                    '& .MuiOutlinedInput-root': {
                      color: 'white',
                      '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                      '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                      '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                    },
                    '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
                  }}
                />
                <FormControlLabel
                  control={
                    <Switch
                      checked={serviceDetails.isActive}
                      onChange={(e) =>
                        setServiceDetails({ ...serviceDetails, isActive: e.target.checked })
                      }
                      sx={{
                        '& .MuiSwitch-switchBase.Mui-checked': {
                          color: '#6366f1',
                        },
                        '& .MuiSwitch-switchBase.Mui-checked + .MuiSwitch-track': {
                          backgroundColor: '#6366f1',
                        },
                      }}
                    />
                  }
                  label="Active"
                  sx={{ color: 'white' }}
                />
              </>
            )}
          </Stack>
        </DialogContent>
        <DialogActions sx={{ p: 2 }}>
          <Button
            onClick={() => setAddDialogOpen(false)}
            sx={{ color: 'rgba(255, 255, 255, 0.7)' }}
          >
            Cancel
          </Button>
          <Button
            onClick={confirmAddNode}
            variant="contained"
            disabled={!newNodeName.trim()}
            sx={{
              background: 'linear-gradient(135deg, #6366f1 0%, #8b5cf6 100%)',
              '&:hover': {
                background: 'linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%)',
              },
            }}
          >
            Add
          </Button>
        </DialogActions>
      </Dialog>

      {/* Edit Node Dialog */}
      <Dialog
        open={editDialogOpen}
        onClose={() => setEditDialogOpen(false)}
        maxWidth="sm"
        fullWidth
        PaperProps={{
          sx: {
            bgcolor: '#0f172a',
            border: '1px solid rgba(99, 102, 241, 0.3)',
          },
        }}
      >
        <DialogTitle sx={{ color: 'white' }}>Edit Node</DialogTitle>
        <DialogContent>
          <Stack spacing={2} sx={{ mt: 2 }}>
            <TextField
              autoFocus
              fullWidth
              label="Name"
              value={newNodeName}
              onChange={(e) => setNewNodeName(e.target.value)}
              sx={{
                '& .MuiOutlinedInput-root': {
                  color: 'white',
                  '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                  '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                  '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                },
                '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
              }}
            />
            <TextField
              fullWidth
              label="Image URL (optional)"
              value={newNodeImage}
              onChange={(e) => setNewNodeImage(e.target.value)}
              sx={{
                '& .MuiOutlinedInput-root': {
                  color: 'white',
                  '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                  '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                  '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                },
                '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
              }}
            />

            {selectedNode?.type === 'service' && (
              <>
                <TextField
                  fullWidth
                  label="Price (₹)"
                  type="number"
                  value={serviceDetails.price}
                  onChange={(e) =>
                    setServiceDetails({ ...serviceDetails, price: parseFloat(e.target.value) || 0 })
                  }
                  InputProps={{
                    startAdornment: (
                      <InputAdornment position="start">
                        <MoneyIcon sx={{ color: 'rgba(255, 255, 255, 0.5)' }} />
                      </InputAdornment>
                    ),
                  }}
                  sx={{
                    '& .MuiOutlinedInput-root': {
                      color: 'white',
                      '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                      '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                      '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                    },
                    '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
                  }}
                />
                <TextField
                  fullWidth
                  label="Duration (minutes)"
                  type="number"
                  value={serviceDetails.duration}
                  onChange={(e) =>
                    setServiceDetails({ ...serviceDetails, duration: parseInt(e.target.value) || 0 })
                  }
                  sx={{
                    '& .MuiOutlinedInput-root': {
                      color: 'white',
                      '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                      '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                      '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                    },
                    '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
                  }}
                />
                <TextField
                  fullWidth
                  label="Description"
                  multiline
                  rows={3}
                  value={serviceDetails.description}
                  onChange={(e) =>
                    setServiceDetails({ ...serviceDetails, description: e.target.value })
                  }
                  sx={{
                    '& .MuiOutlinedInput-root': {
                      color: 'white',
                      '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                      '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                      '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                    },
                    '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
                  }}
                />
                <FormControlLabel
                  control={
                    <Switch
                      checked={serviceDetails.isActive}
                      onChange={(e) =>
                        setServiceDetails({ ...serviceDetails, isActive: e.target.checked })
                      }
                      sx={{
                        '& .MuiSwitch-switchBase.Mui-checked': {
                          color: '#6366f1',
                        },
                        '& .MuiSwitch-switchBase.Mui-checked + .MuiSwitch-track': {
                          backgroundColor: '#6366f1',
                        },
                      }}
                    />
                  }
                  label="Active"
                  sx={{ color: 'white' }}
                />
              </>
            )}
          </Stack>
        </DialogContent>
        <DialogActions sx={{ p: 2 }}>
          <Button
            onClick={() => setEditDialogOpen(false)}
            sx={{ color: 'rgba(255, 255, 255, 0.7)' }}
          >
            Cancel
          </Button>
          <Button
            onClick={confirmEditNode}
            variant="contained"
            disabled={!newNodeName.trim()}
            sx={{
              background: 'linear-gradient(135deg, #6366f1 0%, #8b5cf6 100%)',
              '&:hover': {
                background: 'linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%)',
              },
            }}
          >
            Save
          </Button>
        </DialogActions>
      </Dialog>

      {/* Image Dialog */}
      <Dialog
        open={imageDialogOpen}
        onClose={() => setImageDialogOpen(false)}
        maxWidth="sm"
        fullWidth
        PaperProps={{
          sx: {
            bgcolor: '#0f172a',
            border: '1px solid rgba(99, 102, 241, 0.3)',
          },
        }}
      >
        <DialogTitle sx={{ color: 'white' }}>Update Image</DialogTitle>
        <DialogContent>
          <Stack spacing={2} sx={{ mt: 2 }}>
            <TextField
              autoFocus
              fullWidth
              label="Image URL"
              value={newNodeImage}
              onChange={(e) => setNewNodeImage(e.target.value)}
              sx={{
                '& .MuiOutlinedInput-root': {
                  color: 'white',
                  '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                  '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                  '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                },
                '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
              }}
            />
            {newNodeImage && (
              <Box
                component="img"
                src={newNodeImage}
                alt="Preview"
                sx={{
                  width: '100%',
                  height: 200,
                  objectFit: 'cover',
                  borderRadius: 1,
                  border: '1px solid rgba(99, 102, 241, 0.3)',
                }}
              />
            )}
          </Stack>
        </DialogContent>
        <DialogActions sx={{ p: 2 }}>
          <Button
            onClick={() => setImageDialogOpen(false)}
            sx={{ color: 'rgba(255, 255, 255, 0.7)' }}
          >
            Cancel
          </Button>
          <Button
            onClick={confirmUpdateImage}
            variant="contained"
            sx={{
              background: 'linear-gradient(135deg, #6366f1 0%, #8b5cf6 100%)',
              '&:hover': {
                background: 'linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%)',
              },
            }}
          >
            Update
          </Button>
        </DialogActions>
      </Dialog>

      {/* Service Details Dialog */}
      <Dialog
        open={serviceDetailDialogOpen}
        onClose={() => setServiceDetailDialogOpen(false)}
        maxWidth="sm"
        fullWidth
        PaperProps={{
          sx: {
            bgcolor: '#0f172a',
            border: '1px solid rgba(99, 102, 241, 0.3)',
          },
        }}
      >
        <DialogTitle sx={{ color: 'white' }}>Service Details</DialogTitle>
        <DialogContent>
          <Stack spacing={2} sx={{ mt: 2 }}>
            <TextField
              fullWidth
              label="Price (₹)"
              type="number"
              value={serviceDetails.price}
              onChange={(e) =>
                setServiceDetails({ ...serviceDetails, price: parseFloat(e.target.value) || 0 })
              }
              InputProps={{
                startAdornment: (
                  <InputAdornment position="start">
                    <MoneyIcon sx={{ color: 'rgba(255, 255, 255, 0.5)' }} />
                  </InputAdornment>
                ),
              }}
              sx={{
                '& .MuiOutlinedInput-root': {
                  color: 'white',
                  '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                  '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                  '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                },
                '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
              }}
            />
            <TextField
              fullWidth
              label="Duration (minutes)"
              type="number"
              value={serviceDetails.duration}
              onChange={(e) =>
                setServiceDetails({ ...serviceDetails, duration: parseInt(e.target.value) || 0 })
              }
              sx={{
                '& .MuiOutlinedInput-root': {
                  color: 'white',
                  '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                  '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                  '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                },
                '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
              }}
            />
            <TextField
              fullWidth
              label="Description"
              multiline
              rows={4}
              value={serviceDetails.description}
              onChange={(e) =>
                setServiceDetails({ ...serviceDetails, description: e.target.value })
              }
              sx={{
                '& .MuiOutlinedInput-root': {
                  color: 'white',
                  '& fieldset': { borderColor: 'rgba(99, 102, 241, 0.3)' },
                  '&:hover fieldset': { borderColor: 'rgba(99, 102, 241, 0.5)' },
                  '&.Mui-focused fieldset': { borderColor: '#6366f1' },
                },
                '& .MuiInputLabel-root': { color: 'rgba(255, 255, 255, 0.7)' },
              }}
            />
            <FormControlLabel
              control={
                <Switch
                  checked={serviceDetails.isActive}
                  onChange={(e) =>
                    setServiceDetails({ ...serviceDetails, isActive: e.target.checked })
                  }
                  sx={{
                    '& .MuiSwitch-switchBase.Mui-checked': {
                      color: '#6366f1',
                    },
                    '& .MuiSwitch-switchBase.Mui-checked + .MuiSwitch-track': {
                      backgroundColor: '#6366f1',
                    },
                  }}
                />
              }
              label="Active"
              sx={{ color: 'white' }}
            />
          </Stack>
        </DialogContent>
        <DialogActions sx={{ p: 2 }}>
          <Button
            onClick={() => setServiceDetailDialogOpen(false)}
            sx={{ color: 'rgba(255, 255, 255, 0.7)' }}
          >
            Cancel
          </Button>
          <Button
            onClick={confirmServiceDetails}
            variant="contained"
            sx={{
              background: 'linear-gradient(135deg, #6366f1 0%, #8b5cf6 100%)',
              '&:hover': {
                background: 'linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%)',
              },
            }}
          >
            Save
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
}
