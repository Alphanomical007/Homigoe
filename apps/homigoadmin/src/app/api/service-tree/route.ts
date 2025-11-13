import { NextRequest, NextResponse } from 'next/server';
import { FieldValue, Timestamp, WriteBatch } from 'firebase-admin/firestore';
import { firebaseAdminDb, isFirebaseAdminReady } from '@/lib/firebaseAdmin';
import { AdminAuthError, requireAdminAuth } from '@/lib/adminAuth';

type NodeType = 'category' | 'heading' | 'service';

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

interface HeadingPayload {
  id?: string;
  categoryId?: string;
  name?: string;
  image?: string;
  order?: number;
}

interface CategoryPayload {
  id?: string;
  name?: string;
  image?: string;
  order?: number;
  headings?: HeadingPayload[];
}

interface ServicePayload {
  id?: string;
  name?: string;
  image?: string;
  description?: string;
  price?: number;
  duration?: number;
  isActive?: boolean;
  categoryId?: string;
  categoryName?: string;
  headingId?: string | null;
  headingName?: string | null;
  order?: number;
}

interface ServiceTreePayload {
  categories: CategoryPayload[];
  services: ServicePayload[];
}

interface ServiceTreeSummary {
  tree: ServiceTreeNode;
  counts: {
    categories: number;
    services: number;
  };
}

const slugify = (value: string): string => {
  return value
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 80);
};

const normalisePriceInput = (value: unknown): number => {
  if (value === null || value === undefined) {
    return 0;
  }

  if (typeof value === 'number' && Number.isFinite(value)) {
    if (value > 10000) {
      return Math.round(value / 100);
    }
    return Math.round(value);
  }

  if (typeof value === 'string') {
    const parsed = Number(value);
    if (!Number.isNaN(parsed)) {
      return normalisePriceInput(parsed);
    }
  }

  return 0;
};

const resolveDurationMinutes = (data: Record<string, unknown>): number => {
  const estimated = data.estimatedDurationMinutes;
  if (typeof estimated === 'number' && Number.isFinite(estimated)) {
    return Math.max(0, Math.round(estimated));
  }

  const duration = data.duration;
  if (typeof duration === 'object' && duration) {
    const durationRecord = duration as Record<string, unknown>;
    if (typeof durationRecord.min === 'number') {
      return Math.max(0, Math.round(durationRecord.min as number));
    }
    if (typeof durationRecord.minutes === 'number') {
      return Math.max(0, Math.round(durationRecord.minutes as number));
    }
  }

  return 60;
};

const buildSearchTokens = (
  name: string,
  categoryName?: string,
  headingName?: string | null,
): string[] => {
  const tokens = new Set<string>();
  const pushTokens = (source?: string | null) => {
    if (!source) return;

    const cleaned = source.toLowerCase().trim();
    if (!cleaned) return;

    tokens.add(cleaned);
    tokens.add(cleaned.replace(/\s+/g, ''));

    cleaned
      .split(/\s+/)
      .filter(Boolean)
      .forEach((word) => {
        tokens.add(word);
        if (word.length > 3) {
          tokens.add(word.slice(0, 3));
        }
        if (word.length > 2) {
          tokens.add(word.slice(0, 2));
        }
        tokens.add(word[0]);
      });
  };

  pushTokens(name);
  pushTokens(categoryName);
  pushTokens(headingName);

  return Array.from(tokens).slice(0, 50);
};

const extractImageCandidate = (data: Record<string, unknown>): string | undefined => {
  const icon = data.icon;
  if (typeof icon === 'string' && icon.startsWith('http')) {
    return icon;
  }

  const primaryImageUrl = data.primaryImageUrl;
  if (typeof primaryImageUrl === 'string' && primaryImageUrl.startsWith('http')) {
    return primaryImageUrl;
  }

  const imageUrl = data.imageUrl;
  if (typeof imageUrl === 'string' && imageUrl.startsWith('http')) {
    return imageUrl;
  }

  const images = data.images;
  if (Array.isArray(images)) {
    const firstUrl = images.find((item) => typeof item === 'string' && item.startsWith('http'));
    if (firstUrl) {
      return firstUrl;
    }
  }

  return undefined;
};

const ensureFirestoreReady = () => {
  if (!isFirebaseAdminReady || !firebaseAdminDb) {
    throw new AdminAuthError('Firestore is not available', 503);
  }
};

