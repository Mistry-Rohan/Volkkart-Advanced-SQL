USE Voltkart;
WITH employee_tree AS (
    --Anchor Member: Each employee is part of their own team
    SELECT
        employee_id AS manager_employee_id,
        employee_id AS team_member_employee_id
    FROM dim_employee

    UNION ALL

    --Recursive Member: Recursively generate pair of team owner (manager) and one team member for that manager for all the teams
    SELECT
        et.manager_employee_id,
        e.employee_id AS team_member_employee_id
    FROM employee_tree et
    INNER JOIN dim_employee e
        ON e.manager_id = et.team_member_employee_id
),

employee_team_revenue AS (
    SELECT
        et.manager_employee_id AS employee_id,
        SUM(fo.order_total) AS team_total_revenue
    FROM employee_tree et
    LEFT JOIN fact_orders fo
        ON fo.sales_rep_id = et.team_member_employee_id
        AND fo.order_status = 'Completed'
    GROUP BY
        et.manager_employee_id
)

SELECT
    e.employee_id,
    e.employee_name,
    e.role,
    COALESCE(etr.team_total_revenue, 0) AS team_total_revenue
FROM dim_employee e
LEFT JOIN employee_team_revenue etr
    ON e.employee_id = etr.employee_id
ORDER BY
    e.employee_id;