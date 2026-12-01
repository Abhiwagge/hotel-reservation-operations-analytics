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
