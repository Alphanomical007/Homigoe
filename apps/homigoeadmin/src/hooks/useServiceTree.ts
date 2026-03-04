import { useEffect, useMemo, useState } from 'react';
import {
  collection,
  collectionGroup,
  onSnapshot,
  query,
  Unsubscribe,
} from 'firebase/firestore';
import { db } from '@/lib/firebase';

export type ServiceNodeType = 'category' | 'heading' | 'service';

export interface ServiceTreeNode {
  id: string;
  name: string;
  type: ServiceNodeType;
  image?: string | null;
  description?: string;
  price?: number;
  duration?: number;
  isActive?: boolean;
  expanded?: boolean;
  order?: number;
  categoryId?: string;
  categoryName?: string;
  headingId?: string | null;
  headingName?: string | null;
  children?: ServiceTreeNode[];
}

export interface ServiceTreeState {
  tree: ServiceTreeNode | null;
  counts: { categories: number; services: number };
  loading: boolean;
  error: string | null;
  lastUpdated: Date | null;
  live: boolean;
  refresh: () => void;
}

interface FirestoreCategory {
  id: string;
  name: string;
  imageUrl?: string | null;
  order?: number;
  isActive?: boolean;
}

interface FirestoreHeading {
  id: string;
  categoryId: string;
  name: string;
  imageUrl?: string | null;
  order?: number;
  isActive?: boolean;
}

interface FirestoreService {
  id: string;
  name: string;
  serviceName?: string;
  description?: string;
  basePrice?: number;
  basePriceCents?: number;
  price?: number;
  duration?: number;
  isActive?: boolean;
  imageUrl?: string | null;
  icon?: string | null;
  categoryId?: string;
  category?: string;
  headingId?: string | null;
  headingName?: string | null;
  order?: number;
}

const safeNumber = (value: unknown, fallback = 0): number => {
  if (typeof value === 'number' && Number.isFinite(value)) {
    return value;
  }
  if (typeof value === 'string') {
    const parsed = Number(value);
    if (Number.isFinite(parsed)) {
      return parsed;
    }
  }
  return fallback;
};

