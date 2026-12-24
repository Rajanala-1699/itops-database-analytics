# Backup and restore runbook

1. Back up:
   `docker exec itops-db pg_dump -U postgres -Fc -f /tmp/itops.dump itops`
2. Keep a copy outside the container:
   `docker cp itops-db:/tmp/itops.dump .`
3. Restore into a new database, never over the original:
   `docker exec itops-db createdb -U postgres itops_restore`
   `docker exec itops-db pg_restore -U postgres --exit-on-error -d itops_restore /tmp/itops.dump`
4. Verify (the two outputs should match):
   `docker exec itops-db psql -U postgres -d itops -f /sql/07_verify_counts.sql`
   `docker exec itops-db psql -U postgres -d itops_restore -f /sql/07_verify_counts.sql`

Note: `pg_dump` does not save roles. On a new server, save them with
`pg_dumpall --roles-only` and load them before restoring.