const readServiceTree = async (): Promise<ServiceTreeSummary> => {
  ensureFirestoreReady();

  const root: ServiceTreeNode = {
    id: 'root',
    name: 'Root',
    type: 'category',
    expanded: true,
    children: [],
  };

  const categoryMap = new Map<string, ServiceTreeNode>();
  const headingMap = new Map<string, { node: ServiceTreeNode; categoryId: string }>();

  let categoriesCount = 0;
  let servicesCount = 0;

  const categoriesSnapshot = await firebaseAdminDb!
    .collection('serviceCategories')
    .orderBy('order', 'asc')
    .get()
    .catch(() => null);

  if (categoriesSnapshot && !categoriesSnapshot.empty) {
    categoriesSnapshot.docs.forEach((doc, index) => {
      const data = doc.data() ?? {};
      const node: ServiceTreeNode = {
        id: doc.id,
        name: (typeof data.name === 'string' && data.name.trim()) || doc.id,
        type: 'category',
        image: typeof data.imageUrl === 'string' ? data.imageUrl : undefined,
        expanded: true,
        order: typeof data.order === 'number' ? data.order : index,
        children: [],
      };

      root.children!.push(node);
      categoryMap.set(node.id, node);
      categoriesCount += 1;
    });

    // Load headings for each category sequentially
    for (const doc of categoriesSnapshot.docs) {
      const categoryNode = categoryMap.get(doc.id);
      if (!categoryNode) continue;

      const headingsSnapshot = await doc.ref
        .collection('headings')
        .orderBy('order', 'asc')
        .get()
        .catch(() => null);

      if (!headingsSnapshot || headingsSnapshot.empty) {
        continue;
      }

      headingsSnapshot.docs.forEach((headingDoc, index) => {
        const data = headingDoc.data() ?? {};
        const headingNode: ServiceTreeNode = {
          id: headingDoc.id,
          name: (typeof data.name === 'string' && data.name.trim()) || headingDoc.id,
          type: 'heading',
          image: typeof data.imageUrl === 'string' ? data.imageUrl : undefined,
          expanded: true,
          order: typeof data.order === 'number' ? data.order : index,
          children: [],
        };

        categoryNode.children!.push(headingNode);
        headingMap.set(headingNode.id, { node: headingNode, categoryId: categoryNode.id });
      });
    }
  }

  const servicesSnapshot = await firebaseAdminDb!.collection('services').get().catch(() => null);

  if (servicesSnapshot && !servicesSnapshot.empty) {
    servicesSnapshot.docs.forEach((doc, index) => {
      const data = doc.data() ?? {};
      const serviceName = (typeof data.serviceName === 'string' && data.serviceName.trim())
        || (typeof data.name === 'string' && data.name.trim())
        || doc.id;

      const categoryIdRaw = typeof data.categoryId === 'string' ? data.categoryId.trim() : '';
      const categoryNameRaw = typeof data.category === 'string' ? data.category.trim() : '';
      const headingIdRaw = typeof data.headingId === 'string' ? data.headingId.trim() : '';
      const headingNameRaw = typeof data.headingName === 'string' ? data.headingName.trim() : '';

      const basePrice = normalisePriceInput(data.basePrice ?? data.basePriceCents);
      const pricing = data.pricing as Record<string, unknown> | undefined;
      const pricingBase = pricing ? normalisePriceInput(pricing.basePrice) : 0;
      const price = basePrice || pricingBase;

      const durationMinutes = resolveDurationMinutes(data);
      const serviceImage = extractImageCandidate(data);

      const serviceNode: ServiceTreeNode = {
        id: doc.id,
        name: serviceName,
        type: 'service',
        image: serviceImage,
        description: typeof data.description === 'string' ? data.description : undefined,
        price,
        duration: durationMinutes,
        isActive: typeof data.isActive === 'boolean' ? data.isActive : true,
        expanded: false,
        order: typeof data.order === 'number'
          ? data.order
          : typeof data.sortOrder === 'number'
            ? data.sortOrder
            : index,
      };

      let resolvedCategoryId = categoryIdRaw;
      let resolvedCategoryName = categoryNameRaw;

      if (!resolvedCategoryId && resolvedCategoryName) {
        resolvedCategoryId = `category-${slugify(resolvedCategoryName)}`;
      }

      if (!resolvedCategoryName && resolvedCategoryId) {
        const referencedCategory = categoryMap.get(resolvedCategoryId);
        if (referencedCategory) {
          resolvedCategoryName = referencedCategory.name;
        }
      }

      if (!resolvedCategoryId) {
        resolvedCategoryId = `category-${slugify('uncategorised')}`;
      }

      if (!resolvedCategoryName) {
        resolvedCategoryName = 'Uncategorised';
      }

      let categoryNode = categoryMap.get(resolvedCategoryId);
      if (!categoryNode) {
        categoryNode = {
          id: resolvedCategoryId,
          name: resolvedCategoryName,
          type: 'category',
          expanded: true,
          order: root.children!.length,
          children: [],
        };
        categoryMap.set(resolvedCategoryId, categoryNode);
        root.children!.push(categoryNode);
        categoriesCount += 1;
      }

      let shouldAttachToHeading = false;
      if (headingIdRaw || headingNameRaw) {
        let resolvedHeadingId = headingIdRaw || `heading-${slugify(`${resolvedCategoryId}-${headingNameRaw || 'general'}`)}`;
        let headingEntry = headingMap.get(resolvedHeadingId);

        if (!headingEntry && headingNameRaw) {
          const headingNode: ServiceTreeNode = {
            id: resolvedHeadingId,
            name: headingNameRaw,
            type: 'heading',
            expanded: true,
            order: categoryNode.children!.length,
            children: [],
          };

          categoryNode.children!.push(headingNode);
          headingMap.set(resolvedHeadingId, { node: headingNode, categoryId: categoryNode.id });
          headingEntry = { node: headingNode, categoryId: categoryNode.id };
        }

        if (headingEntry) {
          shouldAttachToHeading = true;
          headingEntry.node.children = headingEntry.node.children ?? [];
          headingEntry.node.children.push(serviceNode);
        }
      }

      if (!shouldAttachToHeading) {
        categoryNode.children = categoryNode.children ?? [];
        categoryNode.children.push(serviceNode);
      }

      servicesCount += 1;
    });
  }

  if (root.children) {
    root.children.sort((a, b) => (a.order ?? 0) - (b.order ?? 0));
    root.children.forEach((category) => {
      if (!category.children) return;

      category.children.sort((a, b) => (a.order ?? 0) - (b.order ?? 0));
      category.children.forEach((child) => {
        if (child.type === 'heading' && child.children) {
          child.children.sort((a, b) => (a.order ?? 0) - (b.order ?? 0));
        }
      });
    });
  }

  return {
    tree: root,
    counts: {
      categories: root.children?.filter((node) => node.type === 'category').length ?? 0,
      services: servicesCount,
    },
  };
};