const buildTree = (
  categories: FirestoreCategory[],
  headings: FirestoreHeading[],
  services: FirestoreService[],
): { tree: ServiceTreeNode; counts: { categories: number; services: number } } => {
  const root: ServiceTreeNode = {
    id: 'root',
    name: 'Root',
    type: 'category',
    expanded: true,
    children: [],
  };

  const categoryMap = new Map<string, ServiceTreeNode>();
  const headingMap = new Map<string, { node: ServiceTreeNode; categoryId: string }>();

  categories
    .slice()
    .sort((a, b) => (a.order ?? 0) - (b.order ?? 0))
    .forEach((category, index) => {
      const node: ServiceTreeNode = {
        id: category.id,
        name: category.name || category.id,
        type: 'category',
        image: category.imageUrl ?? undefined,
        isActive: category.isActive ?? true,
        expanded: true,
        order: category.order ?? index,
        categoryId: category.id,
        categoryName: category.name || category.id,
        children: [],
      };

      root.children!.push(node);
      categoryMap.set(category.id, node);
    });

  headings
    .slice()
    .sort((a, b) => (a.order ?? 0) - (b.order ?? 0))
    .forEach((heading, index) => {
      const categoryNode = heading.categoryId ? categoryMap.get(heading.categoryId) : undefined;
      if (!categoryNode) {
        return;
      }

      const node: ServiceTreeNode = {
        id: heading.id,
        name: heading.name || heading.id,
        type: 'heading',
        image: heading.imageUrl ?? undefined,
        isActive: heading.isActive ?? true,
        expanded: true,
        order: heading.order ?? index,
        categoryId: heading.categoryId,
        categoryName: categoryNode.name,
        children: [],
      };

      categoryNode.children = categoryNode.children ?? [];
      categoryNode.children.push(node);
      headingMap.set(heading.id, { node, categoryId: heading.categoryId });
    });

  let serviceCount = 0;

  services
    .slice()
    .sort((a, b) => (a.order ?? 0) - (b.order ?? 0))
    .forEach((service, index) => {
      const categoryId = (service.categoryId ?? '').trim();
      const categoryName = (service.category ?? '').trim();
      const headingId = service.headingId ?? undefined;
      const headingName = service.headingName ?? undefined;
      const rawPrice = service.price ?? service.basePrice;
      const centsPrice = typeof service.basePriceCents === 'number'
        ? service.basePriceCents / 100
        : undefined;
      const price = safeNumber(rawPrice ?? centsPrice, 0);
      const duration = safeNumber(service.duration, 60);

      const node: ServiceTreeNode = {
        id: service.id,
        name: service.serviceName || service.name || service.id,
        type: 'service',
        description: service.description,
        price,
        duration,
        isActive: service.isActive ?? true,
        image: service.imageUrl ?? service.icon ?? undefined,
        expanded: false,
        order: service.order ?? index,
        categoryId: categoryId || undefined,
        categoryName: categoryName || undefined,
        headingId: headingId || null,
        headingName: headingName || null,
      };

      let targetCategoryId = categoryId;
      if (!targetCategoryId && categoryName) {
        targetCategoryId = `category-${categoryName.toLowerCase().replace(/\s+/g, '-')}`;
      }
      const categoryNode = (targetCategoryId && categoryMap.get(targetCategoryId)) || null;

      if (headingId && headingMap.has(headingId)) {
        const headingEntry = headingMap.get(headingId)!;
        headingEntry.node.children = headingEntry.node.children ?? [];
        headingEntry.node.children.push(node);
        node.categoryId = headingEntry.categoryId;
        node.categoryName = headingEntry.node.categoryName;
      } else if (categoryNode) {
        categoryNode.children = categoryNode.children ?? [];
        categoryNode.children.push(node);
      } else {
        // Fallback: push to root so nothing is lost
        root.children = root.children ?? [];
        root.children.push({
          id: `uncategorised-${service.id}`,
          name: node.name,
          type: 'service',
          price: node.price,
          duration: node.duration,
          isActive: node.isActive,
          description: node.description,
          image: node.image,
          categoryName: 'Uncategorised',
          categoryId: 'uncategorised',
        });
      }

      serviceCount += 1;
    });

  // Sort children after services are attached
  root.children?.forEach((category) => {
    if (category.children) {
      category.children.sort((a, b) => (a.order ?? 0) - (b.order ?? 0));
      category.children.forEach((child) => {
        if (child.type === 'heading' && child.children) {
          child.children.sort((a, b) => (a.order ?? 0) - (b.order ?? 0));
        }
      });
    }
  });

  return {
    tree: root,
    counts: {
      categories: root.children?.filter((node) => node.type === 'category').length ?? 0,
      services: serviceCount,
    },
  };
};

