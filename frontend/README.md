# Campus Reserve — Student Organization Event & Equipment Reservation System

React 18 · Vite · Tailwind CSS v4 · Supabase (PostgreSQL)

## Setup
1. Create a Supabase project. In the **SQL Editor** run `supabase/schema.sql`, then `supabase/seed.sql`.
2. Copy `.env.example` → `.env` and fill in the URL + anon key (Project Settings → API).
3. `npm install` then `npm run dev` → http://localhost:5173

## System Architecture
```mermaid
flowchart LR
  U[User Browser] --> R["React SPA (Vite + Tailwind)"]
  R --> S["services/equipmentService.js"]
  S --> C["supabase-js client"]
  C -- "HTTPS REST (PostgREST), parameterized" --> API["Supabase API + RLS"]
  API --> DB[("PostgreSQL: tables, constraints, trigger, view")]
```

## Component Hierarchy
```
main.jsx (BrowserRouter)
└── Layout (Navbar + Outlet)
    ├── SearchReservations  (/)
    │   ├── filter selects (Equipment Type, Status)
    │   ├── TableSkeleton | ErrorAlert | EmptyState
    │   └── SortableTable → StatusBadge
    └── CreateReservation   (/new)
        ├── Field × 3 (Reservation ▾, Equipment Type ▾, Quantity)
        ├── ErrorAlert (server) · Spinner (submitting)
        └── SuccessCard → StatusBadge
```

## Folder Structure
```
uni-reservations/
├── supabase/  schema.sql · seed.sql
├── src/
│   ├── lib/supabaseClient.js
│   ├── services/equipmentService.js
│   ├── hooks/useAsync.js
│   ├── components/ Layout.jsx · SortableTable.jsx · Feedback.jsx
│   ├── pages/ SearchReservations.jsx · CreateReservation.jsx
│   ├── index.css · main.jsx
├── index.html · vite.config.js · .env.example
```

## Error Handling Strategy
| Layer | Mechanism |
|---|---|
| Client form | `validate()` – required, positive integer, ≤ remaining inventory; inline field messages |
| Service | `run()` unwraps `{data, error}`; `mapSupabaseError()` maps PG codes (`P0001`, `23514`, `23503`, `23505`, `42501`) to readable text |
| Database | CHECK/FK/NOT NULL constraints + availability trigger = final authority |
| UI | Loading skeleton/spinner, `ErrorAlert` with Retry, `EmptyState`, `SuccessCard` |
| Config | Missing `.env` produces a clear error message instead of a crash |

## Database Concepts Demonstrated
**Primary & foreign keys** – every table has a PK. `equipment_reservations.reservation_id → room_reservations`, `equipment_id → equipment`; `room_reservations → events, rooms`; `events → organizations`; `attendance → events`. The Search screen follows these FKs in one query (`equipment!inner(...)`, `room_reservations(events(event_name))`) to show the **Event Name**.

**Constraints** – `NOT NULL`, `CHECK (request_status IN ('Pending','Approved','Denied'))`, `CHECK (quantity_requested > 0)`, `CHECK (return_time > checkout_time)`, `UNIQUE (equipment_type)`, `UNIQUE (event_id, student_id)`, `CHECK (end_time > start_time)`.

**Input validation** – two layers: the client validates first so users get quick feedback, and PostgreSQL validates again and has the final say. Dropdowns mean users never type raw IDs.

**Safe database access** – all queries use the supabase-js builder (`.eq()`, `.insert({...})`). Values are sent as JSON/query parameters and PostgREST binds them as parameters, so user input is never concatenated into SQL. Row Level Security allows public SELECT, and INSERT only of `Pending` requests.

**Read (SELECT)** – `searchReservations`, `getEquipmentAvailability` (aggregate view with `SUM … FILTER`), `getRoomReservations`.

**Write (INSERT)** – `createReservation` → `.insert().select().single()` returns the sequence‑generated `equipment_reservation_id` and the default `request_status`.

**Business rules** – the `BEFORE INSERT` trigger `check_equipment_availability()` locks the equipment row and rejects requests where quantity > `quantity_available − Σ(Pending + Approved)`. Denied requests do not use up inventory. New requests always start as `Pending`, enforced by the column default and the RLS policy.

### Try the rules (SQL Editor)
```sql
INSERT INTO equipment_reservations (reservation_id, equipment_id, quantity_requested) VALUES (101, 8, 5);  -- insufficient inventory (Drone)
INSERT INTO equipment_reservations (reservation_id, equipment_id, quantity_requested) VALUES (101, 1, 0);  -- 23514 check
INSERT INTO equipment_reservations (reservation_id, equipment_id, quantity_requested) VALUES (999, 1, 1);  -- 23503 FK
```
