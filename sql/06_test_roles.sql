-- Each block raises an error if the permissions are wrong. Changes are rolled back.
BEGIN;
SET LOCAL ROLE readonly_reporting;
DO $$
BEGIN
    PERFORM count(*) FROM tickets;
    BEGIN
        DELETE FROM tickets;
        RAISE EXCEPTION 'FAIL: reporting role could delete';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'PASS: reporting role cannot delete';
    END;
    BEGIN
        CALL close_ticket(1);
        RAISE EXCEPTION 'FAIL: reporting role could close tickets';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'PASS: reporting role cannot close tickets';
    END;
END $$;
ROLLBACK;

BEGIN;
INSERT INTO tickets (requester_id, category, priority) VALUES (20, 'Account', 'Low');
SET LOCAL ROLE technician;
DO $$
DECLARE
    v_id int;
BEGIN
    SELECT max(ticket_id) INTO v_id FROM tickets;
    CALL close_ticket(v_id);
    RAISE NOTICE 'PASS: technician can close a ticket';
    BEGIN
        DELETE FROM tickets;
        RAISE EXCEPTION 'FAIL: technician could delete';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'PASS: technician cannot delete';
    END;
END $$;
ROLLBACK;
