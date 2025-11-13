import ProtectedRoute from '@/components/ProtectedRoute';
import DashboardLayout from '@/components/layout/DashboardLayout';
import ProviderDetailsPage from '@/components/ProviderDetailsPage';

type MaybePromise<T> = T | Promise<T>;

type RouteParams = Record<string, string | string[] | undefined>;

const resolveProviderId = (rawParams: RouteParams | undefined): string => {
  if (!rawParams) {
    return '';
  }

  const idValue = rawParams.id;

  if (typeof idValue === 'string') {
    return idValue;
  }

  if (Array.isArray(idValue)) {
    return idValue[0] ?? '';
  }

  return '';
};

export default async function ProviderDetails({
  params,
}: {
  params?: MaybePromise<RouteParams>;
}) {
  const resolvedParams = params && typeof (params as Promise<RouteParams>).then === 'function'
    ? await params
    : (params as RouteParams | undefined);

  const providerId = resolveProviderId(resolvedParams);

  return (
    <ProtectedRoute>
      <DashboardLayout>
        <ProviderDetailsPage providerId={providerId} />
      </DashboardLayout>
    </ProtectedRoute>
  );
}