const persistServiceTree = async (payload: ServiceTreePayload, adminUid: string) => {
  ensureFirestoreReady();

  const db = firebaseAdminDb!;
  const now = Timestamp.now();

  const categoriesCollection = db.collection('serviceCategories');
  const servicesCollection = db.collection('services');

  const categorySnapshot = await categoriesCollection.get();
  const existingCategoryData = new Map<string, Record<string, unknown>>();
  categorySnapshot.docs.forEach((doc) => {
    existingCategoryData.set(doc.id, doc.data() ?? {});
  });

  const existingHeadingsMap = new Map<string, Set<string>>();
  await Promise.all(
    categorySnapshot.docs.map(async (doc) => {
      const headingsSnapshot = await doc.ref.collection('headings').get();
      existingHeadingsMap.set(
        doc.id,
        new Set(headingsSnapshot.docs.map((headingDoc) => headingDoc.id)),
      );
    }),
  );

  const servicesSnapshot = await servicesCollection.get();
  const existingServiceData = new Map<string, Record<string, unknown>>();
  servicesSnapshot.docs.forEach((doc) => {
    existingServiceData.set(doc.id, doc.data() ?? {});
  });

  let batch = db.batch();
  let writesInBatch = 0;
  const commitBatch = async () => {
    if (writesInBatch === 0) {
      return;
    }
    await batch.commit();
    batch = db.batch();
    writesInBatch = 0;
  };

  const queueWrite = async (
    action: (activeBatch: FirebaseFirestore.WriteBatch) => void,
  ) => {
    action(batch);
    writesInBatch += 1;
    if (writesInBatch >= 450) {
      await commitBatch();
    }
  };

  const incomingCategoryIds = new Set<string>();
  const incomingHeadingIdsMap = new Map<string, Set<string>>();
  const incomingServiceIds = new Set<string>();

  for (let index = 0; index < payload.categories.length; index += 1) {
    const category = payload.categories[index];
    const name = (category.name ?? '').trim();
    if (!name) {
      continue;
    }

    const providedId = (category.id ?? '').trim();
    const categoryId = providedId || `category-${slugify(name)}`;
    incomingCategoryIds.add(categoryId);

    const categoryDocRef = categoriesCollection.doc(categoryId);
    const isNewCategory = !existingCategoryData.has(categoryId);

    const categoryData: Record<string, unknown> = {
      name,
      nameLower: name.toLowerCase(),
      slug: slugify(name),
      imageUrl: category.image ?? null,
      order: typeof category.order === 'number' ? category.order : index,
      updatedAt: now,
      updatedBy: adminUid,
    };

    if (isNewCategory) {
      categoryData.createdAt = now;
      categoryData.createdBy = adminUid;
    }

  await queueWrite((activeBatch) => activeBatch.set(categoryDocRef, categoryData, { merge: true }));

    const headings = Array.isArray(category.headings) ? category.headings : [];
    let incomingHeadingsForCategory = incomingHeadingIdsMap.get(categoryId);
    if (!incomingHeadingsForCategory) {
      incomingHeadingsForCategory = new Set<string>();
      incomingHeadingIdsMap.set(categoryId, incomingHeadingsForCategory);
    }

    const headingsCollection = categoryDocRef.collection('headings');
    const existingHeadingIds = existingHeadingsMap.get(categoryId) ?? new Set<string>();

    for (let headingIndex = 0; headingIndex < headings.length; headingIndex += 1) {
      const heading = headings[headingIndex];
      const headingName = (heading.name ?? '').trim();
      if (!headingName) {
        continue;
      }

      const rawHeadingId = (heading.id ?? '').trim();
      const headingId = rawHeadingId || `heading-${slugify(`${categoryId}-${headingName}`)}`;
      incomingHeadingsForCategory.add(headingId);

      const headingDocRef = headingsCollection.doc(headingId);
      const isNewHeading = !existingHeadingIds.has(headingId);

      const headingData: Record<string, unknown> = {
        name: headingName,
        nameLower: headingName.toLowerCase(),
        slug: slugify(headingName),
        imageUrl: heading.image ?? null,
        order: typeof heading.order === 'number' ? heading.order : headingIndex,
        updatedAt: now,
        updatedBy: adminUid,
      };

      if (isNewHeading) {
        headingData.createdAt = now;
        headingData.createdBy = adminUid;
      }

  await queueWrite((activeBatch) => activeBatch.set(headingDocRef, headingData, { merge: true }));
    }
  }

  for (let index = 0; index < payload.services.length; index += 1) {
    const service = payload.services[index];
    const name = (service.name ?? '').trim();
    const categoryId = (service.categoryId ?? '').trim();
    const categoryName = (service.categoryName ?? '').trim();
    if (!name || !categoryId || !categoryName) {
      continue;
    }

    const serviceId = (service.id ?? '').trim() || `service-${slugify(`${categoryId}-${name}`)}`;
    incomingServiceIds.add(serviceId);

    const serviceDocRef = servicesCollection.doc(serviceId);
    const existingData = existingServiceData.get(serviceId) ?? null;

    const basePrice = Number.isFinite(service.price)
      ? Math.max(0, Number(service.price))
      : 0;
    const basePriceCents = Math.round(basePrice * 100);
    const durationMinutes = Number.isFinite(service.duration)
      ? Math.max(0, Number(service.duration))
      : 60;

    const safeImage = (service.image ?? '').trim();
    const headingIdRaw = (service.headingId ?? '').trim();
    const headingNameRaw = (service.headingName ?? '').trim();
    const headingId = headingIdRaw || null;
    const headingName = headingNameRaw || null;
    const headingSlug = headingName ? slugify(headingName) : null;

    const existingPriceModel = existingData && typeof existingData['priceModel'] === 'string'
      ? (existingData['priceModel'] as string)
      : 'fixed';
    const existingIcon = existingData && typeof existingData['icon'] === 'string'
      ? (existingData['icon'] as string)
      : undefined;
    const existingImageUrl = existingData && typeof existingData['imageUrl'] === 'string'
      ? (existingData['imageUrl'] as string)
      : null;
    const existingPrimaryImageUrl = existingData && typeof existingData['primaryImageUrl'] === 'string'
      ? (existingData['primaryImageUrl'] as string)
      : null;
    const existingRequiredSkills = existingData && Array.isArray(existingData['requiredSkills'])
      ? (existingData['requiredSkills'] as unknown[]).filter((item): item is string => typeof item === 'string')
      : [];
    const existingPricing = existingData && typeof existingData['pricing'] === 'object' && existingData['pricing'] !== null
      ? { ...(existingData['pricing'] as Record<string, unknown>) }
      : null;

    const serviceData: Record<string, unknown> = {
      serviceName: name,
      serviceNameLower: name.toLowerCase(),
      name,
      slug: slugify(name),
      description: service.description ?? '',
      detailedDescription: service.description ?? '',
  basePrice: basePriceCents,
      basePriceCents,
      priceModel: existingPriceModel,
      priceDetails: `Starting from INR ${Math.round(basePrice).toString()}`,
      icon: safeImage || existingIcon || 'build',
      imageUrl: safeImage || existingImageUrl,
      primaryImageUrl: safeImage || existingPrimaryImageUrl,
      category: categoryName,
      categoryId,
      categorySlug: slugify(categoryName),
      headingId,
      headingName,
      headingSlug,
      order: typeof service.order === 'number' ? service.order : index,
      headingOrder: typeof service.order === 'number' ? service.order : index,
      isActive: typeof service.isActive === 'boolean' ? service.isActive : true,
      estimatedDurationMinutes: durationMinutes,
      requiredSkills: existingRequiredSkills,
      updatedAt: now,
      updatedBy: adminUid,
      searchTokens: buildSearchTokens(name, categoryName, headingName),
      tags: [slugify(categoryName), headingSlug].filter(Boolean),
    };

    if (safeImage) {
      serviceData.images = FieldValue.arrayUnion(safeImage);
    }

    const pricingPayload: Record<string, unknown> = existingPricing ?? {};
    pricingPayload.model = existingPriceModel;
    pricingPayload.basePrice = basePrice;
    pricingPayload.currency = typeof pricingPayload.currency === 'string' ? pricingPayload.currency : 'INR';
    serviceData.pricing = pricingPayload;

    if (!existingData) {
      serviceData.createdAt = now;
      serviceData.createdBy = adminUid;
      serviceData.averageRating = 0;
      serviceData.totalBookings = 0;
      serviceData.ratingBands = [];
      serviceData.priceModel = 'fixed';
      serviceData.pricing = {
        model: 'fixed',
        basePrice,
        currency: 'INR',
      };
    }

  await queueWrite((activeBatch) => activeBatch.set(serviceDocRef, serviceData, { merge: true }));
  }

  for (const [categoryId] of existingCategoryData.entries()) {
    const categoryDocRef = categoriesCollection.doc(categoryId);
    const existingHeadingIds = existingHeadingsMap.get(categoryId) ?? new Set<string>();

    if (!incomingCategoryIds.has(categoryId)) {
      for (const headingId of existingHeadingIds) {
        const headingDocRef = categoryDocRef.collection('headings').doc(headingId);
        await queueWrite((activeBatch) => activeBatch.delete(headingDocRef));
      }
      await queueWrite((activeBatch) => activeBatch.delete(categoryDocRef));
      continue;
    }

    const incomingHeadingIds = incomingHeadingIdsMap.get(categoryId) ?? new Set<string>();
    for (const headingId of existingHeadingIds) {
      if (!incomingHeadingIds.has(headingId)) {
        const headingDocRef = categoryDocRef.collection('headings').doc(headingId);
        await queueWrite((activeBatch) => activeBatch.delete(headingDocRef));
      }
    }
  }

  for (const [serviceId] of existingServiceData.entries()) {
    if (!incomingServiceIds.has(serviceId)) {
      const serviceDocRef = servicesCollection.doc(serviceId);
      await queueWrite((activeBatch) => activeBatch.delete(serviceDocRef));
    }
  }

  await commitBatch();
};

