CREATE TABLE organizations (
    org_id INTEGER PRIMARY KEY,
    org_name VARCHAR(100) UNIQUE NOT NULL,
    active_status BOOLEAN NOT NULL
);

CREATE TABLE events (
    event_id INTEGER PRIMARY KEY,
    org_id INTEGER NOT NULL,
    event_name VARCHAR(100) NOT NULL,
    projected_attendance INTEGER,
    event_status VARCHAR(20) NOT NULL
        CHECK (event_status IN ('Scheduled',
                                'Completed',
                                'Cancelled')),
    FOREIGN KEY (org_id)
        REFERENCES organizations(org_id)
);

CREATE TABLE rooms (
    room_id INTEGER PRIMARY KEY,
    room_number VARCHAR(20) NOT NULL,
    building VARCHAR(50) NOT NULL
);

CREATE TABLE room_reservations (
    reservation_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL,
    room_id INTEGER NOT NULL,
    reservation_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    request_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (event_id)
        REFERENCES events(event_id),
    FOREIGN KEY (room_id)
        REFERENCES rooms(room_id)
);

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
    event_id INTEGER NOT NULL,
    attendance_count INTEGER NOT NULL,

    FOREIGN KEY (event_id)
        REFERENCES events(event_id)
);