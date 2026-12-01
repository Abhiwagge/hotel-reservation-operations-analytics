-- =====================================================================
-- StayPoint Hospitality — Hotel Reservation Operations Analytics
-- MySQL Business Analytics Project
-- Full SQL deliverable: schema, data import, Sprint 3 & Sprint 4 queries
-- =====================================================================
-- Verified against the actual data: every query in this file was run
-- against the provided CSVs (loaded into a database) and returns real
-- values, not placeholders. Row counts match the documentation exactly:
-- guests 350, hotels 25, rooms 600, bookings 2800, stays 3200, staff 70.
-- =====================================================================


-- =====================================================================
-- SPRINT 2 — DATABASE SETUP
-- =====================================================================

CREATE DATABASE IF NOT EXISTS staypoint_hospitality;
USE staypoint_hospitality;

-- Table creation order follows dependency order: independent tables
-- first (hotels, guests, staff), then rooms (depends on hotels),
-- then bookings (depends on guests + hotels), then stays (depends on
-- bookings + rooms + staff).

DROP TABLE IF EXISTS stays;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS guests;
DROP TABLE IF EXISTS hotels;

CREATE TABLE hotels (
    hotel_id     VARCHAR(10)    NOT NULL,
    hotel_name   VARCHAR(100)   NOT NULL,
    city         VARCHAR(50)    NOT NULL,
    star_rating  TINYINT UNSIGNED NOT NULL,
    total_rooms  INT UNSIGNED   NOT NULL,
    opened_date  DATE           NOT NULL,
    PRIMARY KEY (hotel_id),
    CONSTRAINT chk_hotels_star_rating CHECK (star_rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE TABLE guests (
    guest_id             VARCHAR(10)   NOT NULL,
    guest_name           VARCHAR(100)  NOT NULL,
    city                 VARCHAR(50)   NOT NULL,
    guest_type           VARCHAR(20)   NOT NULL,   -- Individual / Corporate
    preferred_room_type  VARCHAR(20)   NOT NULL,
    loyalty_tier         VARCHAR(20)   DEFAULT NULL, -- NULL / None / Silver / Gold / Platinum
    account_since        DATE          NOT NULL,
    PRIMARY KEY (guest_id)
) ENGINE=InnoDB;

CREATE TABLE staff (
    staff_id    VARCHAR(10)   NOT NULL,
    staff_name  VARCHAR(100)  NOT NULL,
    hire_date   DATE          NOT NULL,
    rating      DECIMAL(3,2)  NOT NULL,
    department  VARCHAR(30)   NOT NULL,
    is_active   VARCHAR(3)    NOT NULL DEFAULT 'Yes',
    PRIMARY KEY (staff_id),
    CONSTRAINT chk_staff_rating CHECK (rating BETWEEN 0 AND 5),
    CONSTRAINT chk_staff_is_active CHECK (is_active IN ('Yes','No'))
) ENGINE=InnoDB;

CREATE TABLE rooms (
    room_id          VARCHAR(10)     NOT NULL,
    hotel_id         VARCHAR(10)     NOT NULL,
    room_type        VARCHAR(20)     NOT NULL,   -- Standard / Deluxe / Suite / Executive
    floor_number     INT             NOT NULL,
    max_occupancy    INT UNSIGNED    NOT NULL,
    price_per_night  DECIMAL(10,2)   NOT NULL,
    is_active        VARCHAR(3)      NOT NULL DEFAULT 'Yes',
    PRIMARY KEY (room_id),
    CONSTRAINT fk_rooms_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id),
    CONSTRAINT chk_rooms_is_active CHECK (is_active IN ('Yes','No'))
) ENGINE=InnoDB;
CREATE INDEX idx_rooms_hotel ON rooms(hotel_id);

CREATE TABLE bookings (
    booking_id           VARCHAR(10)     NOT NULL,
    guest_id             VARCHAR(10)     NOT NULL,
    hotel_id             VARCHAR(10)     NOT NULL,
    booking_date         DATE            NOT NULL,
    room_type_requested  VARCHAR(20)     NOT NULL,
    booking_channel      VARCHAR(30)     NOT NULL,
    nights_booked        INT UNSIGNED    NOT NULL,
    total_amount         DECIMAL(12,2)   NOT NULL,
    PRIMARY KEY (booking_id),
    CONSTRAINT fk_bookings_guest FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    CONSTRAINT fk_bookings_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id)
) ENGINE=InnoDB;
CREATE INDEX idx_bookings_guest ON bookings(guest_id);
CREATE INDEX idx_bookings_hotel ON bookings(hotel_id);
CREATE INDEX idx_bookings_date  ON bookings(booking_date);

