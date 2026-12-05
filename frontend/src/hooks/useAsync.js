import { useCallback, useEffect, useState } from 'react';

/** Runs an async fn whenever deps change; exposes loading/error/data. */
export function useAsync(fn, deps = []) {
  const [state, setState] = useState({ loading: true, error: null, data: null });

  const execute = useCallback(async () => {
    setState((s) => ({ ...s, loading: true, error: null }));
    try {
      setState({ loading: false, error: null, data: await fn() });
    } catch (e) {
      setState({ loading: false, error: e.message, data: null });
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps);

  useEffect(() => { execute(); }, [execute]);
  return { ...state, reload: execute };
}
