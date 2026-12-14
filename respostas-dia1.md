# Dia 1 — As 5 consultas (resultados)

Banco: `~/support-playbook/dia1.db` | SQLite 3.53.4 | Executado em 14/12/2026

## Q1 — Tickets por cliente (JOIN + agregação)

| name   | total_tickets | open_tickets |
|--------|--------------:|-------------:|
| Nimbus | 4 | 3 |
| Aurora | 3 | 1 |
| Kite   | 1 | 0 |
| Lumen  | 1 | 1 |
| Orbit  | 1 | 0 |

> Nimbus lidera com 4 tickets (3 abertos). O LEFT JOIN garante que clientes
> sem ticket apareceriam com total 0 (não é o caso dos dados atuais).

## Q2 — Tickets recorrentes no mesmo dia (GROUP BY + HAVING)

| name   | day        | tickets_no_dia |
|--------|------------|---------------:|
| Nimbus | 2026-12-01 | 3 |

> Só a Nimbus abriu 3+ tickets no mesmo dia (01/12, categoria login).

## Q3 — Cliente cujo ticket mais recente está aberto (subquery)

| name   | last_ticket_at    |
|--------|---------------------|
| Aurora | 2026-12-02 10:00    |
| Nimbus | 2026-12-02 08:00    |
| Lumen  | 2026-12-02 09:00    |

> Kite e Orbit ficam de fora: o último ticket deles está fechado.

## Q4 — Tempo médio de resolução por categoria (CTE)

| category | avg_minutes |
|----------|------------:|
| billing  | 682.5 |
| api      | 75.0 |
| login    | 45.0 |

> Billing demora muito mais (ticket 107 ficou aberto de 01/12 12:00 até
> 02/12 10:00 = 1320 min, puxando a média). Login resolve em ~45 min.

## Q5 — Plano de execução e índice (EXPLAIN)

**Antes do índice:**
```
SCAN tickets
```

**Depois de `CREATE INDEX idx_tickets_client_status ON tickets(client_id, status)`:**
```
SEARCH tickets USING INDEX idx_tickets_client_status (client_id=? AND status=?)
```

**Conclusão:** Antes do índice, o SQLite fazia varredura completa da tabela.
Com o índice composto (client_id, status), a consulta passou a usar busca
indexada, reduzindo o trabalho de N linhas para apenas as linhas que casam
com cliente + status. Em suporte, isso importa porque consultas por cliente
e status são frequentes durante investigação de tickets.

> Nota: o banco foi copiado antes da criação do índice em
> `dia1-antes-indice.db`. Em PostgreSQL, o equivalente é `EXPLAIN ANALYZE`.
