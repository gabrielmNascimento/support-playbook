# Dia 1 — SQL investigativo

## Consultas

### Q1 — Tickets por cliente (JOIN + agregação)
**Objetivo:** listar cada cliente com o total de tickets e quantos estão abertos (maior para menor), sem sumir com cliente sem ticket.
```sql
SELECT c.name,
       COUNT(t.id) AS total_tickets,
       SUM(CASE WHEN t.status = 'open' THEN 1 ELSE 0 END) AS open_tickets
FROM clients c
LEFT JOIN tickets t ON t.client_id = c.id
GROUP BY c.id, c.name
ORDER BY total_tickets DESC;
```

### Q2 — Tickets recorrentes no mesmo dia (GROUP BY + HAVING)
**Objetivo:** encontrar clientes que abriram 3 ou mais tickets no mesmo dia.
```sql
SELECT c.name,
       substr(t.created_at, 1, 10) AS day,
       COUNT(*) AS tickets_no_dia
FROM tickets t
JOIN clients c ON c.id = t.client_id
GROUP BY c.id, c.name, day
HAVING COUNT(*) >= 3
ORDER BY tickets_no_dia DESC;
```

### Q3 — Cliente cujo ticket mais recente está aberto (subquery)
**Objetivo:** listar os clientes cujo último ticket (mais recente) ainda está em aberto.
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

### Q4 — Tempo médio de resolução por categoria (CTE)
**Objetivo:** calcular o tempo médio de resolução (em minutos) por categoria, só com tickets fechados.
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

### Q5 — Plano de execução e índice (EXPLAIN)
**Objetivo:** verificar se a consulta varre a tabela inteira e o que muda ao criar o índice composto.
```sql
EXPLAIN QUERY PLAN
SELECT * FROM tickets WHERE client_id = 1 AND status = 'open';

CREATE INDEX idx_tickets_client_status ON tickets(client_id, status);

EXPLAIN QUERY PLAN
SELECT * FROM tickets WHERE client_id = 1 AND status = 'open';
```

## Plano de execução (Q5)

**Antes do índice** — varredura completa:
```text
QUERY PLAN
`--SCAN tickets
```

**Depois do índice** — busca indexada:
```text
QUERY PLAN
`--SEARCH tickets USING INDEX idx_tickets_client_status (client_id=? AND status=?)
```

Antes do índice, o SQLite fazia varredura completa da tabela. Com o índice composto (client_id, status), a consulta passou a usar busca indexada, reduzindo o trabalho de N linhas para apenas as linhas que casam com cliente + status. Em suporte, isso importa porque consultas por cliente e status são frequentes durante investigação de tickets.

## O que aprendi
- JOIN + CASE para contar tickets abertos por cliente
- HAVING para detectar recorrência no mesmo dia
- Subquery correlacionada para “último ticket”
- CTE para calcular tempo médio de resolução
- Índice composto transforma SCAN em SEARCH

Em PostgreSQL, o equivalente é `EXPLAIN ANALYZE` e o mesmo conceito de índice composto.
