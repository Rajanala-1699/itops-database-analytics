-- One person's ticket history: without an index PostgreSQL reads every row.
ANALYZE tickets;
EXPLAIN ANALYZE SELECT * FROM tickets WHERE requester_id = 42 ORDER BY opened_at DESC;

CREATE INDEX idx_tickets_requester ON tickets (requester_id, opened_at DESC);

EXPLAIN ANALYZE SELECT * FROM tickets WHERE requester_id = 42 ORDER BY opened_at DESC;
