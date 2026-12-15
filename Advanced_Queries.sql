-- ADVANCED QUERIES (Subqueries, CTEs & Window Functions)

-- 1 SUBQUERY: Find active accounts holding a balance above the bank-wide average
SELECT
    a.account_number,
    at.type_name,
    a.balance,
    ROUND(a.balance - (SELECT AVG(balance) FROM accounts WHERE status = 'Active'), 2) AS above_avg_by
FROM accounts a
JOIN account_types at ON a.account_type_id = at.account_type_id
WHERE a.status = 'Active'
  AND a.balance > (SELECT AVG(balance) FROM accounts WHERE status = 'Active')
ORDER BY a.balance DESC;

-- 2 CTE + WINDOW FUNCTION (RANK): Rank customers within each branch by total balance
WITH branch_customer_totals AS (
    SELECT
        b.branch_name,
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        SUM(a.balance) AS total_balance
    FROM branches b
    JOIN accounts a ON b.branch_id = a.branch_id
    JOIN account_holders ah ON a.account_id = ah.account_id AND ah.holder_role = 'Primary'
    JOIN customers c ON ah.customer_id = c.customer_id
    GROUP BY b.branch_name, c.customer_id, c.first_name, c.last_name
)
SELECT
    branch_name,
    customer_name,
    total_balance,
    RANK() OVER (PARTITION BY branch_name ORDER BY total_balance DESC) AS branch_rank
FROM branch_customer_totals
ORDER BY branch_name, branch_rank;
