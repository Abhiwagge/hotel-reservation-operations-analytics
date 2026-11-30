-- =====================================================================
-- StayPoint Hospitality — Hotel Reservation Operations Analytics
-- MySQL Business Analytics Project  |  Author: Abhishek Wagge
-- =====================================================================
-- Dataset: 25 hotels · 350 guests · 600 rooms · 70 staff
--          2,800 bookings · 3,200 stays  |  Period: 2024–2026
-- =====================================================================

-- =====================================================================
-- SPRINT 2 — DATABASE SETUP
-- =====================================================================

CREATE DATABASE IF NOT EXISTS staypoint_hospitality;
USE staypoint_hospitality;

-- Drop in reverse dependency order
DROP TABLE IF EXISTS stays;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS guests;
DROP TABLE IF EXISTS hotels;

-- ── HOTELS ────────────────────────────────────────────────────────────
CREATE TABLE hotels (
    hotel_id     VARCHAR(10)      NOT NULL,
    hotel_name   VARCHAR(100)     NOT NULL,
    city         VARCHAR(50)      NOT NULL,
    star_rating  TINYINT UNSIGNED NOT NULL,
    total_rooms  INT UNSIGNED     NOT NULL,
    opened_date  DATE             NOT NULL,
    PRIMARY KEY (hotel_id),
    CONSTRAINT chk_hotels_star CHECK (star_rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- ── GUESTS ────────────────────────────────────────────────────────────
CREATE TABLE guests (
    guest_id             VARCHAR(10)  NOT NULL,
    guest_name           VARCHAR(100) NOT NULL,
    city                 VARCHAR(50)  NOT NULL,
    guest_type           VARCHAR(20)  NOT NULL,   -- Individual / Corporate
    preferred_room_type  VARCHAR(20)  NOT NULL,
    loyalty_tier         VARCHAR(20)  DEFAULT NULL, -- NULL / Silver / Gold / Platinum
    account_since        DATE         NOT NULL,
    PRIMARY KEY (guest_id),
    CONSTRAINT chk_guests_type CHECK (guest_type IN ('Individual','Corporate'))
) ENGINE=InnoDB;

-- ── STAFF ─────────────────────────────────────────────────────────────
CREATE TABLE staff (
    staff_id    VARCHAR(10)  NOT NULL,
    staff_name  VARCHAR(100) NOT NULL,
    hire_date   DATE         NOT NULL,
    rating      DECIMAL(3,2) NOT NULL,
    department  VARCHAR(30)  NOT NULL,
    is_active   VARCHAR(3)   NOT NULL DEFAULT 'Yes',
    PRIMARY KEY (staff_id),
    CONSTRAINT chk_staff_rating    CHECK (rating BETWEEN 0 AND 5),
    CONSTRAINT chk_staff_is_active CHECK (is_active IN ('Yes','No'))
) ENGINE=InnoDB;

-- ── ROOMS ─────────────────────────────────────────────────────────────
CREATE TABLE rooms (
    room_id          VARCHAR(10)   NOT NULL,
    hotel_id         VARCHAR(10)   NOT NULL,
    room_type        VARCHAR(20)   NOT NULL,   -- Standard / Deluxe / Suite / Executive
    floor_number     INT           NOT NULL,
    max_occupancy    INT UNSIGNED  NOT NULL,
    price_per_night  DECIMAL(10,2) NOT NULL,
    is_active        VARCHAR(3)    NOT NULL DEFAULT 'Yes',
    PRIMARY KEY (room_id),
    CONSTRAINT fk_rooms_hotel    FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id),
    CONSTRAINT chk_rooms_active  CHECK (is_active IN ('Yes','No'))
) ENGINE=InnoDB;
CREATE INDEX idx_rooms_hotel ON rooms(hotel_id);

-- ── BOOKINGS ──────────────────────────────────────────────────────────
CREATE TABLE bookings (
    booking_id           VARCHAR(10)   NOT NULL,
    guest_id             VARCHAR(10)   NOT NULL,
    hotel_id             VARCHAR(10)   NOT NULL,
    booking_date         DATE          NOT NULL,
    room_type_requested  VARCHAR(20)   NOT NULL,
    booking_channel      VARCHAR(30)   NOT NULL,
    nights_booked        INT UNSIGNED  NOT NULL,
    total_amount         DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (booking_id),
    CONSTRAINT fk_bookings_guest FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    CONSTRAINT fk_bookings_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id)
) ENGINE=InnoDB;
CREATE INDEX idx_bookings_guest ON bookings(guest_id);
CREATE INDEX idx_bookings_hotel ON bookings(hotel_id);
CREATE INDEX idx_bookings_date  ON bookings(booking_date);

