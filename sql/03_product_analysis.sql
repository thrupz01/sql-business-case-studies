-- =====================================================================
-- Case study 3: Product and catalogue analysis
-- =====================================================================


-- name: revenue_by_genre
-- Q8. Which genres sell best, and what share of revenue and units do they account for?
-- Techniques: multi-table JOIN, aggregation, % of total with a window function
SELECT
    g.Name                                                               AS genre,
    SUM(il.Quantity)                                                     AS units_sold,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2)                            AS revenue,
    ROUND(100.0 * SUM(il.UnitPrice * il.Quantity)
                / SUM(SUM(il.UnitPrice * il.Quantity)) OVER (), 1)       AS pct_of_revenue
FROM InvoiceLine il
JOIN Track t ON t.TrackId = il.TrackId
JOIN Genre g ON g.GenreId = t.GenreId
GROUP BY g.GenreId
ORDER BY revenue DESC
LIMIT 10;


-- name: top_artists
-- Q9. Which 10 artists generate the most revenue, and how many customers buy them?
-- Techniques: 5-table JOIN chain, COUNT(DISTINCT)
SELECT
    ar.Name                                        AS artist,
    COUNT(DISTINCT al.AlbumId)                     AS albums_sold_from,
    COUNT(DISTINCT i.CustomerId)                   AS customers,
    SUM(il.Quantity)                               AS units_sold,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2)      AS revenue
FROM InvoiceLine il
JOIN Invoice i  ON i.InvoiceId  = il.InvoiceId
JOIN Track   t  ON t.TrackId    = il.TrackId
JOIN Album   al ON al.AlbumId   = t.AlbumId
JOIN Artist  ar ON ar.ArtistId  = al.ArtistId
GROUP BY ar.ArtistId
ORDER BY revenue DESC
LIMIT 10;


-- name: unsold_catalogue
-- Q10. How much of the catalogue has never been sold, broken down by media type?
-- Techniques: LEFT JOIN anti-join (IS NULL), conditional aggregation with CASE
SELECT
    mt.Name                                                      AS media_type,
    COUNT(*)                                                     AS tracks,
    SUM(CASE WHEN sold.TrackId IS NULL THEN 1 ELSE 0 END)        AS never_sold,
    ROUND(100.0 * SUM(CASE WHEN sold.TrackId IS NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_never_sold
FROM Track t
JOIN MediaType mt ON mt.MediaTypeId = t.MediaTypeId
LEFT JOIN (SELECT DISTINCT TrackId FROM InvoiceLine) sold ON sold.TrackId = t.TrackId
GROUP BY mt.MediaTypeId
ORDER BY tracks DESC;


-- name: album_vs_single_purchases
-- Q11. Do customers buy whole albums or individual tracks?
-- An invoice counts as a full-album purchase if it contains every track of one album and nothing else.
-- Techniques: EXCEPT set operations inside a correlated subquery, CASE classification
WITH invoice_first_track AS (
    SELECT il.InvoiceId, MIN(il.TrackId) AS first_track
    FROM InvoiceLine il
    GROUP BY il.InvoiceId
),
classified AS (
    SELECT
        ift.InvoiceId,
        CASE
            WHEN NOT EXISTS (
                    -- tracks on the album that are missing from the invoice
                    SELECT TrackId FROM Track
                    WHERE AlbumId = (SELECT AlbumId FROM Track WHERE TrackId = ift.first_track)
                    EXCEPT
                    SELECT TrackId FROM InvoiceLine WHERE InvoiceId = ift.InvoiceId)
             AND NOT EXISTS (
                    -- tracks on the invoice that are not from that album
                    SELECT TrackId FROM InvoiceLine WHERE InvoiceId = ift.InvoiceId
                    EXCEPT
                    SELECT TrackId FROM Track
                    WHERE AlbumId = (SELECT AlbumId FROM Track WHERE TrackId = ift.first_track))
            THEN 'Full album'
            ELSE 'Individual tracks'
        END AS purchase_type
    FROM invoice_first_track ift
)
SELECT
    purchase_type,
    COUNT(*)                                             AS invoices,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)   AS pct_of_invoices
FROM classified
GROUP BY purchase_type;