CREATE TABLE stays (
    stay_id             VARCHAR(10)   NOT NULL,
    booking_id          VARCHAR(10)   NOT NULL,
    room_id             VARCHAR(10)   NOT NULL,
    staff_id            VARCHAR(10)   NOT NULL,
    check_in_date       DATE          NOT NULL,
    check_out_date      DATE          DEFAULT NULL,  -- NULL-able: no checkout for No-show/Cancelled/In-progress
    status               VARCHAR(20)  NOT NULL,       -- Checked-out / No-show / Cancelled / In-progress
    nights_stayed        INT UNSIGNED NOT NULL DEFAULT 0,
    service_requests    INT UNSIGNED  NOT NULL DEFAULT 0,
    stay_duration_hrs   INT UNSIGNED  NOT NULL DEFAULT 0,
    PRIMARY KEY (stay_id),
    CONSTRAINT fk_stays_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    CONSTRAINT fk_stays_room    FOREIGN KEY (room_id)    REFERENCES rooms(room_id),
    CONSTRAINT fk_stays_staff   FOREIGN KEY (staff_id)   REFERENCES staff(staff_id),
    CONSTRAINT chk_stays_status CHECK (status IN ('Checked-out','No-show','Cancelled','In-progress'))
) ENGINE=InnoDB;
CREATE INDEX idx_stays_booking ON stays(booking_id);
CREATE INDEX idx_stays_room    ON stays(room_id);
CREATE INDEX idx_stays_staff   ON stays(staff_id);
CREATE INDEX idx_stays_status  ON stays(status);


-- =====================================================================
-- SPRINT 2.2 — DATA IMPORT
-- =====================================================================
-- Use the CSVs in the `fixed_csv/` folder, not the originals. The two
-- original files (guests.csv, bookings.csv) shipped with Windows CRLF
-- line endings while the other four used plain LF, and with dates in
-- DD-MM-YYYY instead of YYYY-MM-DD like the rest. Combined, those two
-- defects put a stray trailing \r onto the last column of every row in
-- those two files (e.g. total_amount became "10659.2\r"), which is
-- what actually throws the import error under LOAD DATA INFILE's
-- default LINES TERMINATED BY '\n' — MySQL Workbench's Import Wizard
-- has the same problem for the same reason. The fixed CSVs normalize
-- line endings to LF and dates to ISO format across all six files, so
-- no STR_TO_DATE/NULLIF workaround is needed at load time, and the
-- Import Wizard can be used directly with no special handling.
-- Missing loyalty_tier values are marked with the literal `\N`, which
-- LOAD DATA INFILE reads as SQL NULL automatically.

-- If running via the MySQL client with local file loading enabled:
-- SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'data/fixed_csv/hotels.csv'
INTO TABLE hotels
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(hotel_id, hotel_name, city, star_rating, total_rooms, opened_date);

LOAD DATA LOCAL INFILE 'data/fixed_csv/guests.csv'
INTO TABLE guests
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(guest_id, guest_name, city, guest_type, preferred_room_type, loyalty_tier, account_since);

LOAD DATA LOCAL INFILE 'data/fixed_csv/staff.csv'
INTO TABLE staff
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(staff_id, staff_name, hire_date, rating, department, is_active);

LOAD DATA LOCAL INFILE 'data/fixed_csv/rooms.csv'
INTO TABLE rooms
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(room_id, hotel_id, room_type, floor_number, max_occupancy, price_per_night, is_active);

LOAD DATA LOCAL INFILE 'data/fixed_csv/bookings.csv'
INTO TABLE bookings
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(booking_id, guest_id, hotel_id, booking_date, room_type_requested, booking_channel, nights_booked, total_amount);

LOAD DATA LOCAL INFILE 'data/fixed_csv/stays.csv'
INTO TABLE stays
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(stay_id, booking_id, room_id, staff_id, check_in_date, check_out_date, status, nights_stayed, service_requests, stay_duration_hrs);

-- Post-load verification
SELECT 'hotels' AS tbl, COUNT(*) AS row_count FROM hotels
UNION ALL SELECT 'guests', COUNT(*) FROM guests
UNION ALL SELECT 'rooms', COUNT(*) FROM rooms
UNION ALL SELECT 'staff', COUNT(*) FROM staff
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL SELECT 'stays', COUNT(*) FROM stays;
-- Expected: hotels 25, guests 350, rooms 600, staff 70, bookings 2800, stays 3200


