# IT Operations & Database Analytics Platform

PostgreSQL database for IT tickets, employees, departments and hardware assets,
filled with synthetic data. **Status: in development.**

## Schema
```mermaid
erDiagram
    departments ||--o{ employees : has
    employees |o--o{ assets : holds
    employees ||--o{ tickets : requests
    employees |o--o{ tickets : "works on"
    assets |o--o{ tickets : concerns
    sla_policies ||--o{ tickets : governs
```

## Setup
Needs Docker Desktop, Python 3.10+ and Git. Run from this folder.
```bash
docker run --name itops-db -e POSTGRES_PASSWORD=devpass -e POSTGRES_DB=itops -p 127.0.0.1:5432:5432 -d postgres:16
docker cp sql itops-db:/sql
pip install -r python/requirements.txt
```
Wait a few seconds for the database to start, then:
```bash
docker exec itops-db psql -U postgres -d itops -v ON_ERROR_STOP=1 -f /sql/01_schema.sql
python python/generate_data.py
```
Then run files 02 to 06 the same way as 01, in order.

| File | Purpose |
|---|---|
| 02_views_procedure.sql | SLA and workload views, `close_ticket` procedure |
| 03_queries.sql | Seven reporting queries |
| 04_index_tuning.sql | Query plan before and after an index |
| 05_roles.sql | Reporting, technician and admin roles |
| 06_test_roles.sql | Permission tests |
| 07_verify_counts.sql | Row counts for restore checks |

The passwords here are for local practice only.
