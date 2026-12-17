-- Uber Supply-Demand Gap Analysis (SQLite)
-- Import the cleaned CSV exported from the Excel workbook as table uber_requests.
-- Expected columns: request_id, pickup_point, driver_id, status, request_timestamp,
-- drop_timestamp, request_date, request_hour, request_day, request_weekday, time_slot,
-- trip_duration_minutes. Timestamp format: ISO 8601.

-- 1. Overall request outcome distribution
SELECT status, COUNT(*) AS requests,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM uber_requests), 2) AS pct_of_requests
FROM uber_requests GROUP BY status ORDER BY requests DESC;

-- 2. Request volume and outcomes by time slot
SELECT time_slot, COUNT(*) AS total_requests,
       SUM(status = 'Trip Completed') AS completed,
       SUM(status = 'Cancelled') AS cancelled,
       SUM(status = 'No Cars Available') AS no_cars_available,
       ROUND(100.0 * SUM(status = 'Trip Completed') / COUNT(*), 2) AS completion_pct
FROM uber_requests GROUP BY time_slot
ORDER BY CASE time_slot WHEN 'Late Night' THEN 1 WHEN 'Early Morning' THEN 2 WHEN 'Morning' THEN 3 WHEN 'Afternoon' THEN 4 WHEN 'Evening' THEN 5 WHEN 'Night' THEN 6 END;

-- 3. Pickup-point service outcomes
SELECT pickup_point, COUNT(*) AS total_requests,
       SUM(status = 'Trip Completed') AS completed,
       SUM(status = 'Cancelled') AS cancelled,
       SUM(status = 'No Cars Available') AS no_cars_available,
       ROUND(100.0 * SUM(status = 'Trip Completed') / COUNT(*), 2) AS completion_pct
FROM uber_requests GROUP BY pickup_point;

-- 4. Hourly supply-demand pressure
SELECT request_hour, COUNT(*) AS requests,
       SUM(status = 'No Cars Available') AS unavailable,
       SUM(status = 'Cancelled') AS cancelled,
       SUM(status = 'Trip Completed') AS completed
FROM uber_requests GROUP BY request_hour ORDER BY request_hour;

-- 5. Find the highest no-car hours
SELECT request_hour, COUNT(*) AS no_car_requests
FROM uber_requests WHERE status = 'No Cars Available'
GROUP BY request_hour ORDER BY no_car_requests DESC LIMIT 5;

-- 6. Airport vs City outcomes within each time slot
SELECT pickup_point, time_slot, COUNT(*) AS requests,
       SUM(status = 'No Cars Available') AS no_car_requests,
       SUM(status = 'Cancelled') AS cancellations,
       SUM(status = 'Trip Completed') AS completed
FROM uber_requests GROUP BY pickup_point, time_slot ORDER BY pickup_point, time_slot;

-- 7. Cancellation concentration by pickup point
SELECT pickup_point, COUNT(*) AS cancellations,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM uber_requests WHERE status='Cancelled'),2) AS share_of_all_cancellations
FROM uber_requests WHERE status='Cancelled' GROUP BY pickup_point;

-- 8. Average trip duration for completed trips only
SELECT ROUND(AVG(trip_duration_minutes),2) AS avg_trip_minutes,
       ROUND(MIN(trip_duration_minutes),2) AS min_trip_minutes,
       ROUND(MAX(trip_duration_minutes),2) AS max_trip_minutes
FROM uber_requests WHERE status='Trip Completed' AND trip_duration_minutes IS NOT NULL;

-- 9. Daily request volume
SELECT request_date, COUNT(*) AS requests,
       SUM(status='Trip Completed') AS completed
FROM uber_requests GROUP BY request_date ORDER BY request_date;

-- 10. Driver-level request counts (descriptive only; does not measure driver availability)
SELECT driver_id, COUNT(*) AS assigned_request_records,
       SUM(status='Trip Completed') AS completed,
       SUM(status='Cancelled') AS cancelled
FROM uber_requests WHERE driver_id IS NOT NULL GROUP BY driver_id
ORDER BY assigned_request_records DESC LIMIT 20;
