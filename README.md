# SQL Business Case Studies — Digital Music Store

13 business questions answered with SQL on the Chinook database: sales trends, customer value, product performance and sales-team results. Each answer ends in a finding and a suggested action.

![SQL](https://img.shields.io/badge/SQL-SQLite-003B57) ![Python](https://img.shields.io/badge/Python-pandas-blue)

## The business

Chinook is a digital music store that sells tracks and videos to customers in 24 countries. Its database has 11 related tables:

```
Artist ─< Album ─< Track >─ Genre / MediaType
                     │
Customer ─< Invoice ─< InvoiceLine
   │
Employee (support rep, reports-to hierarchy)
```

59 customers · 412 invoices · 3,503 tracks · 2009–2013

## Questions answered

| # | Business question | SQL techniques |
|---|---|---|
| 1 | How much revenue each year, and how fast is it growing? | CTE, `LAG()` |
| 2 | Monthly revenue, year-to-date total and rolling average | `SUM() OVER (PARTITION BY …)`, window frames |
| 3 | Which countries bring in the most revenue, and what share? | `% of total` with `SUM() OVER ()`, `RANK()` |
| 4 | Who are the most valuable customers? | `JOIN`, `DENSE_RANK()` |
| 5 | How is revenue split across customer value tiers? | Nested CTEs, `NTILE()`, `CASE` |
| 6 | How often do customers come back? | `LAG()` per customer, date arithmetic |
| 7 | Best customer in each country | `ROW_NUMBER()` top-N per group |
| 8 | Which genres sell best? | Multi-table `JOIN`, share of total |
| 9 | Which artists earn the most? | 5-table `JOIN`, `COUNT(DISTINCT)` |
| 10 | How much of the catalogue never sells? | `LEFT JOIN … IS NULL` anti-join, conditional aggregation |
| 11 | Do customers buy whole albums or single tracks? | `EXCEPT` set logic in correlated subqueries |
| 12 | How does each sales agent perform? | Aggregation, comparison to team average |
| 13 | What is the reporting structure? | Recursive CTE |

Queries are in [`sql/`](sql). The analysis, with charts, is in [`notebooks/sql_case_studies.ipynb`](notebooks/sql_case_studies.ipynb).

## Key findings

![Revenue by genre](images/revenue_by_genre.png)

| Area | Finding | Suggested action |
|---|---|---|
| Revenue | Flat at about $450–480 a year (year-over-year change −5.6% to +7.1%) | Growth needs new customers rather than higher spend |
| Countries | USA (22.5%) and Canada (13.1%) lead, but revenue **per customer** is similar everywhere ($38–46) | Win customers in markets that are under-represented |
| Customers | Top 25% of customers = only 28% of revenue; customers return every ~8 months (235 days) on average | Re-engagement campaign 6–8 months after a purchase |
| Genres | Rock = 35.5% of revenue; the top 4 genres = 73.5% | Focus marketing and new catalogue on rock, Latin and metal |
| Catalogue | **43% of tracks (1,519 of 3,503) have never sold**, and over half of the video content | Review licensing of unsold content; promote it through playlists |
| Purchases | 99.5% of orders are individual tracks, not full albums | Test album bundle discounts |
| Sales team | Top agent's lead (+7% vs average) comes from having more customers; average invoice is the same for all agents | Compare agents per customer, not by total revenue |

![Revenue by country](images/revenue_by_country.png)

## A note on the data

A first check of the data showed that 58 of 59 customers placed exactly 7 orders, and every invoice holds 1, 2, 4, 6, 9 or 14 tracks. Chinook is a **generated sample database**, so patterns like flat revenue and evenly spread customer value come from how it was built, not from real behaviour. This project demonstrates the SQL techniques and the analytical approach, which carry over directly to real business data.

## How to run

The database is included in `data/`, so nothing needs downloading.

```bash
git clone https://github.com/thrupz01/sql-business-case-studies.git
cd sql-business-case-studies
pip install -r requirements.txt

python run_queries.py                 # run all 13 queries
python run_queries.py top_artists     # run one query by name
jupyter notebook notebooks/sql_case_studies.ipynb
```

You can also open `data/chinook.sqlite` in [DB Browser for SQLite](https://sqlitebrowser.org/) and paste any query from `sql/`.

## Project structure

```
sql-business-case-studies/
├── data/chinook.sqlite          # Chinook sample database (SQLite)
├── sql/
│   ├── 01_sales_performance.sql
│   ├── 02_customer_analysis.sql
│   ├── 03_product_analysis.sql
│   └── 04_sales_team.sql
├── notebooks/sql_case_studies.ipynb
├── images/                       # charts saved by the notebook
├── run_queries.py                # runs any named query from sql/
└── requirements.txt
```

## Data source

[Chinook Database](https://github.com/lerocha/chinook-database) by Luis Rocha: an open-source sample database modelled on a digital media store.

---
**Thrupthi R** · [LinkedIn](http://www.linkedin.com/in/thrupthi-r-3a9b1a258) · [GitHub](https://github.com/thrupz01)
