#->Add overlap constraint
ALTER TABLE room_reservations
ADD CONSTRAINT no_approved_room_overlap
EXCLUDE USING gist (
    room_id WITH =,
    tsrange(
        reservation_date + start_time,
        reservation_date + end_time,
        #include the start time but exclude the end time.
        '[)'
    #compare reservations for the same room.
    ) WITH && #reject overlapping time ranges.
)
WHERE (request_status = 'Approved');
->Test the constraint
BEGIN;

INSERT INTO room_reservations (
    reservation_id,
    event_id,
    room_id,
    reservation_date,
    start_time,
    end_time,
    request_status
)
VALUES (
    99,
    1,
    1,
    '2026-06-01',
    '08:00',
    '10:00',
    'Approved'
);

INSERT INTO room_reservations (
    reservation_id,
    event_id,
    room_id,
    reservation_date,
    start_time,
    end_time,
    request_status
)
VALUES (
    100,
    2,
    1,
    '2026-06-01',
    '09:00',
    '11:00',
    'Approved'
);

ROLLBACK;
#->Room Double Booking
#Enable the required extension
CREATE EXTENSION IF NOT EXISTS btree_gist;
#Add the no-overlap constraint
ALTER TABLE room_reservations
ADD CONSTRAINT no_approved_room_overlap
EXCLUDE USING gist (
    room_id WITH =,
    tsrange(
        reservation_date + start_time,
        reservation_date + end_time,
        '[)'
    ) WITH &&
)
WHERE (request_status = 'Approved');
#Test the constraint
BEGIN;

INSERT INTO room_reservations (
    reservation_id,
    event_id,
    room_id,
    reservation_date,
    start_time,
    end_time,
    request_status
)
VALUES (
    99,
    1,
    1,
    '2026-06-01',
    '08:00',
    '10:00',
    'Approved'
);

INSERT INTO room_reservations (
    reservation_id,
    event_id,
    room_id,
    reservation_date,
    start_time,
    end_time,
    request_status
)
VALUES (
    100,
    2,
    1,
    '2026-06-01',
    '09:00',
    '11:00',
    'Approved'
);

ROLLBACK;
->Apply a 1 hour buffer between meeting (cleaning buffer)
ALTER TABLE room_reservations
ADD CONSTRAINT no_approved_room_overlap_with_buffer
EXCLUDE USING gist (
    room_id WITH =,
    tsrange(
        reservation_date + start_time,
        reservation_date + end_time + INTERVAL '1 hour',
        '[)'
    ) WITH &&
)
WHERE (request_status = 'Approved');
->Event status is defined
ALTER TABLE room_reservations
ADD CONSTRAINT valid_room_request_status
CHECK (request_status IN ('Pending', 'Approved', 'Denied

#Test constraint with rejected term 'waiting'
INSERT INTO room_reservations (
    reservation_id,
    event_id,
    room_id,
    reservation_date,
    start_time,
    end_time,
    request_status
)
VALUES (
    17,
    1,
    1,
    '2026-06-02',
    '08:00',
    '10:00',
    'Waiting'
);

#->Constraint to prevent inactive organization can have events.
#Identify existing violations:
SELECT e.event_id, e.event_name, o.org_name
FROM events AS e
JOIN organizations AS o
    ON e.org_id = o.org_id
WHERE o.active_status = FALSE;
#Create a trigger function:
CREATE OR REPLACE FUNCTION prevent_invalid_deactivation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS '
BEGIN
    IF OLD.active_status = TRUE
       AND NEW.active_status = FALSE
       AND EXISTS (
           SELECT 1
           FROM events
           WHERE org_id = OLD.org_id
       ) THEN

        RAISE EXCEPTION
            ''Organization % cannot be made inactive because it has existing events.'',
            OLD.org_id;
    END IF;

    RETURN NEW;
END;
';

#Confirm the function exists
#Inactive organization tries to create an event
##########################################################################################################
###Euipment table###
##########################################################################################################
#->Prevent zero or negative events
ALTER TABLE equipment_reservations
ADD CONSTRAINT positive_quantity_requested
CHECK (quantity_requested > 0);

ALTER TABLE equipment
ADD CONSTRAINT nonnegative_equipment_inventory
CHECK (quantity_available >= 0);
#Prevent requests greater than inventory
#Create the trigger
CREATE TRIGGER enforce_equipment_inventory
BEFORE INSERT OR UPDATE OF equipment_id, quantity_requested
ON equipment_reservations
FOR EACH ROW
EXECUTE FUNCTION check_equipment_inventory();
#->A return time cannot exist without a checkout time
ALTER TABLE equipment_reservations
ADD CONSTRAINT valid_equipment_return_time
CHECK (
    return_time IS NULL
    OR (
        checkout_time IS NOT NULL
        AND return_time > checkout_time
    )
);
#Test the constraint
INSERT INTO equipment_reservations (
    equipment_reservation_id,
    reservation_id,
    equipment_id,
    quantity_requested,
    checkout_time,
    return_time,
    request_status
)
VALUES (
    99,
    1,
    1,
    1,
    '2026-06-01 10:00:00',
    '2026-06-01 09:00:00',
    'Approved'
);


