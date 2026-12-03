import { useState } from 'react';
import { useAsync } from '../hooks/useAsync';
import { getEquipmentAvailability, searchReservations, STATUSES } from '../services/equipmentService';
import SortableTable from '../components/SortableTable';
import { EmptyState, ErrorAlert, StatusBadge, TableSkeleton } from '../components/Feedback';

const fmt = (ts) => (ts ? new Date(ts).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' }) : '—');

const columns = [
  { key: 'id', label: 'Reservation ID', render: (r) => <span className="font-mono">#{r.id}</span> },
  { key: 'eventName', label: 'Event Name' },
  { key: 'equipmentType', label: 'Equipment Type' },
  { key: 'quantity', label: 'Qty Requested' },
  { key: 'checkoutTime', label: 'Checkout Time', render: (r) => fmt(r.checkoutTime) },
  { key: 'returnTime', label: 'Return Time', render: (r) => fmt(r.returnTime) },
  { key: 'status', label: 'Request Status', render: (r) => <StatusBadge status={r.status} /> },
];

export default function SearchReservations() {
  const [equipmentType, setEquipmentType] = useState('');
  const [status, setStatus] = useState('');

  const types = useAsync(getEquipmentAvailability, []);
  const res = useAsync(() => searchReservations({ equipmentType, status }), [equipmentType, status]);

  return (
    <section>
      <h1 className="text-2xl font-bold">Search Equipment Reservations</h1>
      <p className="text-slate-400 text-sm mt-1">Records retrieved live from PostgreSQL via Supabase.</p>

      <div className="card mt-6 p-4 grid gap-4 sm:grid-cols-3">
        <label className="text-sm">
          <span className="text-slate-400">Equipment Type</span>
          <select id="filter-type" className="input mt-1" value={equipmentType} onChange={(e) => setEquipmentType(e.target.value)}>
            <option value="">All types</option>
            {types.data?.map((t) => <option key={t.equipment_id} value={t.equipment_type}>{t.equipment_type}</option>)}
          </select>
        </label>
        <label className="text-sm">
          <span className="text-slate-400">Reservation Status</span>
          <select id="filter-status" className="input mt-1" value={status} onChange={(e) => setStatus(e.target.value)}>
            <option value="">All statuses</option>
            {STATUSES.map((s) => <option key={s}>{s}</option>)}
          </select>
        </label>
        <div className="flex items-end text-sm text-slate-400">
          {!res.loading && res.data && `${res.data.length} result${res.data.length === 1 ? '' : 's'}`}
        </div>
      </div>

      <div className="mt-6">
        {res.loading ? <TableSkeleton />
          : res.error ? <ErrorAlert message={res.error} onRetry={res.reload} />
          : res.data.length === 0 ? <EmptyState />
          : <SortableTable columns={columns} rows={res.data} rowKey="id" />}
      </div>
    </section>
  );
}
