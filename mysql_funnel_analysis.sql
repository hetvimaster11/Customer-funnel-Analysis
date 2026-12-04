-- ============================================================================
-- Customer Funnel Analysis - MySQL Queries (MySQL 8.0+)
-- Dataset: d2c_marketing_funnel_data.csv (120,000 e-commerce sessions)
-- ============================================================================

-- 1. Create Database and Table
CREATE DATABASE IF NOT EXISTS ecommerce_funnel;
USE ecommerce_funnel;

DROP TABLE IF EXISTS funnel_data;

CREATE TABLE funnel_data (
    user_id INT NOT NULL,
    session_id INT PRIMARY KEY,
    date_str VARCHAR(20) NOT NULL,
    month VARCHAR(7) NOT NULL,
    channel VARCHAR(30) NOT NULL,
    campaign_type VARCHAR(30) NOT NULL,
    device VARCHAR(20) NOT NULL,
    user_type VARCHAR(20) NOT NULL,
    region VARCHAR(20) NOT NULL,
    visited_website VARCHAR(5) NOT NULL,
    viewed_product VARCHAR(5) NOT NULL,
    added_to_cart VARCHAR(5) NOT NULL,
    checkout_started VARCHAR(5) NOT NULL,
    purchase_completed VARCHAR(5) NOT NULL,
    discount_applied VARCHAR(5) NOT NULL,
    order_value DECIMAL(10, 2) NOT NULL,
    revenue DECIMAL(10, 3) NOT NULL
);

-- ============================================================================
-- Data Import Note:
-- You can import 'd2c_marketing_funnel_data.csv' via:
--   Option A: MySQL Workbench -> Right-click 'funnel_data' -> Table Data Import Wizard
--   Option B: LOAD DATA LOCAL INFILE (when local_infile=1 is enabled):
--
-- LOAD DATA LOCAL INFILE 'D:/Customer funnel analysis/d2c_marketing_funnel_data.csv'
-- INTO TABLE funnel_data
-- FIELDS TERMINATED BY ','
-- ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Query 1: Overall Funnel Volume & Stage-to-Stage Conversion Rates
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS website_visits,
    SUM(CASE WHEN viewed_product = 'Yes' THEN 1 ELSE 0 END) AS product_views,
    SUM(CASE WHEN added_to_cart = 'Yes' THEN 1 ELSE 0 END) AS added_to_cart,
    SUM(CASE WHEN checkout_started = 'Yes' THEN 1 ELSE 0 END) AS checkout_started,
    SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) AS purchases,
    ROUND(100.0 * SUM(CASE WHEN viewed_product = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS visit_to_view_pct,
    ROUND(100.0 * SUM(CASE WHEN added_to_cart = 'Yes' THEN 1 ELSE 0 END) /
          SUM(CASE WHEN viewed_product = 'Yes' THEN 1 ELSE 0 END), 2) AS view_to_cart_pct,
    ROUND(100.0 * SUM(CASE WHEN checkout_started = 'Yes' THEN 1 ELSE 0 END) /
          SUM(CASE WHEN added_to_cart = 'Yes' THEN 1 ELSE 0 END), 2) AS cart_to_checkout_pct,
    ROUND(100.0 * SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) /
          SUM(CASE WHEN checkout_started = 'Yes' THEN 1 ELSE 0 END), 2) AS checkout_to_purchase_pct,
    ROUND(100.0 * SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS overall_conversion_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM funnel_data;


-- ----------------------------------------------------------------------------
-- Query 2: User Drop-Off Percentages Between Stages
-- ----------------------------------------------------------------------------
SELECT
    ROUND(100.0 * (1 - SUM(CASE WHEN viewed_product = 'Yes' THEN 1 ELSE 0 END) / COUNT(*)), 2) AS dropoff_visit_to_view_pct,
    ROUND(100.0 * (1 - SUM(CASE WHEN added_to_cart = 'Yes' THEN 1 ELSE 0 END) /
          SUM(CASE WHEN viewed_product = 'Yes' THEN 1 ELSE 0 END)), 2) AS dropoff_view_to_cart_pct,
    ROUND(100.0 * (1 - SUM(CASE WHEN checkout_started = 'Yes' THEN 1 ELSE 0 END) /
          SUM(CASE WHEN added_to_cart = 'Yes' THEN 1 ELSE 0 END)), 2) AS dropoff_cart_to_checkout_pct,
    ROUND(100.0 * (1 - SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) /
          SUM(CASE WHEN checkout_started = 'Yes' THEN 1 ELSE 0 END)), 2) AS dropoff_checkout_to_purchase_pct
FROM funnel_data;


-- ----------------------------------------------------------------------------
-- Query 3: Marketing Channel Performance
-- Note: Only average order_value for completed purchases (avoid 499.0 placeholder)
-- ----------------------------------------------------------------------------
SELECT
    channel,
    COUNT(*) AS total_sessions,
    SUM(CASE WHEN viewed_product = 'Yes' THEN 1 ELSE 0 END) AS product_views,
    SUM(CASE WHEN added_to_cart = 'Yes' THEN 1 ELSE 0 END) AS cart_adds,
    SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) AS purchases,
    ROUND(100.0 * SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(CASE WHEN purchase_completed = 'Yes' THEN order_value ELSE NULL END), 2) AS avg_order_value
FROM funnel_data
GROUP BY channel
ORDER BY conversion_rate_pct DESC;


-- ----------------------------------------------------------------------------
-- Query 4: Device & User Type Breakdown
-- ----------------------------------------------------------------------------
SELECT
    device,
    user_type,
    COUNT(*) AS total_sessions,
    SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) AS purchases,
    ROUND(100.0 * SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM funnel_data
GROUP BY device, user_type
ORDER BY conversion_rate_pct DESC;


-- ----------------------------------------------------------------------------
-- Query 5: Monthly Conversion & Revenue Trend
-- ----------------------------------------------------------------------------
SELECT
    month,
    COUNT(*) AS total_sessions,
    SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) AS purchases,
    ROUND(100.0 * SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(CASE WHEN purchase_completed = 'Yes' THEN order_value ELSE NULL END), 2) AS avg_order_value
FROM funnel_data
GROUP BY month
ORDER BY month ASC;


-- ----------------------------------------------------------------------------
-- Query 6: Campaign Type & Discount Impact
-- ----------------------------------------------------------------------------
SELECT
    campaign_type,
    COUNT(*) AS total_sessions,
    SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) AS purchases,
    ROUND(100.0 * SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS conversion_rate_pct,
    SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END) AS discounted_orders,
    ROUND(AVG(CASE WHEN purchase_completed = 'Yes' THEN order_value ELSE NULL END), 2) AS avg_order_value,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM funnel_data
GROUP BY campaign_type
ORDER BY total_revenue DESC;


-- ----------------------------------------------------------------------------
-- Query 7: Region Performance (Metro vs Non-Metro)
-- ----------------------------------------------------------------------------
SELECT
    region,
    COUNT(*) AS total_sessions,
    SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) AS purchases,
    ROUND(100.0 * SUM(CASE WHEN purchase_completed = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM funnel_data
GROUP BY region
ORDER BY total_revenue DESC;