-- ── STAYS ─────────────────────────────────────────────────────────────
-- Note: check_out_date is nullable in schema (good practice) but every
-- row in this dataset populates it; No-show/Cancelled rows use
-- check_out_date = check_in_date with nights_stayed = 0.
CREATE TABLE stays (
    stay_id           VARCHAR(10)  NOT NULL,
    booking_id        VARCHAR(10)  NOT NULL,
    room_id           VARCHAR(10)  NOT NULL,
    staff_id          VARCHAR(10)  NOT NULL,
    check_in_date     DATE         NOT NULL,
    check_out_date    DATE         DEFAULT NULL,
    status            VARCHAR(20)  NOT NULL,  -- Checked-out / No-show / Cancelled / In-progress
    nights_stayed     INT UNSIGNED NOT NULL DEFAULT 0,
    service_requests  INT UNSIGNED NOT NULL DEFAULT 0,
    stay_duration_hrs INT UNSIGNED NOT NULL DEFAULT 0,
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
-- Use CSVs from the fixed_csv/ folder (LF line endings + ISO dates).
-- guests.csv and bookings.csv originally shipped with CRLF endings and
-- DD-MM-YYYY dates — the fixed versions eliminate both defects.
-- loyalty_tier NULLs are stored as \N (true SQL NULL, not 'None').

LOAD DATA LOCAL INFILE 'fixed_csv/hotels.csv'
INTO TABLE hotels
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'fixed_csv/guests.csv'
INTO TABLE guests
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'fixed_csv/staff.csv'
INTO TABLE staff
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'fixed_csv/rooms.csv'
INTO TABLE rooms
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'fixed_csv/bookings.csv'
INTO TABLE bookings
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'fixed_csv/stays.csv'
INTO TABLE stays
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- ── Post-load verification ────────────────────────────────────────────
SELECT 'hotels'   AS tbl, COUNT(*) AS rows, 25   AS expected FROM hotels
UNION ALL SELECT 'guests',   COUNT(*), 350  FROM guests
UNION ALL SELECT 'rooms',    COUNT(*), 600  FROM rooms
UNION ALL SELECT 'staff',    COUNT(*), 70   FROM staff
UNION ALL SELECT 'bookings', COUNT(*), 2800 FROM bookings
UNION ALL SELECT 'stays',    COUNT(*), 3200 FROM stays;

-- ── Referential integrity spot-check ─────────────────────────────────
SELECT 'orphan_bookings_no_guest' AS check_name,
       COUNT(*) AS orphan_count
FROM bookings b LEFT JOIN guests g ON b.guest_id = g.guest_id
WHERE g.guest_id IS NULL
UNION ALL
SELECT 'orphan_stays_no_booking',
       COUNT(*)
FROM stays s LEFT JOIN bookings b ON s.booking_id = b.booking_id
WHERE b.booking_id IS NULL;
-- Expected: both = 0


-- =====================================================================
-- SPRINT 3 — BASIC ANALYSIS / DATA EXPLORATION
-- =====================================================================

-- 3.1 Total guests
SELECT COUNT(*) AS total_guests FROM guests;                             -- 350

-- 3.2 Total bookings
SELECT COUNT(*) AS total_bookings FROM bookings;                         -- 2,800

-- 3.3 Total stays
SELECT COUNT(*) AS total_stays FROM stays;                               -- 3,200

-- 3.4 Distinct room types
SELECT DISTINCT room_type FROM rooms ORDER BY room_type;
-- Deluxe, Executive, Standard, Suite

-- 3.5 Active staff
SELECT COUNT(*) AS active_staff FROM staff WHERE is_active = 'Yes';     -- 63 of 70

-- 3.6 Distinct booking channels
SELECT DISTINCT booking_channel FROM bookings ORDER BY booking_channel;
-- Mobile App, Phone, Travel Agent, Walk-in, Website

-- 3.7 Total revenue
SELECT CONCAT('₹', FORMAT(SUM(total_amount), 2)) AS total_revenue
FROM bookings;                                                           -- ₹45,823,178.73

-- 3.8 Average nights booked
SELECT ROUND(AVG(nights_booked), 2) AS avg_nights_booked FROM bookings; -- 3.32


-- =====================================================================
-- SPRINT 4 — OBJECTIVE-BASED ANALYSIS
-- =====================================================================

-- ─────────────────────────────────────────────────────────────────────
-- 4.1  BOOKING DEMAND
-- ─────────────────────────────────────────────────────────────────────

-- Q1: Hotels by booking volume and revenue
SELECT h.hotel_name,
       h.city,
       h.star_rating,
       COUNT(*)                       AS num_bookings,
       CONCAT('₹', FORMAT(SUM(b.total_amount), 2)) AS revenue,
       ROUND(SUM(b.total_amount) / COUNT(*), 2)    AS avg_booking_value
FROM bookings b
JOIN hotels h ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name, h.city, h.star_rating
ORDER BY num_bookings DESC
LIMIT 10;

-- Q2: Booking channels — volume, revenue, avg value, avg nights
SELECT booking_channel,
       COUNT(*)                                        AS num_bookings,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM bookings), 1) AS pct_of_total,
       CONCAT('₹', FORMAT(SUM(total_amount), 2))       AS total_revenue,
       ROUND(AVG(total_amount), 2)                     AS avg_booking_value,
       ROUND(AVG(nights_booked), 2)                    AS avg_nights
