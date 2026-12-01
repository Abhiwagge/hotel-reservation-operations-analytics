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