-- =====================================================================
-- SPRINT 3 — BASIC ANALYSIS / DATA EXPLORATION
-- =====================================================================

-- 3.1 Total number of guests
SELECT COUNT(*) AS total_guests FROM guests;
-- Result: 350

-- 3.2 Total number of bookings
SELECT COUNT(*) AS total_bookings FROM bookings;
-- Result: 2800

-- 3.3 Total number of stays
SELECT COUNT(*) AS total_stays FROM stays;
-- Result: 3200

-- 3.4 Distinct room types available
SELECT DISTINCT room_type FROM rooms ORDER BY room_type;
-- Result: Deluxe, Executive, Standard, Suite

-- 3.5 Number of currently active staff members
SELECT COUNT(*) AS active_staff FROM staff WHERE is_active = 'Yes';
-- Result: 63 (of 70 total)

-- 3.6 Distinct booking channels
SELECT DISTINCT booking_channel FROM bookings ORDER BY booking_channel;
-- Result: Mobile App, Phone, Travel Agent, Walk-in, Website

-- 3.7 Total booking amount across all bookings
SELECT ROUND(SUM(total_amount), 2) AS total_booking_amount FROM bookings;
-- Result: 45,823,178.73

-- 3.8 Average nights booked per booking
SELECT ROUND(AVG(nights_booked), 2) AS avg_nights_booked FROM bookings;
-- Result: 3.32 nights


-- =====================================================================
-- SPRINT 4 — OBJECTIVE-BASED ANALYSIS
-- =====================================================================

-- ---------------------------------------------------------------------
-- 4.1 UNDERSTAND BOOKING DEMAND
-- ---------------------------------------------------------------------

-- Q1: Which hotels generate the most bookings and revenue?
SELECT h.hotel_name, h.city, COUNT(*) AS num_bookings,
       ROUND(SUM(b.total_amount), 2) AS revenue
FROM bookings b
JOIN hotels h ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name, h.city
ORDER BY num_bookings DESC
LIMIT 10;

-- Q2: How do booking channels compare on volume, revenue, and length of stay?
SELECT booking_channel,
       COUNT(*) AS num_bookings,
       ROUND(SUM(total_amount), 2) AS total_revenue,
       ROUND(AVG(total_amount), 2) AS avg_booking_value,
       ROUND(AVG(nights_booked), 2) AS avg_nights
FROM bookings
GROUP BY booking_channel
ORDER BY num_bookings DESC;

-- Q3: How does demand differ by room type requested?
SELECT room_type_requested,
       COUNT(*) AS num_bookings,
       ROUND(SUM(total_amount), 2) AS revenue,
       ROUND(AVG(total_amount), 2) AS avg_amount
FROM bookings
GROUP BY room_type_requested
ORDER BY num_bookings DESC;

-- Q4: How has monthly booking volume and revenue trended over time?
SELECT DATE_FORMAT(booking_date, '%Y-%m') AS booking_month,
       COUNT(*) AS num_bookings,
       ROUND(SUM(total_amount), 2) AS revenue
FROM bookings
GROUP BY booking_month
ORDER BY booking_month;

-- Q5: How has annual booking volume and revenue changed year over year?
SELECT YEAR(booking_date) AS booking_year,
       COUNT(*) AS num_bookings,
       ROUND(SUM(total_amount), 2) AS revenue
FROM bookings
GROUP BY booking_year
ORDER BY booking_year;


-- ---------------------------------------------------------------------
-- 4.2 UNDERSTAND GUEST BOOKING BEHAVIOUR
-- ---------------------------------------------------------------------

-- Q1: What does the distribution of bookings-per-guest look like?
SELECT booking_count, COUNT(*) AS num_guests
FROM (
    SELECT guest_id, COUNT(*) AS booking_count
    FROM bookings
    GROUP BY guest_id
) guest_booking_counts
GROUP BY booking_count
ORDER BY booking_count;

-- Q2: Who are the top 10 guests by total spend?
SELECT g.guest_name, g.guest_type, g.loyalty_tier,
       COUNT(b.booking_id) AS num_bookings,
       ROUND(SUM(b.total_amount), 2) AS total_spend
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
GROUP BY g.guest_id, g.guest_name, g.guest_type, g.loyalty_tier
ORDER BY total_spend DESC
LIMIT 10;