FROM bookings
GROUP BY booking_channel
ORDER BY num_bookings DESC;

-- Q3: Room type demand breakdown
SELECT room_type_requested,
       COUNT(*)                                        AS num_bookings,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM bookings), 1) AS pct_share,
       ROUND(AVG(total_amount), 2)                     AS avg_booking_value,
       CONCAT('₹', FORMAT(SUM(total_amount), 2))       AS total_revenue
FROM bookings
GROUP BY room_type_requested
ORDER BY num_bookings DESC;

-- Q4: Monthly booking trend
SELECT DATE_FORMAT(booking_date, '%Y-%m') AS booking_month,
       COUNT(*)                           AS num_bookings,
       CONCAT('₹', FORMAT(SUM(total_amount), 2)) AS revenue
FROM bookings
GROUP BY booking_month
ORDER BY booking_month;

-- Q5: Year-over-year booking growth
SELECT YEAR(booking_date)                AS booking_year,
       COUNT(*)                          AS num_bookings,
       CONCAT('₹', FORMAT(SUM(total_amount), 2)) AS revenue,
       ROUND(SUM(total_amount) / COUNT(*), 2)     AS avg_booking_value
FROM bookings
GROUP BY booking_year
ORDER BY booking_year;


-- ─────────────────────────────────────────────────────────────────────
-- 4.2  GUEST BOOKING BEHAVIOUR
-- ─────────────────────────────────────────────────────────────────────

-- Q1: Bookings-per-guest frequency distribution
SELECT booking_count,
       COUNT(*)        AS num_guests,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM guests), 1) AS pct_of_guests
FROM (
    SELECT guest_id, COUNT(*) AS booking_count
    FROM bookings
    GROUP BY guest_id
) t
GROUP BY booking_count
ORDER BY booking_count;

-- Q2: Top 10 guests by total spend
SELECT g.guest_name,
       g.guest_type,
       COALESCE(g.loyalty_tier, 'None') AS loyalty_tier,
       COUNT(b.booking_id)              AS num_bookings,
       CONCAT('₹', FORMAT(SUM(b.total_amount), 2)) AS total_spend,
       ROUND(AVG(b.total_amount), 2)   AS avg_booking_value
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
GROUP BY g.guest_id, g.guest_name, g.guest_type, g.loyalty_tier
ORDER BY SUM(b.total_amount) DESC
LIMIT 10;

-- Q3: Individual vs. Corporate guest comparison
SELECT g.guest_type,
       COUNT(DISTINCT g.guest_id)       AS num_guests,
       COUNT(b.booking_id)              AS num_bookings,
       ROUND(COUNT(b.booking_id) * 1.0 / COUNT(DISTINCT g.guest_id), 1) AS bookings_per_guest,
       ROUND(AVG(b.total_amount), 2)    AS avg_booking_value,
       ROUND(AVG(b.nights_booked), 2)  AS avg_nights,
       CONCAT('₹', FORMAT(SUM(b.total_amount), 2)) AS total_revenue
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY g.guest_type;

