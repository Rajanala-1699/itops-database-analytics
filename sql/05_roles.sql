-- Group roles (no login). Real users get added to these.
CREATE ROLE readonly_reporting NOLOGIN;
CREATE ROLE technician NOLOGIN;
CREATE ROLE db_admin NOLOGIN;

GRANT USAGE ON SCHEMA public TO readonly_reporting, technician, db_admin;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonly_reporting;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO technician;
GRANT INSERT ON tickets TO technician;
GRANT ALL ON ALL TABLES IN SCHEMA public TO db_admin;

-- Functions and procedures are executable by everyone unless revoked
REVOKE EXECUTE ON PROCEDURE close_ticket(int) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE close_ticket(int) TO technician, db_admin;

-- Local demo password only; never commit a real one
CREATE ROLE powerbi LOGIN PASSWORD 'change_me' IN ROLE readonly_reporting;
