-- =====================================
--Show inactive organizations
-- =====================================
SELECT org_name,
active_status
FROM organizations
WHERE active_status=FALSE
ORDER BY org_name ASC;

-- ==========================================================================
-- Display active groups by name that are active and have no events scheduled.
-- ==========================================================================
SELECT o.org_name
FROM organizations AS o
LEFT JOIN events AS e
    ON o.org_id = e.org_id
WHERE o.active_status = TRUE
  AND e.event_id IS NULL;

  -- ===================================================================
-- Lists active organizations with no matching events in the events table.
-- ======================================================================
  SELECT o.org_name
FROM organizations AS o
LEFT JOIN events AS e
    ON o.org_id = e.org_id
WHERE o.active_status = TRUE
  AND e.org_id IS NULL;
-- ==============================================================
-- Which organizations have the most denied reservation requests?
-- ==============================================================
SELECT o.org_name,
       COUNT(*) AS denied_reservations
FROM room_reservations AS rr
JOIN events AS e
    ON rr.event_id = e.event_id
JOIN organizations AS o
    ON e.org_id = o.org_id
WHERE rr.request_status = 'Denied'
GROUP BY o.org_name;
-- =====================================
-- Events without Attendance Records
-- =====================================
SELECT o.org_name,
       e.event_name,
       rr.reservation_date,
       rr.start_time,
       rr.end_time,
       r.room_number
FROM events AS e
LEFT JOIN attendance AS a
       ON e.event_id = a.event_id
JOIN organizations AS o
       ON o.org_id = e.org_id
JOIN room_reservations AS rr
       ON e.event_id = rr.event_id
JOIN rooms AS r
       ON r.room_id = rr.room_id
WHERE a.event_id IS NULL;
-- =====================================
-- Equipment not returned
-- =====================================
SELECT e.equipment_type,
       er.quantity_requested,
       rr.reservation_date,
       o.org_name,
       er.checkout_time,
       er.return_time
FROM equipment AS e
JOIN equipment_reservations AS er
    ON e.equipment_id = er.equipment_id
JOIN room_reservations AS rr
    ON er.reservation_id = rr.reservation_id
JOIN events AS ev
    ON rr.event_id = ev.event_id
JOIN organizations AS o
    ON ev.org_id = o.org_id
WHERE er.checkout_time IS NOT NULL
AND er.return_time IS NULL;