PRAGMA foreign_keys = ON;

CREATE TABLE clients (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  country TEXT NOT NULL,
  plan TEXT NOT NULL
);

CREATE TABLE tickets (
  id INTEGER PRIMARY KEY,
  client_id INTEGER NOT NULL REFERENCES clients(id),
  created_at TEXT NOT NULL,
  closed_at TEXT,
  status TEXT NOT NULL,
  priority TEXT NOT NULL,
  category TEXT NOT NULL
);

CREATE TABLE payments (
  id INTEGER PRIMARY KEY,
  client_id INTEGER NOT NULL REFERENCES clients(id),
  amount REAL NOT NULL,
  paid_at TEXT NOT NULL
);

INSERT INTO clients VALUES
(1,'Aurora','BR','pro'),
(2,'Nimbus','BR','free'),
(3,'Kite','US','pro'),
(4,'Lumen','BR','free'),
(5,'Orbit','MX','pro');

INSERT INTO tickets VALUES
(101,1,'2026-12-01 09:10','2026-12-01 11:00','closed','high','api'),
(102,1,'2026-12-01 15:20','2026-12-01 16:00','closed','medium','api'),
(103,1,'2026-12-02 10:00',NULL,'open','high','api'),
(104,2,'2026-12-01 08:00','2026-12-01 08:45','closed','low','login'),
(105,2,'2026-12-01 14:00',NULL,'open','medium','login'),
(106,2,'2026-12-01 18:30',NULL,'open','high','login'),
(107,3,'2026-12-01 12:00','2026-12-02 10:00','closed','high','billing'),
(108,4,'2026-12-02 09:00',NULL,'open','low','login'),
(109,5,'2026-12-03 11:30','2026-12-03 12:15','closed','medium','billing'),
(110,2,'2026-12-02 08:00',NULL,'open','low','login');

INSERT INTO payments VALUES
(1,1,199.90,'2026-12-01 10:00'),
(2,3,199.90,'2026-12-02 09:00'),
(3,5,199.90,'2026-12-03 08:00');