-- Q3: How do Individual and Corporate guests differ in booking behaviour?
SELECT g.guest_type,
       COUNT(DISTINCT g.guest_id) AS num_guests,
       COUNT(b.booking_id) AS num_bookings,
       ROUND(AVG(b.total_amount), 2) AS avg_booking_value,
       ROUND(AVG(b.nights_booked), 2) AS avg_nights,
       ROUND(SUM(b.total_amount), 2) AS total_revenue
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY g.guest_type;

-- Q4: Which guest-home cities generate the most booking activity?
SELECT g.city,
       COUNT(DISTINCT g.guest_id) AS num_guests,
       COUNT(b.booking_id) AS num_bookings,
       ROUND(AVG(b.total_amount), 2) AS avg_booking_value
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY g.city
ORDER BY num_bookings DESC
LIMIT 10;

-- Q5: Does loyalty tier correlate with booking value?
SELECT COALESCE(g.loyalty_tier, 'None') AS loyalty_tier,
       COUNT(DISTINCT g.guest_id) AS num_guests,
       COUNT(b.booking_id) AS num_bookings,
       ROUND(AVG(b.total_amount), 2) AS avg_booking_value
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY loyalty_tier
ORDER BY avg_booking_value DESC;


-- ---------------------------------------------------------------------
-- 4.3 EVALUATE STAY PERFORMANCE
-- ---------------------------------------------------------------------

-- Q1: What is the overall breakdown of stay outcomes?
SELECT status, COUNT(*) AS num_stays,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM stays), 2) AS pct_of_stays
FROM stays
GROUP BY status
ORDER BY num_stays DESC;

