-- =====================================
-- ORGANIZATIONS (10 rows)
-- =====================================

INSERT INTO organizations VALUES
(1,'Computer Science Club',TRUE),
(2,'Data Science Society',TRUE),
(3,'Cybersecurity Association',TRUE),
(4,'Engineering Council',TRUE),
(5,'Robotics Team',TRUE),
(6,'Business Leaders',TRUE),
(7,'Math Society',FALSE),
(8,'Gaming Club',TRUE),
(9,'Photography Club',FALSE),
(10,'Environmental Club',TRUE);

-- =====================================
-- ROOMS (10 rows)
-- =====================================

INSERT INTO rooms VALUES
(1,'JB-101','Jack Brown Hall'),
(2,'JB-102','Jack Brown Hall'),
(3,'JB-201','Jack Brown Hall'),
(4,'PL-150','Pfau Library'),
(5,'PL-220','Pfau Library'),
(6,'CG-101','College of Education'),
(7,'CG-102','College of Education'),
(8,'SCI-300','Science Building'),
(9,'SCI-301','Science Building'),
(10,'UN-500','Student Union');

-- =====================================
-- EQUIPMENT (8 rows)
-- =====================================

INSERT INTO equipment VALUES
(1,'Projector',12),
(2,'Laptop',25),
(3,'Microphone',15),
(4,'Speaker System',6),
(5,'Camera',8),
(6,'Extension Cord',30),
(7,'VR Headset',4),
(8,'Drone',3);

-- =====================================
-- EVENTS (12 rows)
-- =====================================

INSERT INTO events VALUES
(1,1,'Python Workshop',50,'Completed'),
(2,2,'Data Analytics Seminar',80,'Completed'),
(3,3,'Cyber Awareness Night',60,'Completed'),
(4,4,'Engineering Expo',200,'Completed'),
(5,5,'Robotics Competition',150,'Scheduled'),
(6,8,'Gaming Tournament',120,'Completed'),
(7,10,'Earth Day Cleanup',70,'Completed'),
(8,1,'AI Career Panel',90,'Scheduled'),
(9,6,'Leadership Summit',100,'Completed'),
(10,7,'Math Olympiad Prep',40,'Cancelled'),
(11,3,'CTF Competition',75,'Scheduled'),
(12,9,'Photography Walk',25,'Completed');

-- =====================================
-- ROOM RESERVATIONS (15 rows)
-- =====================================

INSERT INTO room_reservations VALUES
(1,1,1,'2026-03-01','10:00','12:00','Approved'),
(2,2,2,'2026-03-05','14:00','16:00','Approved'),
(3,3,3,'2026-03-10','17:00','19:00','Approved'),
(4,4,10,'2026-04-01','09:00','17:00','Approved'),
(5,5,8,'2026-05-15','08:00','18:00','Pending'),
(6,6,10,'2026-04-15','18:00','22:00','Approved'),
(7,7,4,'2026-04-22','09:00','13:00','Approved'),
(8,8,5,'2026-05-01','15:00','17:00','Pending'),
(9,9,6,'2026-03-20','12:00','16:00','Approved'),
(10,10,7,'2026-02-15','10:00','12:00','Denied'),
(11,11,1,'2026-05-20','16:00','20:00','Pending'),
(12,12,9,'2026-03-28','08:00','11:00','Approved'),
(13,1,2,'2026-03-15','13:00','15:00','Approved'),
(14,2,3,'2026-03-18','09:00','11:00','Denied'),
(15,4,8,'2026-04-10','18:00','20:00','Approved');

-- =====================================
-- EQUIPMENT RESERVATIONS (20 rows)
-- =====================================

INSERT INTO equipment_reservations VALUES
(1,1,1,1,'2026-03-01 09:45:00','2026-03-01 12:15:00','Approved'),
(2,1,2,5,'2026-03-01 09:50:00','2026-03-01 12:10:00','Approved'),
(3,2,1,1,'2026-03-05 13:45:00','2026-03-05 16:20:00','Approved'),
(4,2,3,2,'2026-03-05 13:50:00','2026-03-05 16:10:00','Approved'),
(5,3,1,1,'2026-03-10 16:40:00',NULL,'Approved'),
(6,3,4,1,'2026-03-10 16:45:00',NULL,'Approved'),
(7,4,1,2,'2026-04-01 08:00:00','2026-04-01 17:15:00','Approved'),
(8,4,3,4,'2026-04-01 08:15:00','2026-04-01 17:30:00','Approved'),
(9,4,6,8,'2026-04-01 08:20:00','2026-04-01 17:00:00','Approved'),
(10,5,7,2,NULL,NULL,'Pending'),
(11,6,4,2,'2026-04-15 17:30:00','2026-04-15 22:15:00','Approved'),
(12,6,3,3,'2026-04-15 17:35:00','2026-04-15 22:00:00','Approved'),
(13,7,6,5,'2026-04-22 08:30:00','2026-04-22 13:10:00','Approved'),
(14,8,2,10,NULL,NULL,'Pending'),
(15,9,1,1,'2026-03-20 11:45:00','2026-03-20 16:05:00','Approved'),
(16,10,5,2,NULL,NULL,'Denied'),
(17,11,7,1,NULL,NULL,'Pending'),
(18,12,5,2,'2026-03-28 07:45:00','2026-03-28 11:20:00','Approved'),
(19,13,2,3,'2026-03-15 12:45:00','2026-03-15 15:05:00','Approved'),
(20,15,4,1,'2026-04-10 17:45:00','2026-04-10 20:15:00','Approved');

-- =====================================
-- ATTENDANCE (10 rows)
-- =====================================

INSERT INTO attendance VALUES
(1,1,45),
(2,2,78),
(3,3,52),
(4,4,215),
(5,6,110),
(6,7,65),
(7,9,88),
(8,10,0),
(9,12,22);