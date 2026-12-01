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
