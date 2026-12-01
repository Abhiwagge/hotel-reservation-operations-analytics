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