-- Q4: Top guest home cities by booking activity
SELECT g.city,
       COUNT(DISTINCT g.guest_id)       AS num_guests,
       COUNT(b.booking_id)              AS num_bookings,
       ROUND(AVG(b.total_amount), 2)    AS avg_booking_value
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY g.city
ORDER BY num_bookings DESC
LIMIT 10;

-- Q5: Loyalty tier vs. booking value
SELECT COALESCE(g.loyalty_tier, 'None') AS loyalty_tier,
       COUNT(DISTINCT g.guest_id)       AS num_guests,
       COUNT(b.booking_id)              AS num_bookings,
       ROUND(AVG(b.total_amount), 2)    AS avg_booking_value,
       CONCAT('₹', FORMAT(SUM(b.total_amount), 2)) AS total_revenue
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY g.loyalty_tier
ORDER BY avg_booking_value DESC;


-- ─────────────────────────────────────────────────────────────────────
-- 4.3  STAY PERFORMANCE
-- ─────────────────────────────────────────────────────────────────────

-- Q1: Overall stay outcome breakdown
SELECT status,
       COUNT(*)                         AS num_stays,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM stays), 2) AS pct_of_stays
FROM stays
GROUP BY status
ORDER BY num_stays DESC;

-- Q2: Hotels with highest cancellation + no-show rate
SELECT h.hotel_name,
       h.city,
       COUNT(*)                         AS total_stays,
       SUM(s.status = 'Checked-out')   AS checked_out,
       SUM(s.status = 'Cancelled')     AS cancelled,
       SUM(s.status = 'No-show')       AS no_show,
       ROUND(100.0 * SUM(s.status IN ('Cancelled','No-show')) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
JOIN hotels h   ON b.hotel_id   = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name, h.city
ORDER BY problem_rate_pct DESC
LIMIT 10;

-- Q3: Stay metrics by outcome status
SELECT status,
       COUNT(*)                               AS n,
       ROUND(AVG(nights_stayed), 2)          AS avg_nights_stayed,
       ROUND(AVG(stay_duration_hrs), 2)      AS avg_duration_hrs,
       ROUND(AVG(service_requests), 2)       AS avg_service_requests
FROM stays
GROUP BY status;

-- Q4: Stay outcomes by booking channel
SELECT b.booking_channel,
       COUNT(*)                              AS total_stays,
       SUM(s.status = 'Checked-out')        AS checked_out,
       SUM(s.status = 'Cancelled')          AS cancelled,
       SUM(s.status = 'No-show')            AS no_show,
       ROUND(100.0 * SUM(s.status IN ('Cancelled','No-show')) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
GROUP BY b.booking_channel
ORDER BY problem_rate_pct DESC;

-- Q5: Monthly stay completion rate trend
SELECT DATE_FORMAT(s.check_in_date, '%Y-%m') AS check_in_month,
       COUNT(*)                              AS total_stays,
       ROUND(100.0 * SUM(s.status = 'Checked-out') / COUNT(*), 2) AS completion_rate_pct
FROM stays s
GROUP BY check_in_month
ORDER BY check_in_month;


-- ─────────────────────────────────────────────────────────────────────
-- 4.4  STAFF & ROOM PERFORMANCE
-- ─────────────────────────────────────────────────────────────────────

-- Q1: Top 10 staff by stays handled
SELECT st.staff_name,
       st.department,
       st.rating,
       st.is_active,
       COUNT(s.stay_id)                AS stays_handled,
       ROUND(100.0 * SUM(s.status = 'Checked-out') / COUNT(*), 1) AS completion_rate_pct
FROM stays s
JOIN staff st ON s.staff_id = st.staff_id
GROUP BY st.staff_id, st.staff_name, st.department, st.rating, st.is_active
ORDER BY stays_handled DESC
LIMIT 10;

-- Q2: Department-level performance
SELECT st.department,
       COUNT(*)                        AS stays_handled,
       ROUND(AVG(st.rating), 2)        AS avg_staff_rating,
       ROUND(100.0 * SUM(s.status = 'Checked-out') / COUNT(*), 2) AS completion_rate_pct,
       ROUND(AVG(s.stay_duration_hrs), 2) AS avg_duration_hrs
FROM stays s
JOIN staff st ON s.staff_id = st.staff_id
GROUP BY st.department
ORDER BY completion_rate_pct DESC;

-- Q3: Staff rating band vs. completion rate
SELECT CASE
         WHEN st.rating >= 4.5 THEN '★★★ 4.5–5.0'
         WHEN st.rating >= 4.0 THEN '★★  4.0–4.49'
         WHEN st.rating >= 3.5 THEN '★   3.5–3.99'
         ELSE                       '    below 3.5'
       END                          AS rating_band,
       COUNT(*)                     AS stays_handled,
       ROUND(100.0 * SUM(s.status = 'Checked-out') / COUNT(*), 2) AS completion_rate_pct
FROM stays s
JOIN staff st ON s.staff_id = st.staff_id
GROUP BY rating_band
ORDER BY rating_band DESC;

-- Q4: Room type — usage, nights, service load, price
SELECT r.room_type,
       COUNT(s.stay_id)              AS stays,
       ROUND(AVG(s.nights_stayed), 2)       AS avg_nights,
       ROUND(AVG(s.service_requests), 2)    AS avg_service_requests,
       ROUND(AVG(r.price_per_night), 2)     AS avg_price_per_night,
       ROUND(AVG(r.price_per_night) * AVG(s.nights_stayed), 2) AS estimated_avg_stay_revenue
FROM stays s
JOIN rooms r ON s.room_id = r.room_id
GROUP BY r.room_type
ORDER BY stays DESC;

-- Q5: Room capacity vs. service requests (completed stays only)
SELECT r.max_occupancy,
       COUNT(*)                      AS completed_stays,
       ROUND(AVG(s.service_requests), 2)  AS avg_service_requests
FROM stays s
JOIN rooms r ON s.room_id = r.room_id
WHERE s.status = 'Checked-out'
GROUP BY r.max_occupancy
ORDER BY r.max_occupancy;

-- Q6: Room utilisation — are all rooms being used?
SELECT r.room_type,
       COUNT(DISTINCT r.room_id)     AS total_rooms,
       COUNT(DISTINCT s.room_id)     AS rooms_used,
       ROUND(100.0 * COUNT(DISTINCT s.room_id) / COUNT(DISTINCT r.room_id), 1) AS utilisation_pct
FROM rooms r
LEFT JOIN stays s ON r.room_id = s.room_id
GROUP BY r.room_type;


-- ─────────────────────────────────────────────────────────────────────
-- 4.5  BOOKING & STAY PROBLEMS
-- ─────────────────────────────────────────────────────────────────────

-- Q1: Bookings with zero stay records
SELECT COUNT(*)                           AS bookings_without_stay,
       (SELECT COUNT(*) FROM bookings)    AS total_bookings,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM bookings), 2) AS pct