const handleRouteError = (error: unknown) => {
  if (error instanceof AdminAuthError) {
    return NextResponse.json({ error: error.message }, { status: error.status });
  }

  console.error('[service-tree]', error);
  return NextResponse.json({ error: 'Failed to process service catalog request.' }, { status: 500 });
};

export async function GET(request: NextRequest) {
  try {
    await requireAdminAuth(request);
    ensureFirestoreReady();

    const summary = await readServiceTree();
    return NextResponse.json(summary);
  } catch (error) {
    return handleRouteError(error);
  }
}

export async function POST(request: NextRequest) {
  try {
    const decoded = await requireAdminAuth(request);
    ensureFirestoreReady();

    const payload = (await request.json()) as ServiceTreePayload | null;
    if (!payload || !Array.isArray(payload.categories) || !Array.isArray(payload.services)) {
      return NextResponse.json({ error: 'Invalid payload supplied.' }, { status: 400 });
    }

    if (!payload.services.length) {
      return NextResponse.json({ error: 'Add at least one service before saving.' }, { status: 400 });
    }

    await persistServiceTree(payload, decoded.uid);
    const summary = await readServiceTree();

    return NextResponse.json({ message: 'Service catalog saved successfully.', ...summary });
  } catch (error) {
    return handleRouteError(error);
  }
}
