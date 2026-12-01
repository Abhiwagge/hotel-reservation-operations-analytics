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