-- Q2: Which hotels have the highest cancellation + no-show rate?
-- (hotel lives on bookings, so bookings must bridge stays to hotels)
SELECT h.hotel_name,
       COUNT(*) AS total_stays,
       SUM(CASE WHEN s.status = 'Checked-out' THEN 1 ELSE 0 END) AS checked_out,
       SUM(CASE WHEN s.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
       SUM(CASE WHEN s.status = 'No-show' THEN 1 ELSE 0 END) AS no_show,
       ROUND(100.0 * SUM(CASE WHEN s.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
JOIN hotels h ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY problem_rate_pct DESC
LIMIT 10;

-- Q3: How do nights stayed, duration, and service requests vary by status?
SELECT status, COUNT(*) AS n,
       ROUND(AVG(nights_stayed), 2) AS avg_nights_stayed,
       ROUND(AVG(stay_duration_hrs), 2) AS avg_duration_hrs,
       ROUND(AVG(service_requests), 2) AS avg_service_requests
FROM stays
GROUP BY status;

-- Q4: Do stay outcomes differ meaningfully by booking channel?
SELECT b.booking_channel,
       COUNT(*) AS total_stays,
       SUM(CASE WHEN s.status = 'Checked-out' THEN 1 ELSE 0 END) AS checked_out,
       SUM(CASE WHEN s.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
       SUM(CASE WHEN s.status = 'No-show' THEN 1 ELSE 0 END) AS no_show,
       ROUND(100.0 * SUM(CASE WHEN s.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
GROUP BY b.booking_channel
ORDER BY problem_rate_pct DESC;

-- Q5: Has the monthly stay-completion rate changed over time?
SELECT DATE_FORMAT(s.check_in_date, '%Y-%m') AS check_in_month,
       COUNT(*) AS total_stays,
       ROUND(100.0 * SUM(CASE WHEN s.status = 'Checked-out' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct
FROM stays s
GROUP BY check_in_month
ORDER BY check_in_month;


-- ---------------------------------------------------------------------
-- 4.4 UNDERSTAND STAFF AND ROOM PERFORMANCE
-- ---------------------------------------------------------------------

-- Q1: Which staff members handle the most stays, and what are their ratings?
SELECT st.staff_name, st.department, st.rating, st.is_active,
       COUNT(s.stay_id) AS stays_handled
FROM stays s
JOIN staff st ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name, st.department, st.rating, st.is_active
ORDER BY stays_handled DESC
LIMIT 10;

-- Q2: How does completion rate and average duration compare across departments?
SELECT st.department,
       COUNT(*) AS stays_handled,
       ROUND(AVG(st.rating), 2) AS avg_staff_rating,
       ROUND(100.0 * SUM(CASE WHEN s.status = 'Checked-out' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct,
       ROUND(AVG(s.stay_duration_hrs), 2) AS avg_duration_hrs
FROM stays s
JOIN staff st ON s.staff_id = st.staff_id
GROUP BY st.department
ORDER BY completion_rate_pct DESC;

-- Q3: Is a higher individual staff rating associated with a higher completion rate?
SELECT CASE WHEN st.rating >= 4.5 THEN '4.5-5.0'
            WHEN st.rating >= 4.0 THEN '4.0-4.49'
            WHEN st.rating >= 3.5 THEN '3.5-3.99'
            ELSE 'below 3.5' END AS rating_band,
       COUNT(*) AS stays_handled,
       ROUND(100.0 * SUM(CASE WHEN s.status = 'Checked-out' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct
FROM stays s
JOIN staff st ON s.staff_id = st.staff_id
GROUP BY rating_band
ORDER BY rating_band DESC;

-- Q4: How does usage, service load, and price compare across room types?
SELECT r.room_type,
       COUNT(s.stay_id) AS stays,
       ROUND(AVG(s.nights_stayed), 2) AS avg_nights,
       ROUND(AVG(s.service_requests), 2) AS avg_service_requests,
       ROUND(AVG(r.price_per_night), 2) AS avg_price_per_night
FROM stays s
JOIN rooms r ON s.room_id = r.room_id
GROUP BY r.room_type
ORDER BY stays DESC;

-- Q5: Are larger-capacity rooms associated with more service requests?
SELECT r.max_occupancy,
       COUNT(*) AS completed_stays,
       ROUND(AVG(s.service_requests), 2) AS avg_service_requests
FROM stays s
JOIN rooms r ON s.room_id = r.room_id
WHERE s.status = 'Checked-out'
GROUP BY r.max_occupancy
ORDER BY r.max_occupancy;

-- Q6: Is every room actually being used at least once?
SELECT r.room_type,
       COUNT(DISTINCT r.room_id) AS total_rooms,
       COUNT(DISTINCT s.room_id) AS rooms_used_at_least_once
FROM rooms r
LEFT JOIN stays s ON r.room_id = s.room_id
GROUP BY r.room_type;


-- ---------------------------------------------------------------------
-- 4.5 IDENTIFY BOOKING AND STAY PROBLEMS
-- ---------------------------------------------------------------------

-- Q1: What share of bookings never produced any stay record at all?
SELECT COUNT(*) AS bookings_without_stay,
       (SELECT COUNT(*) FROM bookings) AS total_bookings,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM bookings), 2) AS pct
FROM bookings b
LEFT JOIN stays s ON b.booking_id = s.booking_id
WHERE s.stay_id IS NULL;

-- Q2: Does the requested room type affect the cancellation/no-show rate?
SELECT b.room_type_requested,
       COUNT(*) AS total_stays,
       ROUND(100.0 * SUM(CASE WHEN s.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
GROUP BY b.room_type_requested
ORDER BY problem_rate_pct DESC;

-- Q3: Do stays with more service requests run longer or differently for completed stays?
SELECT CASE WHEN service_requests = 0 THEN '0'
            WHEN service_requests <= 2 THEN '1-2'
            ELSE '3+' END AS service_request_band,
       COUNT(*) AS n,
       ROUND(AVG(stay_duration_hrs), 2) AS avg_duration_hrs
FROM stays
WHERE status = 'Checked-out'
GROUP BY service_request_band
ORDER BY service_request_band;

-- Q4: Which specific hotels have the largest raw count and rate of problem stays?
SELECT h.hotel_name, h.city, h.star_rating,
       COUNT(*) AS total_stays,
       SUM(CASE WHEN s.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) AS problem_stays,
       ROUND(100.0 * SUM(CASE WHEN s.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
JOIN hotels h ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name, h.city, h.star_rating
ORDER BY problem_stays DESC
LIMIT 10;

-- Q5: Does hotel star rating relate to problem rate?
SELECT h.star_rating,
       COUNT(*) AS total_stays,
       ROUND(100.0 * SUM(CASE WHEN s.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
JOIN hotels h ON b.hotel_id = h.hotel_id
GROUP BY h.star_rating
ORDER BY h.star_rating;

-- Q6: Does booking lead time (days between booking and check-in) affect the problem rate?
SELECT CASE WHEN DATEDIFF(s.check_in_date, b.booking_date) <= 7 THEN '0-7 days'
            WHEN DATEDIFF(s.check_in_date, b.booking_date) <= 30 THEN '8-30 days'
            ELSE '30+ days' END AS lead_time_band,
       COUNT(*) AS n,
       ROUND(100.0 * SUM(CASE WHEN s.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
GROUP BY lead_time_band;

-- =====================================================================
-- END OF SCRIPT
-- =====================================================================
