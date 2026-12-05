#List Pending Events
SELECT DISTINCT
       e.event_id,
       e.event_name,
       e.event_status,
       rr.request_status
FROM events AS e
JOIN room_reservations AS rr
     ON e.event_id = rr.event_id
WHERE rr.request_status = 'Pending'
ORDER BY e.event_name ASC;
#####################################################################################################
#Display approved events by descending date
#Approved is stored in room_reservations.request_status, join events and sort by reservation_date descending:
SELECT
       e.event_id,
       e.event_name,
       rr.reservation_date,
       rr.start_time,
       rr.end_time,
       rr.request_status
FROM events AS e
JOIN room_reservations AS rr
     ON e.event_id = rr.event_id
WHERE rr.request_status = 'Approved'
ORDER BY rr.reservation_date DESC,
         e.event_name ASC;
#####################################################################################################
#List denied requests having start time in morning
SELECT
       rr.reservation_id,
       e.event_name,
       rr.reservation_date,
       rr.start_time,
       rr.end_time,
       rr.request_status
FROM room_reservations AS rr
JOIN events AS e
     ON rr.event_id = e.event_id
WHERE rr.request_status = 'Denied'
  AND rr.start_time >= TIME '09:00:00'
ORDER BY rr.reservation_date;
#####################################################################################################
#List completed events order by descending attendance
SELECT
       e.event_id,
       e.event_name,
       e.event_status,
       a.attendance_count
FROM events AS e
JOIN attendance AS a
     ON e.event_id = a.event_id
WHERE e.event_status = 'Completed'
ORDER BY a.attendance_count DESC;
#####################################################################################################
#List equipment that was checked out but has not been returned
SELECT
       er.equipment_reservation_id,
       e.event_name,
       eq.equipment_type,
       er.quantity_requested,
       er.checkout_time,
       er.return_time
FROM equipment_reservations AS er
JOIN equipment AS eq
     ON er.equipment_id = eq.equipment_id
JOIN room_reservations AS rr
     ON er.reservation_id = rr.reservation_id
JOIN events AS e
     ON rr.event_id = e.event_id
WHERE er.checkout_time IS NOT NULL
  AND er.return_time IS NULL
ORDER BY er.checkout_time;
#####################################################################################################
#List organizations that have no events scheduled
SELECT
       o.org_id,
       o.org_name
FROM organizations AS o
WHERE NOT EXISTS (
    SELECT 1
    FROM events AS e
    JOIN room_reservations AS rr
         ON e.event_id = rr.event_id
    WHERE e.org_id = o.org_id
      AND rr.request_status IN ('Pending', 'Denied')
)
ORDER BY o.org_name;
#####################################################################################################
#List organizations that have no events scheduled
#finds requests associated with organizations whose active_status is FALSE.
SELECT
       o.org_name,
       e.event_name,
       rr.reservation_id,
       rr.reservation_date,
       rr.request_status
FROM organizations AS o
JOIN events AS e
     ON o.org_id = e.org_id
JOIN room_reservations AS rr
     ON e.event_id = rr.event_id
WHERE o.active_status = FALSE
ORDER BY o.org_name,
         rr.reservation_date;
#####################################################################################################
#List reservation requests involving inactive organizations
SELECT
       o.org_name,
       e.event_name,
       rr.reservation_id,
       rr.reservation_date,
       rr.request_status
FROM organizations AS o
JOIN events AS e
     ON o.org_id = e.org_id
JOIN room_reservations AS rr
     ON e.event_id = rr.event_id
WHERE o.active_status = FALSE
ORDER BY o.org_name,
         rr.reservation_date;
#####################################################################################################
#Approved room reservations for the month of March showing the room, organization, event, date and times
SELECT
       r.room_number,
       r.building,
       o.org_name,
       e.event_name,
       rr.reservation_date,
       rr.start_time,
       rr.end_time
FROM room_reservations AS rr
JOIN rooms AS r
     ON rr.room_id = r.room_id
JOIN events AS e
     ON rr.event_id = e.event_id
JOIN organizations AS o
     ON e.org_id = o.org_id
WHERE rr.request_status = 'Approved'
  AND rr.reservation_date >= DATE '2026-03-01'
  AND rr.reservation_date < DATE '2026-04-01'
ORDER BY rr.reservation_date,
         rr.start_time;
####################################################################################################
#total quantity requested for each equipment item, using only approved requests:
SELECT
       er.equipment_id,
       eq.equipment_type,
       SUM(er.quantity_requested) AS total_quantity_requested
FROM equipment_reservations AS er
JOIN equipment AS eq
     ON er.equipment_id = eq.equipment_id
WHERE er.request_status = 'Approved'
GROUP BY
       er.equipment_id,
       eq.equipment_type
HAVING SUM(er.quantity_requested) > 10
ORDER BY total_quantity_requested DESC;
#####################################################################################################
A CTE that summarizes coordinator activity by reservation date and request status:
WITH request_activity AS (
    SELECT
           reservation_date,
           request_status
    FROM room_reservations
)
SELECT
       reservation_date,
       COUNT(*) FILTER (
           WHERE request_status = 'Approved'
       ) AS approved_requests,
       COUNT(*) FILTER (
           WHERE request_status = 'Denied'
       ) AS denied_requests,
       COUNT(*) FILTER (
           WHERE request_status = 'Pending'
       ) AS pending_requests,
       COUNT(*) AS total_requests
FROM request_activity
GROUP BY reservation_date
ORDER BY reservation_date;
