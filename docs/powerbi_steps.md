# Power BI page (Windows, Power BI Desktop)

1. Get data > PostgreSQL database. Server `localhost`, database `itops`, Import mode.
2. Sign in under Database credentials: user `powerbi`, password `change_me`.
   If it asks about an unencrypted connection, accept it (local only).
3. Load `v_ticket_sla` and `v_technician_workload`.
4. Add measures to `v_ticket_sla`:
   - `SLA % = DIVIDE(CALCULATE(COUNTROWS(v_ticket_sla), v_ticket_sla[met_sla] = TRUE()), CALCULATE(COUNTROWS(v_ticket_sla), NOT ISBLANK(v_ticket_sla[met_sla])))`
   - `Avg Hours = AVERAGE(v_ticket_sla[hours_to_resolve])`
5. Visuals: card for SLA %, bar chart of SLA % by priority, column chart of
   Avg Hours by category, bar chart of open_tickets by full_name.
6. Save as `powerbi/itops.pbix` and add a screenshot to the README.

Table names may appear with a `public ` prefix; adjust the measures to match.
