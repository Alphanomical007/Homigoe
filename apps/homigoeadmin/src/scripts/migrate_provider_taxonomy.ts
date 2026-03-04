import { FieldValue } from 'firebase-admin/firestore';
import { initAdminOrThrow } from './_init_admin';
import { SERVICE_CATALOG } from '../data/seed_data';

const { db, projectId } = initAdminOrThrow();
console.log(`✅ Provider taxonomy migration initialized (projectId: ${projectId})`);

const CANONICAL_CATEGORY_IDS = new Set<string>(
  SERVICE_CATALOG.map((category) => category.id),
);

const CATEGORY_ALIASES: Record<string, string> = {
  'appliance-repair': 'appliance',
  appliance_repair: 'appliance',
  ac_repair: 'appliance',
  electrical: 'electrician',
  plumbing: 'plumber',
  home_cleaning: 'cleaning',
  salon_at_home: 'beauty',
  beauty_salon: 'beauty',
  dry_cleaning: 'laundry',
  packers_movers: 'moving',
  car_wash: 'auto-care',
  food: 'food-delivery',
  takeaway: 'food-delivery',
  insta_grocery: 'grocery',
  pharmacy: 'medicine',
  hotel_booking: 'travel',
  taxi: 'mobility',
  movie_tickets: 'entertainment',
};

function normalizeCategoryId(value: string): string {
  const normalized = value.trim().toLowerCase().replace(/\s+/g, '_');
  if (CANONICAL_CATEGORY_IDS.has(normalized)) {
    return normalized;
  }
  const alias = CATEGORY_ALIASES[normalized];
  return alias && CANONICAL_CATEGORY_IDS.has(alias) ? alias : normalized;
}

function normalizeCategoryIds(values: string[]): string[] {
  return [
    ...new Set(
      values
        .map(normalizeCategoryId)
        .filter((id) => CANONICAL_CATEGORY_IDS.has(id)),
    ),
  ];
}

function pickArrayString(source: unknown): string[] {
  if (!Array.isArray(source)) return [];
  return source
    .filter((entry): entry is string => typeof entry === 'string')
    .map((entry) => entry.trim())
    .filter(Boolean);
}

function asRecord(value: unknown): Record<string, unknown> {
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    return {};
  }
  return value as Record<string, unknown>;
}

async function migrateCollection(collectionName: 'users' | 'providers'): Promise<number> {
  const snapshot = await db.collection(collectionName).get();
  if (snapshot.empty) {
    console.log(`ℹ️  No docs in ${collectionName}`);
    return 0;
  }

  let updated = 0;
  let batch = db.batch();
  let batchOps = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();

    if (collectionName === 'users') {
      const role = typeof data.role === 'string' ? data.role : '';
      if (role !== 'provider') {
        continue;
      }
    }

    const providerDetails = asRecord(data.providerDetails);

    const candidateIds = [
      ...pickArrayString(data.services),
      ...pickArrayString(data.categories),
      ...pickArrayString(providerDetails.serviceCategories),
      typeof data.serviceCategory === 'string' ? data.serviceCategory : '',
    ].filter(Boolean);

    const normalized = normalizeCategoryIds(candidateIds);
    const primary = normalized[0] ?? null;

    const catalog = Array.isArray(data.serviceCatalog)
      ? data.serviceCatalog
          .map((entry) => {
            const record = asRecord(entry);
            if (Object.keys(record).length === 0) {
              return null;
            }

            const rawCategory =
              (typeof record.category === 'string' && record.category) ||
              (typeof record.categoryId === 'string' && record.categoryId) ||
              '';

            const category = rawCategory
              ? normalizeCategoryId(rawCategory)
              : undefined;

            return {
              ...record,
              ...(category && CANONICAL_CATEGORY_IDS.has(category)
                ? { category, categoryId: category }
                : {}),
            };
          })
          .filter((entry): entry is Record<string, unknown> => !!entry)
      : [];

    const nextProviderDetails = {
      ...providerDetails,
      serviceCategories: normalized,
    };

    const patch: Record<string, unknown> = {
      services: normalized,
      categories: normalized,
      serviceCategory: primary,
      primaryCategory: primary,
      providerDetails: nextProviderDetails,
      updatedAt: FieldValue.serverTimestamp(),
    };

    if (catalog.length > 0) {
      patch.serviceCatalog = catalog;
    }

    const hasCategoryDelta = JSON.stringify(pickArrayString(data.services)) !== JSON.stringify(normalized)
      || JSON.stringify(pickArrayString(data.categories)) !== JSON.stringify(normalized)
      || (typeof data.serviceCategory === 'string' ? data.serviceCategory : null) !== primary
      || (typeof data.primaryCategory === 'string' ? data.primaryCategory : null) !== primary
      || JSON.stringify(pickArrayString(providerDetails.serviceCategories)) !== JSON.stringify(normalized);

    if (!hasCategoryDelta && catalog.length === 0) {
      continue;
    }

    batch.set(doc.ref, patch, { merge: true });
    batchOps += 1;
    updated += 1;

    if (batchOps >= 400) {
      await batch.commit();
      batch = db.batch();
      batchOps = 0;
    }
  }

  if (batchOps > 0) {
    await batch.commit();
  }

  return updated;
}

async function main() {
  console.log('🚀 Starting provider taxonomy migration...');
  const usersUpdated = await migrateCollection('users');
  const providersUpdated = await migrateCollection('providers');

  console.log('✅ Provider taxonomy migration complete.');
  console.log(`   users updated: ${usersUpdated}`);
  console.log(`   providers updated: ${providersUpdated}`);
}

main().catch((error) => {
  console.error('❌ Migration failed:', error);
  process.exit(1);
});
