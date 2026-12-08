import { supabase, isConfigured } from '../lib/supabaseClient';

export const STATUSES = ['Pending', 'Approved', 'Denied'];

function client() {
    if (!isConfigured) {
        throw new Error(
            'Supabase is not configured. Add VITE_SUPABASE_URL and VITE_SUPABASE_PUBLISHABLE_KEY to .env.local.'
        );
    }

    return supabase;
}
/** Translate PostgreSQL / PostgREST errors into user-friendly messages. */
export function mapSupabaseError(error) {
  if (!error) return null;
  switch (error.code) {
    case 'P0001': return error.message; // trigger: insufficient inventory
    case '23514': return 'The request violates a database rule (e.g. quantity must be positive).';
    case '23503': return 'The selected reservation or equipment no longer exists.';
    case '23505': return 'A reservation with this ID already exists.';
    case '42501': return 'You do not have permission to perform this action.';
    default:      return error.message || 'Unexpected database error.';
  }
}

async function run(query) {
  const { data, error } = await query;
  if (error) throw new Error(mapSupabaseError(error));
  return data;
}

/** SELECT equipment types with live remaining inventory (view). */
export function getEquipmentAvailability() {
  return run(
    client().from('equipment_availability')
      .select('equipment_id, equipment_type, quantity_available, quantity_remaining')
      .order('equipment_type')
  );
}

/** SELECT room reservations with their event name for the dropdown. */
export function getRoomReservations() {
  return run(
    client().from('room_reservations')
      .select('reservation_id, start_time, events ( event_name ), rooms ( building, room_number )')
      .order('reservation_id')
  );
}

/** SELECT equipment reservations joined (via FKs) to equipment and events. */
export async function searchReservations({ equipmentType = '', status = '' } = {}) {
  let q = client()
    .from('equipment_reservations')
    .select(`
      equipment_reservation_id,
      quantity_requested,
      checkout_time,
      return_time,
      request_status,
      equipment!inner ( equipment_type ),
      room_reservations ( reservation_id, events ( event_name ) )
    `);

  // Filter values are sent as bound parameters, never concatenated into SQL.
  if (equipmentType) q = q.eq('equipment.equipment_type', equipmentType);
  if (status) q = q.eq('request_status', status);

  const rows = await run(q.order('equipment_reservation_id'));
  return rows.map((r) => ({
    id: r.equipment_reservation_id,
    eventName: r.room_reservations?.events?.event_name ?? '—',
    equipmentType: r.equipment?.equipment_type ?? '—',
    quantity: r.quantity_requested,
    checkoutTime: r.checkout_time,
    returnTime: r.return_time,
    status: r.request_status,
  }));
}

/** INSERT a new Pending reservation; returns generated id + status. */
export function createReservation({ reservationId, equipmentId, quantity }) {
  return run(
    client().from('equipment_reservations')
      .insert({
        reservation_id: Number(reservationId),
        equipment_id: Number(equipmentId),
        quantity_requested: Number(quantity),
        request_status: 'Pending',
      })
      .select('equipment_reservation_id, request_status')
      .single()
  );
}
