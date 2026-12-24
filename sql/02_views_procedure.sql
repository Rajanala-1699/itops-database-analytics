-- One row per ticket. met_sla is NULL while a ticket is open and still within SLA.
CREATE VIEW v_ticket_sla AS
SELECT t.ticket_id, t.category, t.priority, t.technician_id, t.opened_at, t.resolved_at,
       EXTRACT(EPOCH FROM t.resolved_at - t.opened_at) / 3600 AS hours_to_resolve,
       CASE
           WHEN COALESCE(t.resolved_at, now()) > t.opened_at + s.resolve_within THEN false
           WHEN t.resolved_at IS NOT NULL THEN true
       END AS met_sla
FROM tickets t
JOIN sla_policies s USING (priority);

CREATE VIEW v_technician_workload AS
SELECT e.employee_id AS technician_id, e.full_name,
       count(t.ticket_id) FILTER (WHERE t.resolved_at IS NULL)     AS open_tickets,
       count(t.ticket_id) FILTER (WHERE t.resolved_at IS NOT NULL) AS resolved_tickets
FROM employees e
LEFT JOIN tickets t ON t.technician_id = e.employee_id
WHERE e.is_technician
GROUP BY e.employee_id, e.full_name;

-- Close an open ticket; fail loudly if it is missing or already closed.
CREATE PROCEDURE close_ticket(p_ticket_id int)
LANGUAGE plpgsql
SECURITY DEFINER               -- lets technicians close tickets without UPDATE rights
SET search_path = public, pg_temp
AS $$
BEGIN
    UPDATE tickets SET resolved_at = now()
    WHERE ticket_id = p_ticket_id AND resolved_at IS NULL;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Ticket % does not exist or is already closed', p_ticket_id;
    END IF;
END;
$$;