const useServiceTree = (): ServiceTreeState => {
  const [categories, setCategories] = useState<FirestoreCategory[]>([]);
  const [headings, setHeadings] = useState<FirestoreHeading[]>([]);
  const [services, setServices] = useState<FirestoreService[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [lastUpdated, setLastUpdated] = useState<Date | null>(null);
  const [live, setLive] = useState(false);
  const [refreshFlag, setRefreshFlag] = useState(0);

  useEffect(() => {
    if (!db) {
      setError('Firebase is not configured.');
      setLoading(false);
      return undefined;
    }

    setLoading(true);
    setError(null);
    const unsubscribers: Unsubscribe[] = [];

    const categoryQuery = query(collection(db, 'categories'));
    unsubscribers.push(
      onSnapshot(
        categoryQuery,
        (snapshot) => {
          setCategories(
            snapshot.docs.map((doc, index) => {
              const data = doc.data() ?? {};
              return {
                id: doc.id,
                name: typeof data.name === 'string' && data.name.trim() ? data.name : doc.id,
                imageUrl: typeof data.imageUrl === 'string' ? data.imageUrl : undefined,
                order: typeof data.order === 'number' ? data.order : index,
                isActive: typeof data.isActive === 'boolean' ? data.isActive : true,
              };
            }),
          );
          setLastUpdated(new Date());
          setLive(true);
        },
        (err) => {
          setError(err.message);
          setLive(false);
          setLoading(false);
        },
      ),
    );

    const headingQuery = query(collectionGroup(db, 'subcategories'));
    unsubscribers.push(
      onSnapshot(
        headingQuery,
        (snapshot) => {
          setHeadings(
            snapshot.docs.map((doc, index) => {
              const data = doc.data() ?? {};
              const parentCategory = doc.ref.parent.parent?.id;
              return {
                id: doc.id,
                categoryId: parentCategory ?? '',
                name: typeof data.name === 'string' && data.name.trim() ? data.name : doc.id,
                imageUrl: typeof data.imageUrl === 'string' ? data.imageUrl : undefined,
                order: typeof data.order === 'number' ? data.order : index,
                isActive: typeof data.isActive === 'boolean' ? data.isActive : true,
              };
            }),
          );
          setLastUpdated(new Date());
        },
        (err) => {
          setError(err.message);
          setLive(false);
          setLoading(false);
        },
      ),
    );

    const serviceQuery = query(collectionGroup(db, 'services'));
    unsubscribers.push(
      onSnapshot(
        serviceQuery,
        (snapshot) => {
          setServices(
            snapshot.docs.map((doc, index) => {
              const data = doc.data() ?? {};

              // Extract hierarchy from path: categories/{catId}/subcategories/{subId}/services/{serviceId}
              // Path segments: [categories, catId, subcategories, subId, services, serviceId]
              const pathSegments = doc.ref.path.split('/');
              let derivedCategoryId: string | undefined = undefined;
              let derivedHeadingId: string | undefined = undefined;

              if (pathSegments.length === 6 && pathSegments[0] === 'categories' && pathSegments[2] === 'subcategories') {
                derivedCategoryId = pathSegments[1];
                derivedHeadingId = pathSegments[3];
              }

              return {
                id: doc.id,
                name: typeof data.name === 'string' && data.name.trim() ? data.name : doc.id,
                serviceName: typeof data.serviceName === 'string' ? data.serviceName : undefined,
                description: typeof data.description === 'string' ? data.description : undefined,
                basePrice: typeof data.basePrice === 'number' ? data.basePrice : undefined,
                basePriceCents: typeof data.basePriceCents === 'number' ? data.basePriceCents : undefined,
                price: typeof data.price === 'number' ? data.price : undefined,
                duration: typeof data.duration === 'number' ? data.duration : undefined,
                isActive: typeof data.isActive === 'boolean' ? data.isActive : undefined,
                imageUrl: typeof data.imageUrl === 'string' ? data.imageUrl : undefined,
                icon: typeof data.icon === 'string' ? data.icon : undefined,
                categoryId: typeof data.categoryId === 'string' ? data.categoryId : derivedCategoryId,
                category: typeof data.category === 'string' ? data.category : undefined,
                headingId: typeof data.headingId === 'string' ? data.headingId : derivedHeadingId,
                headingName: typeof data.headingName === 'string' ? data.headingName : undefined,
                order: typeof data.order === 'number' ? data.order : index,
              };
            }),
          );
          setLastUpdated(new Date());
          setLive(true);
          setLoading(false);
        },
        (err) => {
          console.error("Service fetch error", err);
          setError(err.message);
          setLive(false);
          setLoading(false);
        },
      ),
    );

    return () => {
      unsubscribers.forEach((unsubscribe) => unsubscribe());
    };
  }, [refreshFlag]);

  const computed = useMemo(() => {
    if (!categories.length && !services.length) {
      return {
        tree: null,
        counts: { categories: 0, services: 0 },
      };
    }

    const { tree, counts } = buildTree(categories, headings, services);
    return { tree, counts };
  }, [categories, headings, services]);

  return {
    tree: computed.tree,
    counts: computed.counts,
    loading,
    error,
    lastUpdated,
    live,
    refresh: () => setRefreshFlag((prev) => prev + 1),
  };
};

export default useServiceTree;
