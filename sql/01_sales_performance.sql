-- =====================================================================
-- Case study 1: Sales performance
-- Database: Chinook (SQLite) — a digital music store, 2009–2013
-- =====================================================================


-- name: revenue_by_year
-- Q1. How much revenue did the store make each year, and how fast is it growing?
-- Techniques: CTE, aggregation, LAG() window function for year-over-year change
WITH yearly AS (
    SELECT
        strftime('%Y', InvoiceDate)  AS year,
        COUNT(*)                     AS invoices,
        ROUND(SUM(Total), 2)         AS revenue
    FROM Invoice
    GROUP BY year
)
SELECT
    year,
    invoices,
    revenue,
    LAG(revenue) OVER (ORDER BY year)                                   AS prev_year_revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY year))
                 / LAG(revenue) OVER (ORDER BY year), 1)                AS yoy_growth_pct
FROM yearly
ORDER BY year;


-- name: monthly_running_total
-- Q2. What does monthly revenue look like, and what is the cumulative revenue within each year?
-- Techniques: date functions, SUM() OVER with PARTITION BY for a running total
WITH monthly AS (
    SELECT
        strftime('%Y', InvoiceDate)     AS year,
        strftime('%Y-%m', InvoiceDate)  AS month,
        ROUND(SUM(Total), 2)            AS revenue
    FROM Invoice
    GROUP BY month
)
SELECT
    month,
    revenue,
    ROUND(SUM(revenue) OVER (PARTITION BY year ORDER BY month), 2)      AS ytd_revenue,
    ROUND(AVG(revenue) OVER (ORDER BY month
                             ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS rolling_3m_avg
FROM monthly
ORDER BY month;


-- name: revenue_by_country
-- Q3. Which countries bring in the most revenue, and what share of the total does each represent?
-- Techniques: aggregation, window function over the whole result for % of total, RANK()
SELECT
    BillingCountry                                                   AS country,
    COUNT(DISTINCT CustomerId)                                       AS customers,
    ROUND(SUM(Total), 2)                                             AS revenue,
    ROUND(SUM(Total) / COUNT(DISTINCT CustomerId), 2)                AS revenue_per_customer,
    ROUND(100.0 * SUM(Total) / SUM(SUM(Total)) OVER (), 1)           AS pct_of_total,
    RANK() OVER (ORDER BY SUM(Total) DESC)                           AS revenue_rank
FROM Invoice
GROUP BY BillingCountry
ORDER BY revenue DESC
LIMIT 10;
