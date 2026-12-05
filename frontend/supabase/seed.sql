-- Sample test data (run after schema.sql)

INSERT INTO organizations VALUES
(1,'Computer Science Club','csclub@university.edu'),
(2,'Robotics Society','robotics@university.edu'),
(3,'Film & Media Guild','film@university.edu'),
(4,'Student Government','sga@university.edu');

INSERT INTO events VALUES
(1,1,'Hackathon 2026','2026-12-10'),
(2,2,'Drone Racing Expo','2026-12-12'),
(3,3,'Winter Film Festival','2026-12-15'),
(4,4,'Town Hall Meeting','2026-12-08'),
(5,1,'AI Workshop','2026-12-18');

INSERT INTO rooms VALUES
(1,'Engineering Hall','101',120),
(2,'Student Union','Ballroom A',300),
(3,'Arts Center','Theater 2',200),
(4,'Library','Room 4B',40);

INSERT INTO room_reservations VALUES
(101,1,1,'2026-12-10 08:00','2026-12-10 20:00'),
(102,2,2,'2026-12-12 10:00','2026-12-12 16:00'),
(103,3,3,'2026-12-15 18:00','2026-12-15 23:00'),
(104,4,2,'2026-12-08 17:00','2026-12-08 19:00'),
(105,5,4,'2026-12-18 13:00','2026-12-18 16:00');

INSERT INTO equipment VALUES
(1,'Projector',12),
(2,'Laptop',25),
(3,'Microphone',15),
(4,'Speaker System',6),
(5,'Camera',8),
(6,'Extension Cord',30),
(7,'VR Headset',4),
(8,'Drone',3);

INSERT INTO equipment_reservations VALUES
(201,101,1,2,'2026-12-10 07:30','2026-12-10 20:30','Approved'),
(202,101,2,10,'2026-12-10 07:30','2026-12-10 20:30','Approved'),
(203,101,6,8,'2026-12-10 07:30','2026-12-10 20:30','Pending'),
(204,102,8,2,'2026-12-12 09:30','2026-12-12 16:30','Approved'),
(205,102,5,3,'2026-12-12 09:30','2026-12-12 16:30','Pending'),
(206,103,1,1,'2026-12-15 17:30','2026-12-15 23:30','Approved'),
(207,103,4,4,'2026-12-15 17:30','2026-12-15 23:30','Pending'),
(208,103,5,6,NULL,NULL,'Denied'),
(209,104,3,4,'2026-12-08 16:30','2026-12-08 19:30','Approved'),
(210,104,4,2,'2026-12-08 16:30','2026-12-08 19:30','Pending'),
(211,105,7,2,'2026-12-18 12:30','2026-12-18 16:30','Pending'),
(212,105,2,5,NULL,NULL,'Denied');

INSERT INTO attendance (attendance_id, event_id, student_id, checked_in_at) VALUES
(1,1,'S1001','2026-12-10 08:05'),
(2,1,'S1002','2026-12-10 08:10'),
(3,2,'S1003','2026-12-12 10:02'),
(4,3,'S1001','2026-12-15 18:15'),
(5,4,'S1004','2026-12-08 17:01');

-- next generated reservation id = 213
SELECT setval('equipment_reservations_id_seq',
              (SELECT MAX(equipment_reservation_id) FROM equipment_reservations));
