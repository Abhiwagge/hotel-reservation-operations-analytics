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
