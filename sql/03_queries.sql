-- 1. SLA compliance by priority
SELECT priority, round(100.0 * avg(met_sla::int), 1) AS sla_pct
FROM v_ticket_sla GROUP BY priority ORDER BY sla_pct;

-- 2. Median hours to resolve by category
SELECT category,
       round(percentile_cont(0.5) WITHIN GROUP (ORDER BY hours_to_resolve)::numeric, 1) AS median_hours
FROM v_ticket_sla WHERE resolved_at IS NOT NULL
GROUP BY category ORDER BY median_hours DESC;

-- 3. Tickets per month
SELECT date_trunc('month', opened_at)::date AS month, count(*) AS tickets
FROM tickets GROUP BY 1 ORDER BY 1;

-- 4. Technician workload
SELECT * FROM v_technician_workload ORDER BY open_tickets DESC;

-- 5. Departments raising the most tickets
SELECT d.name, count(*) AS tickets
FROM tickets t
JOIN employees e ON e.employee_id = t.requester_id
JOIN departments d USING (department_id)
GROUP BY d.name ORDER BY tickets DESC;

-- 6. Assets older than 4 years, with owner
SELECT a.asset_id, a.asset_type, a.purchased_on, e.full_name
FROM assets a LEFT JOIN employees e USING (employee_id)
WHERE a.purchased_on < current_date - interval '4 years'
ORDER BY a.purchased_on LIMIT 20;

-- 7. Rank technicians by SLA compliance (window function)
SELECT technician_id, round(100.0 * avg(met_sla::int), 1) AS sla_pct,
       rank() OVER (ORDER BY avg(met_sla::int) DESC) AS sla_rank
FROM v_ticket_sla WHERE technician_id IS NOT NULL
GROUP BY technician_id ORDER BY sla_rank;
