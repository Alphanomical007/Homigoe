import { useState, useCallback, useEffect } from 'react';

interface UseApiState<T> {
  data: T | null;
  loading: boolean;
  error: Error | null;
  refetch: () => Promise<void>;
}

export function useApi<T>(
  fetcher: () => Promise<T>,
  dependencies: any[] = []
): UseApiState<T> {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);

  const refetch = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const result = await fetcher();
      setData(result);
    } catch (err) {
      setError(err instanceof Error ? err : new Error('Unknown error'));
    } finally {
      setLoading(false);
    }
  }, [fetcher]);

  useEffect(() => {
    refetch();
  }, dependencies);

  return { data, loading, error, refetch };
}

interface UsePaginatedApiState<T> {
  data: T[];
  loading: boolean;
  error: Error | null;
  page: number;
  pageSize: number;
  total: number;
  hasMore: boolean;
  goToPage: (page: number) => Promise<void>;
  nextPage: () => Promise<void>;
  prevPage: () => Promise<void>;
  setPageSize: (size: number) => Promise<void>;
  refetch: () => Promise<void>;
}

export function usePaginatedApi<T>(
  fetcher: (page: number, pageSize: number) => Promise<{ data: T[]; total: number }>,
  initialPageSize: number = 10
): UsePaginatedApiState<T> {
  const [data, setData] = useState<T[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);
  const [page, setPage] = useState(0);
  const [pageSize, setPageSizeState] = useState(initialPageSize);
  const [total, setTotal] = useState(0);

  const fetchData = useCallback(async (p: number, ps: number) => {
    setLoading(true);
    setError(null);
    try {
      const result = await fetcher(p, ps);
      setData(result.data);
      setTotal(result.total);
      setPage(p);
      setPageSizeState(ps);
    } catch (err) {
      setError(err instanceof Error ? err : new Error('Unknown error'));
    } finally {
      setLoading(false);
    }
  }, [fetcher]);

  useEffect(() => {
    fetchData(0, initialPageSize);
  }, []);

  const goToPage = useCallback(
    async (newPage: number) => {
      await fetchData(newPage, pageSize);
    },
    [fetchData, pageSize]
  );

  const nextPage = useCallback(async () => {
    await goToPage(page + 1);
  }, [goToPage, page]);

  const prevPage = useCallback(async () => {
    if (page > 0) {
      await goToPage(page - 1);
    }
  }, [goToPage, page]);

  const setPageSizeCallback = useCallback(async (size: number) => {
    await fetchData(0, size);
  }, [fetchData]);

  const refetch = useCallback(async () => {
    await fetchData(page, pageSize);
  }, [fetchData, page, pageSize]);

  const hasMore = (page + 1) * pageSize < total;

  return {
    data,
    loading,
    error,
    page,
    pageSize,
    total,
    hasMore,
    goToPage,
    nextPage,
    prevPage,
    setPageSize: setPageSizeCallback,
    refetch,
  };
}

interface UseInfiniteScrollState<T> {
  data: T[];
  loading: boolean;
  error: Error | null;
  hasMore: boolean;
  loadMore: () => Promise<void>;
  refetch: () => Promise<void>;
}

export function useInfiniteScroll<T>(
  fetcher: (page: number) => Promise<{ data: T[]; hasMore: boolean }>,
  pageSize: number = 20
): UseInfiniteScrollState<T> {
  const [data, setData] = useState<T[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<Error | null>(null);
  const [page, setPage] = useState(0);
  const [hasMore, setHasMore] = useState(true);
  const [initialLoad, setInitialLoad] = useState(true);

  const loadMore = useCallback(async () => {
    if (loading || !hasMore) return;

    setLoading(true);
    setError(null);
    try {
      const result = await fetcher(page);
      setData((prev) => [...prev, ...result.data]);
      setHasMore(result.hasMore);
      setPage((prev) => prev + 1);
    } catch (err) {
      setError(err instanceof Error ? err : new Error('Unknown error'));
    } finally {
      setLoading(false);
    }
  }, [fetcher, page, hasMore, loading]);

  useEffect(() => {
    if (initialLoad) {
      loadMore();
      setInitialLoad(false);
    }
  }, []);

  const refetch = useCallback(async () => {
    setData([]);
    setPage(0);
    setHasMore(true);
    setInitialLoad(true);
  }, []);

  return { data, loading, error, hasMore, loadMore, refetch };
}
