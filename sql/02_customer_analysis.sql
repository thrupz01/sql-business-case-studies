-- =====================================================================
-- Case study 2: Customer analysis
-- =====================================================================


-- name: top_customers
-- Q4. Who are the 10 most valuable customers by lifetime spend?
-- Techniques: JOIN, aggregation, DENSE_RANK()
SELECT
    DENSE_RANK() OVER (ORDER BY SUM(i.Total) DESC)   AS rank,
    c.FirstName || ' ' || c.LastName                 AS customer,
    c.Country                                        AS country,
    COUNT(i.InvoiceId)                               AS orders,
    ROUND(SUM(i.Total), 2)                           AS lifetime_value,
    ROUND(AVG(i.Total), 2)                           AS avg_order_value
FROM Customer c
JOIN Invoice  i ON i.CustomerId = c.CustomerId
GROUP BY c.CustomerId
ORDER BY lifetime_value DESC
LIMIT 10;


-- name: customer_segments
-- Q5. Split customers into four value tiers. How much revenue does each tier bring in?
-- Techniques: nested CTEs, NTILE() for quartiles, CASE labels
WITH customer_value AS (
    SELECT CustomerId, SUM(Total) AS lifetime_value
    FROM Invoice
    GROUP BY CustomerId
),
tiers AS (
    SELECT
        CustomerId,
        lifetime_value,
        NTILE(4) OVER (ORDER BY lifetime_value DESC) AS quartile
    FROM customer_value
)
SELECT
    CASE quartile WHEN 1 THEN '1 - Top 25%'
                  WHEN 2 THEN '2 - Upper middle'
                  WHEN 3 THEN '3 - Lower middle'
                  ELSE        '4 - Bottom 25%' END                  AS segment,
    COUNT(*)                                                        AS customers,
    ROUND(MIN(lifetime_value), 2)                                   AS min_value,
    ROUND(MAX(lifetime_value), 2)                                   AS max_value,
    ROUND(SUM(lifetime_value), 2)                                   AS revenue,
    ROUND(100.0 * SUM(lifetime_value) / SUM(SUM(lifetime_value)) OVER (), 1) AS pct_of_revenue
FROM tiers
GROUP BY quartile
ORDER BY quartile;


-- name: purchase_gaps
-- Q6. How often do customers come back? Average number of days between a customer's orders.
-- Techniques: LAG() partitioned by customer, julianday() date arithmetic
WITH ordered AS (
    SELECT
        CustomerId,
        InvoiceDate,
        julianday(InvoiceDate)
          - julianday(LAG(InvoiceDate) OVER (PARTITION BY CustomerId ORDER BY InvoiceDate)) AS days_since_prev
    FROM Invoice
)
SELECT
    COUNT(DISTINCT CustomerId)                    AS customers,
    COUNT(days_since_prev)                        AS repeat_orders,
    ROUND(AVG(days_since_prev), 1)                AS avg_days_between_orders,
    MIN(days_since_prev)                          AS min_gap_days,
    MAX(days_since_prev)                          AS max_gap_days
FROM ordered;


-- name: best_customer_per_country
-- Q7. Who is the top-spending customer in each country (countries with 2+ customers)?
-- Techniques: ROW_NUMBER() with PARTITION BY to pick the top row per group, COUNT() OVER
WITH spend AS (
    SELECT
        c.Country                                            AS country,
        c.FirstName || ' ' || c.LastName                     AS customer,
        ROUND(SUM(i.Total), 2)                               AS lifetime_value,
        ROW_NUMBER() OVER (PARTITION BY c.Country ORDER BY SUM(i.Total) DESC) AS rn,
        COUNT(*) OVER (PARTITION BY c.Country)               AS customers_in_country
    FROM Customer c
    JOIN Invoice  i ON i.CustomerId = c.CustomerId
    GROUP BY c.CustomerId
)
SELECT country, customer, lifetime_value, customers_in_country
FROM spend
WHERE rn = 1 AND customers_in_country >= 2
ORDER BY lifetime_value DESC;
