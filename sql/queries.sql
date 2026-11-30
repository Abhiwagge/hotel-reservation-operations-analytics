-- Hotel Reservation Operations Analytics
-- SQL version of the analysis in src/analysis.py
-- Scaffold generated from the Master Resume by the local Job Agent. Run it against your own copy of the dataset to reproduce the charts.

-- 1. Bookings and cancellations per room type
SELECT room_type,
       SUM(booking_status = 'Confirmed')  AS confirmed,
       SUM(booking_status = 'Cancelled')  AS cancelled,
       COUNT(DISTINCT booking_id)        AS total_bookings
FROM   bookings
GROUP  BY room_type
ORDER  BY total_bookings DESC;

-- 2. Data quality checks before load
SELECT COUNT(*) AS total_rows,
       SUM(arrival_date IS NULL)  AS null_arrival,
       SUM(departure_date IS NULL) AS null_departure,
       SUM(departure_date <= arrival_date) AS invalid_nights
FROM   bookings;

-- 3. Monthly occupancy
SELECT DATE_FORMAT(arrival_date, '%Y-%m') AS month,
       COUNT(DISTINCT booking_id)        AS bookings,
       SUM(adults + children)             AS guests
FROM   bookings
WHERE  booking_status = 'Confirmed'
GROUP  BY month
ORDER  BY month;
