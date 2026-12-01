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
