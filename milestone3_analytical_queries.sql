-- =========================================================
-- Query 1
-- Within each loyalty tier, which customers generated
-- the most delivered revenue?
-- Technique: CTE + DENSE_RANK()
-- =========================================================

WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        c.loyalty_tier,
        SUM(f.line_total) AS delivered_revenue
    FROM `final-project-510818.metroeats_m3_shuai.fct_order_line` f
    JOIN `final-project-510818.metroeats_m3_shuai.dim_customer` c
        ON f.customer_key = c.customer_key
    WHERE f.order_status = 'delivered'
      AND f.is_quantity_outlier = FALSE
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name,
        c.loyalty_tier
),

ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY loyalty_tier
            ORDER BY delivered_revenue DESC
        ) AS revenue_rank
    FROM customer_revenue
)

SELECT
    customer_id,
    first_name,
    last_name,
    loyalty_tier,
    ROUND(delivered_revenue, 2) AS delivered_revenue,
    revenue_rank
FROM ranked
WHERE revenue_rank <= 5
ORDER BY loyalty_tier, revenue_rank, customer_id;


-- =========================================================
-- Query 2
-- How does monthly delivered revenue accumulate over time,
-- and what is the three-month moving average?
-- Technique: CTE + running SUM() OVER + moving AVG() OVER
-- =========================================================

WITH monthly_summary AS (
    SELECT
        d.year,
        d.month_number,
        d.month_name,
        SUM(f.line_total) AS monthly_revenue
    FROM `final-project-510818.metroeats_m3_shuai.fct_order_line` f
    JOIN `final-project-510818.metroeats_m3_shuai.dim_date` d
        ON f.date_key = d.date_key
    WHERE f.order_status = 'delivered'
      AND f.is_quantity_outlier = FALSE
    GROUP BY
        d.year,
        d.month_number,
        d.month_name
)

SELECT
    m.year,
    m.month_number,
    m.month_name,
    ROUND(m.monthly_revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(m.monthly_revenue) OVER (
            ORDER BY m.year, m.month_number
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS running_revenue,
    ROUND(
        AVG(m.monthly_revenue) OVER (
            ORDER BY m.year, m.month_number
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS three_month_moving_avg
FROM monthly_summary m
ORDER BY m.year, m.month_number;


-- =========================================================
-- Query 3
-- For each restaurant, how did monthly delivered revenue
-- change from the previous active month?
-- Technique: CTE + LAG()
-- =========================================================

WITH restaurant_monthly AS (
    SELECT
        r.restaurant_id,
        r.restaurant_name,
        d.year,
        d.month_number,
        SUM(f.line_total) AS monthly_revenue
    FROM `final-project-510818.metroeats_m3_shuai.fct_order_line` f
    JOIN `final-project-510818.metroeats_m3_shuai.dim_restaurant` r
        ON f.restaurant_key = r.restaurant_key
    JOIN `final-project-510818.metroeats_m3_shuai.dim_date` d
        ON f.date_key = d.date_key
    WHERE f.order_status = 'delivered'
      AND f.is_quantity_outlier = FALSE
    GROUP BY
        r.restaurant_id,
        r.restaurant_name,
        d.year,
        d.month_number
),

with_previous AS (
    SELECT
        *,
        LAG(monthly_revenue) OVER (
            PARTITION BY restaurant_id
            ORDER BY year, month_number
        ) AS previous_month_revenue
    FROM restaurant_monthly
)

SELECT
    restaurant_id,
    restaurant_name,
    year,
    month_number,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(monthly_revenue - previous_month_revenue, 2) AS revenue_change
FROM with_previous
ORDER BY restaurant_name, year, month_number;