# Day 1 — The 5 queries (results)

Database: `~/support-playbook/dia1.db` | SQLite 3.53.4 | Run on 2026-12-14

## Q1 — Tickets per client (JOIN + aggregation)

| name   | total_tickets | open_tickets |
|--------|--------------:|-------------:|
| Nimbus | 4 | 3 |
| Aurora | 3 | 1 |
| Kite   | 1 | 0 |
| Lumen  | 1 | 1 |
| Orbit  | 1 | 0 |

> Nimbus leads with 4 tickets (3 open). The LEFT JOIN ensures clients
> with no tickets would appear with a total of 0 (not the case in the current data).

## Q2 — Recurring tickets on the same day (GROUP BY + HAVING)

| name   | day        | tickets_per_day |
|--------|------------|----------------:|
| Nimbus | 2026-12-01 | 3 |

> Only Nimbus opened 3+ tickets on the same day (12/01, login category).

## Q3 — Client whose most recent ticket is open (subquery)

| name   | last_ticket_at    |
|--------|---------------------|
| Aurora | 2026-12-02 10:00    |
| Nimbus | 2026-12-02 08:00    |
| Lumen  | 2026-12-02 09:00    |

> Kite and Orbit are excluded: their latest ticket is closed.

## Q4 — Average resolution time per category (CTE)

| category | avg_minutes |
|----------|------------:|
| billing  | 682.5 |
| api      | 75.0 |
| login    | 45.0 |

> Billing takes much longer (ticket 107 stayed open from 12/01 12:00 to
> 12/02 10:00 = 1320 min, pulling the average up). Login resolves in ~45 min.

## Q5 — Execution plan and index (EXPLAIN)

**Before the index:**
```
SCAN tickets
```

**After `CREATE INDEX idx_tickets_client_status ON tickets(client_id, status)`:**
```
SEARCH tickets USING INDEX idx_tickets_client_status (client_id=? AND status=?)
```

**Conclusion:** Before the index, SQLite performed a full table scan.
With the composite index on `(client_id, status)`, the query switched to an
indexed search, reducing the work from N rows to only the matching rows.
In support work, this matters because queries by client and status are
frequent during ticket investigations.

> Note: the database was copied before creating the index as
> `dia1-antes-indice.db`. In PostgreSQL, the equivalent is `EXPLAIN ANALYZE`.
