-- Run on the original and the restored database; the output should match.
SELECT 'departments' AS table_name, count(*) FROM departments
UNION ALL SELECT 'employees', count(*) FROM employees
UNION ALL SELECT 'assets', count(*) FROM assets
UNION ALL SELECT 'sla_policies', count(*) FROM sla_policies
UNION ALL SELECT 'tickets', count(*) FROM tickets
ORDER BY 1;
