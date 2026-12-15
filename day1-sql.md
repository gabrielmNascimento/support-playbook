# Day 1 — Investigative SQL

## Queries

### Q1 — Tickets per client (JOIN + aggregation)
**Goal:** list each client with total tickets and how many are open (highest to lowest), without losing clients with no tickets.
```sql
SELECT c.name,
       COUNT(t.id) AS total_tickets,
       SUM(CASE WHEN t.status = 'open' THEN 1 ELSE 0 END) AS open_tickets
FROM clients c
LEFT JOIN tickets t ON t.client_id = c.id
GROUP BY c.id, c.name
ORDER BY total_tickets DESC;
```

### Q2 — Recurring tickets on the same day (GROUP BY + HAVING)
**Goal:** find clients who opened 3 or more tickets on the same day.
```sql
SELECT c.name,
       substr(t.created_at, 1, 10) AS day,
       COUNT(*) AS tickets_per_day
FROM tickets t
JOIN clients c ON c.id = t.client_id
GROUP BY c.id, c.name, day
HAVING COUNT(*) >= 3
ORDER BY tickets_per_day DESC;
```

### Q3 — Client whose most recent ticket is open (subquery)
**Goal:** list clients whose latest (most recent) ticket is still open.
```sql
SELECT c.name,
       (SELECT MAX(t2.created_at) FROM tickets t2 WHERE t2.client_id = c.id) AS last_ticket_at
FROM clients c
WHERE (
  SELECT t3.status
  FROM tickets t3
  WHERE t3.client_id = c.id
  ORDER BY t3.created_at DESC
  LIMIT 1
) = 'open';
```

### Q4 — Average resolution time per category (CTE)
**Goal:** compute the average resolution time (in minutes) per category, for closed tickets only.
```sql
WITH resolution AS (
  SELECT category,
         (julianday(closed_at) - julianday(created_at)) * 24 * 60 AS minutes
  FROM tickets
  WHERE closed_at IS NOT NULL
)
SELECT category,
       ROUND(AVG(minutes), 1) AS avg_minutes
FROM resolution
GROUP BY category
ORDER BY avg_minutes DESC;
```

### Q5 — Execution plan and index (EXPLAIN)
**Goal:** check whether the query scans the whole table and what changes after creating the composite index.
```sql
EXPLAIN QUERY PLAN
SELECT * FROM tickets WHERE client_id = 1 AND status = 'open';

CREATE INDEX idx_tickets_client_status ON tickets(client_id, status);

EXPLAIN QUERY PLAN
SELECT * FROM tickets WHERE client_id = 1 AND status = 'open';
```

## Execution plan (Q5)

**Before the index** — full table scan:
```text
QUERY PLAN
`--SCAN tickets
```

**After the index** — indexed search:
```text
QUERY PLAN
`--SEARCH tickets USING INDEX idx_tickets_client_status (client_id=? AND status=?)
```

Before the index, SQLite performed a full table scan. With the composite index on `(client_id, status)`, the query switched to an indexed search, reducing the work from N rows to only the matching rows. In support work, this matters because queries by client and status are frequent during ticket investigations.

## What I learned
- JOIN + CASE to count open tickets per client
- HAVING to detect same-day recurrence
- Correlated subquery for the "latest ticket"
- CTE to compute average resolution time
- Composite index turns SCAN into SEARCH

In PostgreSQL, the equivalent is `EXPLAIN ANALYZE` and the same composite-index concept applies.
