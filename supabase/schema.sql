-- =====================================================================
-- Student Organization Event & Equipment Reservation System
-- Run in Supabase SQL Editor (then run seed.sql)
-- =====================================================================

DROP VIEW  IF EXISTS equipment_availability;
DROP TABLE IF EXISTS attendance, equipment_reservations, equipment,
                     room_reservations, rooms, events, organizations CASCADE;

-- ---------- Core entities -------------------------------------------
CREATE TABLE organizations (
    organization_id   INTEGER PRIMARY KEY,
    organization_name VARCHAR(150) NOT NULL UNIQUE,
    contact_email     VARCHAR(150) NOT NULL
);

CREATE TABLE events (
    event_id        INTEGER PRIMARY KEY,
    organization_id INTEGER NOT NULL,
    event_name      VARCHAR(150) NOT NULL,
    event_date      DATE NOT NULL,
    FOREIGN KEY (organization_id) REFERENCES organizations(organization_id)
);

CREATE TABLE rooms (
    room_id     INTEGER PRIMARY KEY,
    building    VARCHAR(100) NOT NULL,
    room_number VARCHAR(20)  NOT NULL,
    capacity    INTEGER NOT NULL CHECK (capacity > 0),
    UNIQUE (building, room_number)
);

CREATE TABLE room_reservations (
    reservation_id INTEGER PRIMARY KEY,
    event_id       INTEGER NOT NULL,
    room_id        INTEGER NOT NULL,
    start_time     TIMESTAMP NOT NULL,
    end_time       TIMESTAMP NOT NULL,
    CHECK (end_time > start_time),
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (room_id)  REFERENCES rooms(room_id)
);

-- ---------- Equipment (provided DDL) --------------------------------
CREATE TABLE equipment (
    equipment_id INTEGER PRIMARY KEY,
    equipment_type VARCHAR(100) NOT NULL,
    quantity_available INTEGER NOT NULL
);

CREATE TABLE equipment_reservations (
    equipment_reservation_id INTEGER PRIMARY KEY,
    reservation_id INTEGER NOT NULL,
    equipment_id INTEGER NOT NULL,
    quantity_requested INTEGER NOT NULL,
    checkout_time TIMESTAMP,
    return_time TIMESTAMP,
    request_status VARCHAR(20) NOT NULL
    CHECK (request_status IN ('Pending', 'Approved', 'Denied')),

    FOREIGN KEY (reservation_id)
        REFERENCES room_reservations(reservation_id),

    FOREIGN KEY (equipment_id)
        REFERENCES equipment(equipment_id)
);

CREATE TABLE attendance (
    attendance_id INTEGER PRIMARY KEY,
    event_id      INTEGER NOT NULL,
    student_id    VARCHAR(20) NOT NULL,
    checked_in_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (event_id, student_id),
    FOREIGN KEY (event_id) REFERENCES events(event_id)
);

-- ---------- Additive integrity rules (do not change provided DDL) ---
ALTER TABLE equipment
    ADD CONSTRAINT equipment_type_unique UNIQUE (equipment_type),
    ADD CONSTRAINT equipment_qty_nonneg  CHECK (quantity_available >= 0);

ALTER TABLE equipment_reservations
    ADD CONSTRAINT eq_res_qty_positive CHECK (quantity_requested > 0),
    ADD CONSTRAINT eq_res_time_order   CHECK (return_time IS NULL OR checkout_time IS NULL OR return_time > checkout_time),
    ALTER COLUMN request_status SET DEFAULT 'Pending';

-- Generated identifier for new reservations
CREATE SEQUENCE equipment_reservations_id_seq OWNED BY equipment_reservations.equipment_reservation_id;
ALTER TABLE equipment_reservations
    ALTER COLUMN equipment_reservation_id SET DEFAULT nextval('equipment_reservations_id_seq');

-- ---------- Business rule: cannot exceed available inventory --------
-- Remaining = quantity_available - SUM(quantity of Pending/Approved requests)
CREATE VIEW equipment_availability WITH (security_invoker = true) AS
SELECT e.equipment_id,
       e.equipment_type,
       e.quantity_available,
       e.quantity_available - COALESCE(SUM(r.quantity_requested)
            FILTER (WHERE r.request_status IN ('Pending','Approved')), 0) AS quantity_remaining
FROM equipment e
LEFT JOIN equipment_reservations r ON r.equipment_id = e.equipment_id
GROUP BY e.equipment_id;

CREATE OR REPLACE FUNCTION check_equipment_availability()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
    v_remaining INTEGER;
BEGIN
    -- lock the equipment row so concurrent inserts can't oversubscribe
    PERFORM 1 FROM equipment WHERE equipment_id = NEW.equipment_id FOR UPDATE;

    SELECT quantity_remaining INTO v_remaining
    FROM equipment_availability WHERE equipment_id = NEW.equipment_id;

    IF v_remaining IS NULL THEN
        RAISE EXCEPTION 'Equipment % does not exist', NEW.equipment_id USING ERRCODE = '23503';
    END IF;

    IF NEW.request_status IN ('Pending','Approved') AND NEW.quantity_requested > v_remaining THEN
        RAISE EXCEPTION 'Insufficient inventory: requested %, only % available',
              NEW.quantity_requested, v_remaining USING ERRCODE = 'P0001';
    END IF;
    RETURN NEW;
END $$;

CREATE TRIGGER trg_check_equipment_availability
BEFORE INSERT ON equipment_reservations
FOR EACH ROW EXECUTE FUNCTION check_equipment_availability();

-- ---------- Row Level Security (demo: public read, insert reservations) ---
ALTER TABLE organizations          ENABLE ROW LEVEL SECURITY;
ALTER TABLE events                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE rooms                  ENABLE ROW LEVEL SECURITY;
ALTER TABLE room_reservations      ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipment              ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipment_reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance             ENABLE ROW LEVEL SECURITY;

CREATE POLICY read_all ON organizations          FOR SELECT USING (true);
CREATE POLICY read_all ON events                 FOR SELECT USING (true);
CREATE POLICY read_all ON rooms                  FOR SELECT USING (true);
CREATE POLICY read_all ON room_reservations      FOR SELECT USING (true);
CREATE POLICY read_all ON equipment              FOR SELECT USING (true);
CREATE POLICY read_all ON equipment_reservations FOR SELECT USING (true);
CREATE POLICY read_all ON attendance             FOR SELECT USING (true);

-- Clients may only create Pending requests; approval is an admin action.
CREATE POLICY insert_pending ON equipment_reservations
    FOR INSERT WITH CHECK (request_status = 'Pending');

GRANT USAGE ON SEQUENCE equipment_reservations_id_seq TO anon, authenticated;
GRANT SELECT ON equipment_availability TO anon, authenticated;
