CREATE DATABASE IF NOT EXISTS zippto_night_owl;
USE zippto_night_owl;
-- > Question 1
SELECT COUNT(*) AS delivered_orders
FROM clean_orders;

-- > Question 2
SELECT city_clean, ROUND(SUM(gmv - refund_gmv), 2) AS net_gmv
FROM clean_orders
WHERE created_at_ist >= '2026-09-28 00:00:00'
GROUP BY city_clean
ORDER BY net_gmv DESC;

-- > Question 3
SELECT ROUND(
        100 * SUM(hour_band = 'Night') / COUNT(*),
2
    ) AS night_share
FROM clean_orders
WHERE created_at_ist >= '2026-09-28 00:00:00';
-- > Question 4
SELECT
    hour_band,
    ROUND(AVG(gmv), 2) AS average_order_value
FROM clean_orders
WHERE created_at_ist >= '2026-09-28 00:00:00'
GROUP BY hour_band;

-- > Question 5
SELECT
    hour_band,
    ROUND(
        AVG(delivered_minutes <= promised_minutes) * 100,
        2
    ) AS on_time_percentage
FROM clean_orders
WHERE created_at_ist >= '2026-09-28 00:00:00'
GROUP BY hour_band;


-- > Question 6
SELECT hour_band,
    ROUND((SUM(pre_store_cm)
            -
            CASE
                WHEN hour_band = 'Night'
                THEN 16 * 56 * 2300
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS cm_per_order
FROM clean_orders
WHERE created_at_ist >= '2026-09-28 00:00:00'
GROUP BY hour_band;

-- > Question 7
SELECT city_clean,
    ROUND((SUM(pre_store_cm)-
            (
                SELECT COUNT(*) * 56 * 2300
                FROM clean_stores s
                WHERE s.city = clean_orders.city_clean
                  AND s.night_enabled = 1)
        ) / COUNT(*),2) 
        AS night_cm_per_order
FROM clean_orders WHERE created_at_ist >= '2026-09-28 00:00:00'
AND hour_band = 'Night'
GROUP BY city_clean
ORDER BY night_cm_per_order ASC;

-- > Question 8
WITH customer_orders AS (
    SELECT customer_id,COUNT(*) AS night_orders
    FROM clean_orders
    WHERE created_at_ist >= '2026-09-28 00:00:00'
      AND hour_band = 'Night'
    GROUP BY customer_id)
SELECT
    ROUND(
        100 * SUM(night_orders >= 2) / COUNT(*),2
    ) AS repeat_rate FROM customer_orders;
    
-- > Question 9
SELECT
    hour_band,
    ROUND(
        SUM(refund_gmv) / SUM(gmv) * 100,2
    ) AS refund_rate FROM clean_orders
WHERE created_at_ist >= '2026-09-28 00:00:00'
GROUP BY hour_band;

-- > Question 10
SELECT
    COUNT(*) - COUNT(DISTINCT order_id)
    AS duplicate_rows
FROM orders;

-- > Question 11
SELECT COUNT(*) AS utc_rows
FROM orders
WHERE created_at LIKE '%Z';

-- > Question 12
SELECT a.experiment_group,
    COUNT(DISTINCT a.customer_id) AS assigned_users,
    COUNT(o.order_id) AS night_orders,
    ROUND(COUNT(o.order_id) /
        COUNT(DISTINCT a.customer_id),4) AS orders_per_user
FROM experiment_assignment a
LEFT JOIN clean_orders o
    ON a.customer_id = o.customer_id
    AND o.created_at_ist >= '2026-09-28 00:00:00'
    AND o.hour_band = 'Night'
GROUP BY a.experiment_group;

-- > M2
SELECT hour,
    COUNT(*) AS orders,
    ROUND(AVG(pre_store_cm), 2) AS average_variable_margin
FROM clean_orders
WHERE created_at_ist >= '2026-09-28 00:00:00'
GROUP BY hour
ORDER BY hour;