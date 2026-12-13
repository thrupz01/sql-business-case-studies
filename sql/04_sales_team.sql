-- =====================================================================
-- Case study 4: Sales team performance
-- =====================================================================


-- name: rep_performance
-- Q12. How does each sales support agent perform on customers, revenue and order value?
-- Techniques: JOIN through Customer to Invoice, aggregation, comparison to team average with AVG() OVER
SELECT
    e.FirstName || ' ' || e.LastName                         AS agent,
    e.HireDate                                               AS hire_date,
    COUNT(DISTINCT c.CustomerId)                             AS customers,
    COUNT(i.InvoiceId)                                       AS invoices,
    ROUND(SUM(i.Total), 2)                                   AS revenue,
    ROUND(AVG(i.Total), 2)                                   AS avg_invoice,
    ROUND(SUM(i.Total) - AVG(SUM(i.Total)) OVER (), 2)       AS vs_team_avg
FROM Employee e
JOIN Customer c ON c.SupportRepId = e.EmployeeId
JOIN Invoice  i ON i.CustomerId   = c.CustomerId
GROUP BY e.EmployeeId
ORDER BY revenue DESC;


-- name: org_chart
-- Q13. What does the reporting structure look like?
-- Techniques: recursive CTE to walk the management hierarchy, self-join
WITH RECURSIVE hierarchy AS (
    SELECT EmployeeId, FirstName || ' ' || LastName AS employee, Title, ReportsTo, 0 AS level,
           FirstName || ' ' || LastName AS chain
    FROM Employee
    WHERE ReportsTo IS NULL
    UNION ALL
    SELECT e.EmployeeId, e.FirstName || ' ' || e.LastName, e.Title, e.ReportsTo, h.level + 1,
           h.chain || ' > ' || e.FirstName || ' ' || e.LastName
    FROM Employee e
    JOIN hierarchy h ON e.ReportsTo = h.EmployeeId
)
SELECT level, employee, Title AS title, chain AS reporting_chain
FROM hierarchy
ORDER BY chain;