FROM bookings b
LEFT JOIN stays s ON b.booking_id = s.booking_id
WHERE s.stay_id IS NULL;

-- Q2: Problem rate by room type requested
SELECT b.room_type_requested,
       COUNT(*)                           AS total_stays,
       ROUND(100.0 * SUM(s.status IN ('Cancelled','No-show')) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
GROUP BY b.room_type_requested
ORDER BY problem_rate_pct DESC;

-- Q3: Service request volume vs. stay duration
SELECT CASE
         WHEN service_requests = 0  THEN '0 requests'
         WHEN service_requests <= 2 THEN '1–2 requests'
         ELSE                            '3+ requests'
       END                              AS service_band,
       COUNT(*)                         AS n,
       ROUND(AVG(stay_duration_hrs), 2) AS avg_duration_hrs
FROM stays
WHERE status = 'Checked-out'
GROUP BY service_band
ORDER BY service_band;

-- Q4: Hotels with highest raw problem count AND rate
SELECT h.hotel_name,
       h.city,
       h.star_rating,
       COUNT(*)                         AS total_stays,
       SUM(s.status IN ('Cancelled','No-show'))  AS problem_stays,
       ROUND(100.0 * SUM(s.status IN ('Cancelled','No-show')) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
JOIN hotels h   ON b.hotel_id   = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name, h.city, h.star_rating
ORDER BY problem_stays DESC
LIMIT 10;

-- Q5: Star rating vs. problem rate
SELECT h.star_rating,
       COUNT(*)                         AS total_stays,
       ROUND(100.0 * SUM(s.status IN ('Cancelled','No-show')) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
JOIN hotels h   ON b.hotel_id   = h.hotel_id
GROUP BY h.star_rating
ORDER BY h.star_rating;

-- Q6: Booking lead time vs. problem rate  ← STRONGEST FINDING
SELECT CASE
         WHEN DATEDIFF(s.check_in_date, b.booking_date) <= 7  THEN '0–7 days (last-minute)'
         WHEN DATEDIFF(s.check_in_date, b.booking_date) <= 30 THEN '8–30 days'
         ELSE '30+ days'
       END                              AS lead_time_band,
       COUNT(*)                         AS n,
       ROUND(100.0 * SUM(s.status IN ('Cancelled','No-show')) / COUNT(*), 2) AS problem_rate_pct
FROM stays s
JOIN bookings b ON s.booking_id = b.booking_id
GROUP BY lead_time_band
ORDER BY problem_rate_pct DESC;


-- =====================================================================
-- SPRINT 5 — ADVANCED ANALYSIS  (Window Functions + CTEs)
-- =====================================================================

-- ─────────────────────────────────────────────────────────────────────
-- A1: Revenue Ranking — RANK each hotel by monthly revenue
-- ─────────────────────────────────────────────────────────────────────
WITH monthly_hotel_revenue AS (
    SELECT h.hotel_name,
           DATE_FORMAT(b.booking_date, '%Y-%m') AS month,
           SUM(b.total_amount)                  AS revenue
    FROM bookings b
    JOIN hotels h ON b.hotel_id = h.hotel_id
    GROUP BY h.hotel_id, h.hotel_name, month
)
SELECT hotel_name,
       month,
       ROUND(revenue, 2)                              AS revenue,
       RANK() OVER (PARTITION BY month ORDER BY revenue DESC) AS monthly_rank
FROM monthly_hotel_revenue
ORDER BY month, monthly_rank
LIMIT 30;

-- ─────────────────────────────────────────────────────────────────────
-- A2: Cumulative Revenue Over Time  (running total)
-- ─────────────────────────────────────────────────────────────────────
SELECT DATE_FORMAT(booking_date, '%Y-%m')           AS month,
       ROUND(SUM(total_amount), 2)                  AS monthly_revenue,
       ROUND(SUM(SUM(total_amount)) OVER (
                 ORDER BY DATE_FORMAT(booking_date, '%Y-%m')
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
             ), 2)                                  AS cumulative_revenue
FROM bookings
GROUP BY month
ORDER BY month;

-- ─────────────────────────────────────────────────────────────────────
-- A3: Guest Lifetime Value (LTV) Segmentation
-- ─────────────────────────────────────────────────────────────────────
WITH guest_ltv AS (
    SELECT g.guest_id,
           g.guest_name,
           g.guest_type,
           COALESCE(g.loyalty_tier, 'None')   AS loyalty_tier,
           COUNT(b.booking_id)                AS total_bookings,
           ROUND(SUM(b.total_amount), 2)      AS lifetime_value
    FROM guests g
    JOIN bookings b ON g.guest_id = b.guest_id
    GROUP BY g.guest_id, g.guest_name, g.guest_type, g.loyalty_tier
)
SELECT guest_name,
       guest_type,
       loyalty_tier,
       total_bookings,
       lifetime_value,
       NTILE(4) OVER (ORDER BY lifetime_value DESC) AS ltv_quartile,
       CASE NTILE(4) OVER (ORDER BY lifetime_value DESC)
           WHEN 1 THEN 'Platinum Guest (Top 25%)'
           WHEN 2 THEN 'Gold Guest'
           WHEN 3 THEN 'Silver Guest'
           ELSE        'Standard Guest'
       END                                           AS ltv_segment
FROM guest_ltv
ORDER BY lifetime_value DESC
LIMIT 20;

-- ─────────────────────────────────────────────────────────────────────
-- A4: Repeat vs. One-Time Guest Analysis
-- ─────────────────────────────────────────────────────────────────────
WITH guest_booking_counts AS (
    SELECT guest_id, COUNT(*) AS total_bookings
    FROM bookings
    GROUP BY guest_id
)
SELECT CASE WHEN total_bookings = 1 THEN 'One-time'
            WHEN total_bookings <= 5 THEN 'Occasional (2–5)'
            WHEN total_bookings <= 10 THEN 'Regular (6–10)'
            ELSE 'Loyal (11+)'
       END                                   AS guest_segment,
       COUNT(*)                              AS num_guests,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM guests), 1) AS pct_of_guests,
       ROUND(AVG(total_bookings), 1)         AS avg_bookings
FROM guest_booking_counts
GROUP BY guest_segment
ORDER BY avg_bookings DESC;

-- ─────────────────────────────────────────────────────────────────────
-- A5: Room Revenue Efficiency — revenue per available room (RevPAR proxy)
-- ─────────────────────────────────────────────────────────────────────
WITH room_revenue AS (
    SELECT r.hotel_id,
           r.room_type,
           COUNT(DISTINCT r.room_id)         AS total_rooms,
           COUNT(s.stay_id)                  AS total_stays,
           SUM(b.total_amount)               AS total_revenue
    FROM rooms r
    LEFT JOIN stays    s ON r.room_id    = s.room_id
    LEFT JOIN bookings b ON s.booking_id = b.booking_id AND s.status = 'Checked-out'
    GROUP BY r.hotel_id, r.room_type
)
SELECT h.hotel_name,
       rr.room_type,
       rr.total_rooms,
       rr.total_stays,
       ROUND(rr.total_revenue, 2)            AS total_revenue,
       ROUND(rr.total_revenue / NULLIF(rr.total_rooms, 0), 2) AS revenue_per_room
FROM room_revenue rr
JOIN hotels h ON rr.hotel_id = h.hotel_id
ORDER BY revenue_per_room DESC
LIMIT 15;

-- ─────────────────────────────────────────────────────────────────────
-- A6: Staff Efficiency Score  (stays per active staff × completion rate)
-- ─────────────────────────────────────────────────────────────────────
WITH staff_stats AS (
    SELECT st.staff_id,
           st.staff_name,
           st.department,
           st.rating,
           COUNT(s.stay_id)                                     AS stays_handled,
           ROUND(100.0 * SUM(s.status = 'Checked-out') / COUNT(*), 2) AS completion_pct
    FROM staff st
    JOIN stays s ON st.staff_id = s.staff_id
    WHERE st.is_active = 'Yes'
    GROUP BY st.staff_id, st.staff_name, st.department, st.rating
)
SELECT staff_name,
       department,
       rating,
       stays_handled,
       completion_pct,
       ROUND((stays_handled * completion_pct / 100) * rating, 2) AS efficiency_score
FROM staff_stats
ORDER BY efficiency_score DESC
LIMIT 10;

-- ─────────────────────────────────────────────────────────────────────
-- A7: Month-over-Month Booking Growth Rate
-- ─────────────────────────────────────────────────────────────────────
WITH monthly AS (
    SELECT DATE_FORMAT(booking_date, '%Y-%m') AS month,
           COUNT(*)                           AS bookings,
           SUM(total_amount)                  AS revenue
    FROM bookings
    GROUP BY month
)
SELECT month,
       bookings,
       ROUND(revenue, 2) AS revenue,
       LAG(bookings) OVER (ORDER BY month)  AS prev_month_bookings,
       ROUND(100.0 * (bookings - LAG(bookings) OVER (ORDER BY month))
             / NULLIF(LAG(bookings) OVER (ORDER BY month), 0), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- ─────────────────────────────────────────────────────────────────────
-- A8: Overbooking Risk Alert — bookings with no stay record by hotel
-- ─────────────────────────────────────────────────────────────────────
SELECT h.hotel_name,
       h.city,
       COUNT(b.booking_id)                               AS total_bookings,
       SUM(CASE WHEN s.stay_id IS NULL THEN 1 ELSE 0 END) AS ghost_bookings,
       ROUND(100.0 * SUM(CASE WHEN s.stay_id IS NULL THEN 1 ELSE 0 END)
             / COUNT(b.booking_id), 2)                   AS ghost_pct
FROM bookings b
JOIN hotels h    ON b.hotel_id    = h.hotel_id
LEFT JOIN stays s ON b.booking_id = s.booking_id
GROUP BY h.hotel_id, h.hotel_name, h.city
HAVING ghost_pct > 0
ORDER BY ghost_bookings DESC;

-- =====================================================================
-- END OF SCRIPT
-- =====================================================================
