"""Fill an empty itops database with repeatable synthetic data."""
import os
import random
from datetime import date, datetime, timedelta, timezone

import psycopg
from faker import Faker

URL = os.getenv("DATABASE_URL", "postgresql://postgres:devpass@localhost:5432/itops")
random.seed(42)
Faker.seed(42)
fake = Faker()

DEPARTMENTS = ["IT", "Finance", "HR", "Admissions", "Library", "Research", "Facilities"]
N_EMPLOYEES, N_TECHS, N_ASSETS, N_TICKETS = 500, 12, 800, 10_000
NOW = datetime(2026, 12, 1, tzinfo=timezone.utc)  # fixed, so reruns match
# Typical hours to resolve, per priority
TYPICAL_HOURS = {"Critical": 2.5, "High": 14, "Medium": 40, "Low": 90}


def copy_rows(cur, table, columns, rows):
    """Bulk load with COPY, much faster than one INSERT per row."""
    with cur.copy(f"COPY {table} ({columns}) FROM STDIN") as copy:
        for row in rows:
            copy.write_row(row)


with psycopg.connect(URL) as conn, conn.cursor() as cur:  # one transaction
    copy_rows(cur, "departments", "name", [(d,) for d in DEPARTMENTS])

    # IDs start at 1 on an empty database; employees 1..N_TECHS are technicians (IT)
    copy_rows(cur, "employees", "department_id, full_name, email, is_technician",
              ((1 if i <= N_TECHS else random.randint(1, len(DEPARTMENTS)),
                fake.name(), f"user{i}@example.edu", i <= N_TECHS)
               for i in range(1, N_EMPLOYEES + 1)))

    owners = [random.randint(1, N_EMPLOYEES) for _ in range(N_ASSETS)]
    copy_rows(cur, "assets", "employee_id, asset_type, purchased_on",
              ((owner,
                random.choices(["Laptop", "Desktop", "Monitor", "Printer"], [45, 20, 30, 5])[0],
                date(2026, 12, 1) - timedelta(days=random.randint(30, 2200)))
               for owner in owners))
    assets_of = {}
    for asset_id, owner in enumerate(owners, start=1):
        assets_of.setdefault(owner, []).append(asset_id)

    tickets = []
    while len(tickets) < N_TICKETS:
        opened = NOW - timedelta(minutes=random.randint(0, 365 * 24 * 60))
        weekday_weight = [1.0, 0.8, 0.75, 0.7, 0.65, 0.15, 0.15][opened.weekday()]
        if random.random() > weekday_weight:  # busy Mondays, quiet weekends
            continue
        requester = random.randint(1, N_EMPLOYEES)
        category = random.choice(["Hardware", "Software", "Network", "Account"])
        priority = random.choices(list(TYPICAL_HOURS), [5, 20, 45, 30])[0]
        hours = TYPICAL_HOURS[priority] * random.lognormvariate(0, 0.8)
        if category == "Hardware":
            hours *= 1.5
        resolved = opened + timedelta(hours=hours)
        if resolved > NOW:
            resolved = None  # still open
        technician = random.randint(1, N_TECHS)
        if resolved is None and random.random() < 0.2:
            technician = None
        asset = None
        if category == "Hardware" and requester in assets_of:
            asset = random.choice(assets_of[requester])
        tickets.append((requester, technician, asset, category, priority, opened, resolved))

    tickets.sort(key=lambda t: t[5])  # ticket IDs follow time order
    copy_rows(cur, "tickets",
              "requester_id, technician_id, asset_id, category, priority, opened_at, resolved_at",
              tickets)

print(f"Loaded {N_EMPLOYEES} employees, {N_ASSETS} assets, {N_TICKETS} tickets")
