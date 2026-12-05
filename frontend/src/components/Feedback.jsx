export function StatusBadge({ status }) {
  const styles = {
    Pending: 'bg-amber-400/15 text-amber-300 ring-amber-400/30',
    Approved: 'bg-emerald-400/15 text-emerald-300 ring-emerald-400/30',
    Denied: 'bg-rose-400/15 text-rose-300 ring-rose-400/30',
  };
  return (
    <span className={`inline-flex rounded-full px-2.5 py-0.5 text-xs font-semibold ring-1 ${styles[status] ?? 'bg-slate-700'}`}>
      {status}
    </span>
  );
}

export function TableSkeleton({ rows = 6, cols = 7 }) {
  return (
    <div className="card p-4 space-y-3" aria-busy="true" aria-label="Loading reservations">
      {Array.from({ length: rows }).map((_, i) => (
        <div key={i} className="grid gap-3" style={{ gridTemplateColumns: `repeat(${cols}, 1fr)` }}>
          {Array.from({ length: cols }).map((__, j) => (
            <div key={j} className="h-4 rounded bg-white/10 animate-pulse" />
          ))}
        </div>
      ))}
    </div>
  );
}

export function Spinner() {
  return <span className="h-4 w-4 rounded-full border-2 border-white/30 border-t-white animate-spin" />;
}

export function EmptyState({ message = 'No reservations match your filters.' }) {
  return (
    <div className="card p-10 text-center">
      <div className="text-4xl mb-2">📭</div>
      <p className="font-medium">{message}</p>
      <p className="text-sm text-slate-400 mt-1">Try clearing a filter.</p>
    </div>
  );
}

export function ErrorAlert({ message, onRetry }) {
  return (
    <div role="alert" className="rounded-xl border border-rose-500/30 bg-rose-500/10 p-4 text-rose-200 flex items-start justify-between gap-4">
      <div><p className="font-semibold">Something went wrong</p><p className="text-sm mt-1">{message}</p></div>
      {onRetry && <button onClick={onRetry} className="text-sm underline shrink-0">Retry</button>}
    </div>
  );
}

export function SuccessCard({ result, onReset }) {
  return (
    <div role="status" className="card border-emerald-500/30 p-6 text-center">
      <div className="mx-auto mb-3 grid h-12 w-12 place-items-center rounded-full bg-emerald-500/20 text-2xl">✓</div>
      <h2 className="text-lg font-semibold text-emerald-300">Equipment reservation created successfully.</h2>
      <dl className="mt-4 inline-grid grid-cols-2 gap-x-6 gap-y-2 text-left text-sm">
        <dt className="text-slate-400">Reservation ID:</dt>
        <dd id="result-id" className="font-mono font-semibold">{result.equipment_reservation_id}</dd>
        <dt className="text-slate-400">Status:</dt>
        <dd><StatusBadge status={result.request_status} /></dd>
      </dl>
      <div className="mt-6"><button id="btn-new-another" onClick={onReset} className="btn-primary">Create another</button></div>
    </div>
  );
}
