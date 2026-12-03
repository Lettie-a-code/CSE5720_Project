import { useMemo, useState } from 'react';

export default function SortableTable({ columns, rows, rowKey }) {
  const [sort, setSort] = useState({ key: columns[0].key, dir: 'asc' });

  const sorted = useMemo(() => {
    const out = [...rows];
    out.sort((a, b) => {
      const x = a[sort.key], y = b[sort.key];
      if (x == null) return 1;
      if (y == null) return -1;
      const cmp = typeof x === 'number' ? x - y : String(x).localeCompare(String(y));
      return sort.dir === 'asc' ? cmp : -cmp;
    });
    return out;
  }, [rows, sort]);

  const toggle = (key) =>
    setSort((s) => ({ key, dir: s.key === key && s.dir === 'asc' ? 'desc' : 'asc' }));

  return (
    <>
      {/* Desktop table */}
      <div className="card hidden md:block overflow-x-auto">
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b border-white/10 text-left text-slate-400">
              {columns.map((c) => (
                <th key={c.key} className="px-4 py-3 font-medium">
                  <button id={`sort-${c.key}`} onClick={() => toggle(c.key)} className="inline-flex items-center gap-1 hover:text-white">
                    {c.label}
                    <span className="text-xs">{sort.key === c.key ? (sort.dir === 'asc' ? '▲' : '▼') : '↕'}</span>
                  </button>
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {sorted.map((r) => (
              <tr key={r[rowKey]} className="border-b border-white/5 hover:bg-white/5 transition">
                {columns.map((c) => (
                  <td key={c.key} className="px-4 py-3 whitespace-nowrap">{c.render ? c.render(r) : r[c.key]}</td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Mobile cards */}
      <div className="md:hidden space-y-3">
        <select className="input" value={`${sort.key}:${sort.dir}`}
          onChange={(e) => { const [key, dir] = e.target.value.split(':'); setSort({ key, dir }); }}>
          {columns.flatMap((c) => [
            <option key={c.key + 'a'} value={`${c.key}:asc`}>Sort: {c.label} ▲</option>,
            <option key={c.key + 'd'} value={`${c.key}:desc`}>Sort: {c.label} ▼</option>,
          ])}
        </select>
        {sorted.map((r) => (
          <div key={r[rowKey]} className="card p-4 grid grid-cols-2 gap-2 text-sm">
            {columns.map((c) => (
              <div key={c.key}>
                <div className="text-xs text-slate-400">{c.label}</div>
                <div>{c.render ? c.render(r) : r[c.key]}</div>
              </div>
            ))}
          </div>
        ))}
      </div>
    </>
  );
}
