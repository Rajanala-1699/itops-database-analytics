-- Run on an empty database.
CREATE TABLE departments (
    department_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name          text NOT NULL UNIQUE
);

CREATE TABLE employees (
    employee_id   int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    department_id int  NOT NULL REFERENCES departments,
    full_name     text NOT NULL,
    email         text NOT NULL UNIQUE,
    is_technician boolean NOT NULL DEFAULT false
);

CREATE TABLE assets (
    asset_id     int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id  int REFERENCES employees,          -- NULL = in storage
    asset_type   text NOT NULL CHECK (asset_type IN ('Laptop','Desktop','Monitor','Printer')),
    purchased_on date NOT NULL
);

CREATE TABLE sla_policies (
    priority       text PRIMARY KEY,
    resolve_within interval NOT NULL
);
INSERT INTO sla_policies VALUES
    ('Critical','4 hours'), ('High','1 day'), ('Medium','3 days'), ('Low','7 days');

CREATE TABLE tickets (
    ticket_id     int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    requester_id  int  NOT NULL REFERENCES employees,
    technician_id int  REFERENCES employees,        -- NULL = unassigned
    asset_id      int  REFERENCES assets,
    category      text NOT NULL CHECK (category IN ('Hardware','Software','Network','Account')),
    priority      text NOT NULL REFERENCES sla_policies,
    opened_at     timestamptz NOT NULL DEFAULT now(),
    resolved_at   timestamptz,
    CHECK (resolved_at >= opened_at)
);
