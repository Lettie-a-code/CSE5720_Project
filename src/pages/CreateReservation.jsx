import { useState } from 'react';
import { useAsync } from '../hooks/useAsync';
import { createReservation, getEquipmentAvailability, getRoomReservations } from '../services/equipmentService';
import { ErrorAlert, Spinner, SuccessCard } from '../components/Feedback';

const empty = { reservationId: '', equipmentId: '', quantity: '' };

export default function CreateReservation() {
  const [form, setForm] = useState(empty);
  const [errors, setErrors] = useState({});
  const [submitting, setSubmitting] = useState(false);
  const [serverError, setServerError] = useState(null);
  const [result, setResult] = useState(null);

  const rooms = useAsync(getRoomReservations, []);
  const equipment = useAsync(getEquipmentAvailability, [result]); // refresh after insert

  const selected = equipment.data?.find((e) => String(e.equipment_id) === form.equipmentId);

  function validate() {
    const e = {};
    if (!form.reservationId) e.reservationId = 'Please select a reservation.';
    if (!form.equipmentId) e.equipmentId = 'Please select an equipment type.';
    const q = Number(form.quantity);
    if (form.quantity === '') e.quantity = 'Quantity is required.';
    else if (!Number.isInteger(q) || q <= 0) e.quantity = 'Quantity must be a positive whole number.';
    else if (selected && q > selected.quantity_remaining)
      e.quantity = `Only ${selected.quantity_remaining} ${selected.equipment_type}(s) available.`;
    setErrors(e);
    return Object.keys(e).length === 0;
  }

  async function onSubmit(ev) {
    ev.preventDefault();
    setServerError(null);
    if (!validate()) return;
    setSubmitting(true);
    try {
      setResult(await createReservation(form)); // DB re-checks everything (constraints + trigger)
      setForm(empty);
    } catch (e) {
      setServerError(e.message);
    } finally {
      setSubmitting(false);
    }
  }

  const set = (k) => (e) => { setForm({ ...form, [k]: e.target.value }); setErrors({ ...errors, [k]: undefined }); };
  const loadError = rooms.error || equipment.error;

  return (
    <section className="max-w-xl mx-auto">
      <h1 className="text-2xl font-bold">Create Equipment Reservation</h1>
      <p className="text-slate-400 text-sm mt-1">New requests are submitted with status <b>Pending</b>.</p>

      <div className="mt-6">
        {result ? (
          <SuccessCard result={result} onReset={() => setResult(null)} />
        ) : loadError ? (
          <ErrorAlert message={loadError} onRetry={() => { rooms.reload(); equipment.reload(); }} />
        ) : (
          <form onSubmit={onSubmit} noValidate className="card p-6 space-y-5">
            {serverError && <ErrorAlert message={serverError} />}

            <Field label="Reservation" error={errors.reservationId}>
              <select id="input-reservation" className="input" value={form.reservationId} onChange={set('reservationId')} disabled={rooms.loading}>
                <option value="">{rooms.loading ? 'Loading…' : 'Select a reservation'}</option>
                {rooms.data?.map((r) => (
                  <option key={r.reservation_id} value={r.reservation_id}>
                    #{r.reservation_id} — {r.events?.event_name} ({r.rooms?.building} {r.rooms?.room_number})
                  </option>
                ))}
              </select>
            </Field>

            <Field label="Equipment Type" error={errors.equipmentId}>
              <select id="input-equipment" className="input" value={form.equipmentId} onChange={set('equipmentId')} disabled={equipment.loading}>
                <option value="">{equipment.loading ? 'Loading…' : 'Select equipment'}</option>
                {equipment.data?.map((e) => (
                  <option key={e.equipment_id} value={e.equipment_id} disabled={e.quantity_remaining <= 0}>
                    {e.equipment_type} — {e.quantity_remaining} available
                  </option>
                ))}
              </select>
            </Field>

            <Field label="Quantity Requested" error={errors.quantity}
              hint={selected && `Max ${selected.quantity_remaining} of ${selected.quantity_available} total`}>
              <input id="input-quantity" type="number" min="1" step="1" className="input"
                max={selected?.quantity_remaining} value={form.quantity} onChange={set('quantity')} />
            </Field>

            <button id="btn-submit" type="submit" className="btn-primary w-full" disabled={submitting}>
              {submitting ? <><Spinner /> Submitting…</> : 'Submit Reservation'}
            </button>
          </form>
        )}
      </div>
    </section>
  );
}

function Field({ label, error, hint, children }) {
  return (
    <label className="block text-sm">
      <span className="text-slate-300 font-medium">{label} <span className="text-rose-400">*</span></span>
      <div className="mt-1">{children}</div>
      {error ? <p className="mt-1 text-xs text-rose-400">{error}</p>
        : hint ? <p className="mt-1 text-xs text-slate-500">{hint}</p> : null}
    </label>
  );
}
