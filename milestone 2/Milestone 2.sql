-- ============================================================
-- FINAL PROJECT MILESTONE 2
-- Analytical Queries
-- Name: Shuai Yuan
-- Dataset: MetroEats
-- ============================================================


-- ============================================================
-- Query 1
-- Business Question:
-- Among delivered orders with normal quantities, which 10
-- customers generated the most merchandise revenue?
-- ============================================================

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COALESCE(c.email, 'No email on file') AS contact_email,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(SUM(o.line_total), 2) AS total_revenue
FROM `final-project-510818.Data.order` o
JOIN `final-project-510818.Data.customer` c
    ON o.customer_id = c.customer_id
WHERE LOWER(TRIM(o.order_status)) = 'delivered'
    AND o.quantity BETWEEN 1 AND 3
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
ORDER BY total_revenue DESC
LIMIT 10;



-- ============================================================
-- Query 2
-- Business Question:
-- Which active restaurants generated more than $1,000 in
-- delivered-order revenue?
-- ============================================================

SELECT
    r.restaurant_id,
    TRIM(r.restaurant_name) AS restaurant_name,
    LOWER(TRIM(r.cuisine)) AS cuisine,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(SUM(o.line_total), 2) AS total_revenue
FROM `final-project-510818.Data.order` o
JOIN `final-project-510818.Data.restaurant` r
    ON o.restaurant_id = r.restaurant_id
WHERE r.is_active = 1
    AND LOWER(TRIM(o.order_status)) = 'delivered'
GROUP BY
    r.restaurant_id,
    r.restaurant_name,
    cuisine
HAVING SUM(o.line_total) > 1000
ORDER BY total_revenue DESC;



-- ============================================================
-- Query 3
-- Business Question:
-- Which menu-item categories generated the most delivered
-- revenue and units sold?
-- ============================================================

SELECT
    m.item_category,
    COUNT(DISTINCT o.item_id) AS distinct_items,
    SUM(o.quantity) AS units_sold,
    ROUND(SUM(o.line_total), 2) AS total_revenue
FROM `final-project-510818.Data.order` o
JOIN `final-project-510818.Data.menu items` m
    ON o.item_id = m.item_id
WHERE LOWER(TRIM(o.order_status)) = 'delivered'
GROUP BY m.item_category
ORDER BY total_revenue DESC;



-- ============================================================
-- Query 4
-- Business Question:
-- What is the average order value for each customer loyalty tier?
-- ============================================================

WITH order_totals AS (
    SELECT
        order_id,
        customer_id,
        SUM(line_total) AS order_revenue
    FROM `final-project-510818.Data.order`
    WHERE LOWER(TRIM(order_status)) = 'delivered'
        AND quantity BETWEEN 1 AND 3
    GROUP BY
        order_id,
        customer_id
)

SELECT
    c.loyalty_tier,
    COUNT(*) AS order_count,
    ROUND(AVG(ot.order_revenue), 2) AS average_order_value,
    ROUND(SUM(ot.order_revenue), 2) AS total_revenue
FROM order_totals ot
JOIN `final-project-510818.Data.customer` c
    ON ot.customer_id = c.customer_id
GROUP BY c.loyalty_tier
ORDER BY average_order_value DESC;



-- ============================================================
-- Query 5
-- Business Question:
-- How do payment methods compare in order volume and average
-- order value?
-- ============================================================

WITH order_totals AS (
    SELECT
        order_id,
        LOWER(TRIM(payment_method)) AS payment_method,
        SUM(line_total) AS order_revenue
    FROM `final-project-510818.Data.order`
    WHERE LOWER(TRIM(order_status)) = 'delivered'
    GROUP BY
        order_id,
        payment_method
)

SELECT
    payment_method,
    COUNT(*) AS order_count,
    ROUND(AVG(order_revenue), 2) AS average_order_value,
    ROUND(SUM(order_revenue), 2) AS total_revenue
FROM order_totals
GROUP BY payment_method
ORDER BY total_revenue DESC;



-- ============================================================
-- Query 6
-- Business Question:
-- Do orders with a recorded discount have a different average
-- order value from orders without a recorded discount?
-- ============================================================

WITH order_totals AS (
    SELECT
        order_id,
        CASE
            WHEN MAX(COALESCE(discount, 0)) > 0
                THEN 'Discounted'
            ELSE 'No discount recorded'
        END AS discount_status,
        SUM(line_total) AS order_revenue
    FROM `final-project-510818.Data.order`
    WHERE LOWER(TRIM(order_status)) = 'delivered'
    GROUP BY order_id
)

SELECT
    discount_status,
    COUNT(*) AS order_count,
    ROUND(AVG(order_revenue), 2) AS average_order_value,
    ROUND(SUM(order_revenue), 2) AS total_revenue
FROM order_totals
GROUP BY discount_status
ORDER BY average_order_value DESC;



-- ============================================================
-- Query 7
-- Business Question:
-- Which active drivers completed at least 20 delivered orders,
-- and how much revenue was associated with those orders?
-- ============================================================

SELECT
    d.driver_id,
    d.driver_name,
    d.vehicle_type,
    d.region,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(o.line_total), 2) AS total_revenue
FROM `final-project-510818.Data.order` o
JOIN `final-project-510818.Data.driver` d
    ON o.driver_id = d.driver_id
WHERE LOWER(TRIM(o.order_status)) = 'delivered'
    AND LOWER(TRIM(d.status)) = 'active'
GROUP BY
    d.driver_id,
    d.driver_name,
    d.vehicle_type,
    d.region
HAVING COUNT(DISTINCT o.order_id) >= 20
ORDER BY delivered_orders DESC;



-- ============================================================
-- Query 8
-- Business Question:
-- Which customer cities generated the most delivered-order
-- revenue among cities with at least 50 orders?
-- ============================================================

SELECT
    c.city,
    c.state,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(SUM(o.line_total), 2) AS total_revenue
FROM `final-project-510818.Data.order` o
JOIN `final-project-510818.Data.customer` c
    ON o.customer_id = c.customer_id
WHERE LOWER(TRIM(o.order_status)) = 'delivered'
GROUP BY
    c.city,
    c.state
HAVING COUNT(DISTINCT o.order_id) >= 50
ORDER BY total_revenue DESC
LIMIT 5;



-- ============================================================
-- Query 9
-- Business Question:
-- Which restaurant cuisines have the highest average order value?
-- ============================================================

WITH order_totals AS (
    SELECT
        order_id,
        restaurant_id,
        SUM(line_total) AS order_revenue
    FROM `final-project-510818.Data.order`
    WHERE LOWER(TRIM(order_status)) = 'delivered'
    GROUP BY
        order_id,
        restaurant_id
)

SELECT
    LOWER(TRIM(r.cuisine)) AS cuisine,
    COUNT(*) AS order_count,
    ROUND(AVG(ot.order_revenue), 2) AS average_order_value,
    ROUND(SUM(ot.order_revenue), 2) AS total_revenue
FROM order_totals ot
JOIN `final-project-510818.Data.restaurant` r
    ON ot.restaurant_id = r.restaurant_id
GROUP BY cuisine
ORDER BY average_order_value DESC
LIMIT 5;