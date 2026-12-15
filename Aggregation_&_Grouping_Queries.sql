-- AGGREGATIONS & GROUPING (GROUP BY & HAVING)

-- 1 BRANCH LIQUIDITY REPORT: Account count, total deposits, and average balance per branch
SELECT
    b.branch_code,
    b.branch_name,
    b.city,
    COUNT(a.account_id) AS total_accounts,
    SUM(a.balance) AS total_branch_deposits,
    ROUND(AVG(a.balance), 2) AS avg_account_balance
FROM branches b
LEFT JOIN accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_code, b.branch_name, b.city
ORDER BY total_branch_deposits DESC;

-- 2 HIGH-VOLUME ACCOUNTS (HAVING): Accounts with total transaction volume >= $2,000
SELECT
    a.account_number,
    at.type_name AS account_type,
    COUNT(t.transaction_id) AS tx_count,
    SUM(t.amount) AS total_tx_volume
FROM accounts a
JOIN account_types at ON a.account_type_id = at.account_type_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY a.account_number, at.type_name
HAVING SUM(t.amount) >= 2000.00
ORDER BY total_tx_volume DESC;

-- 3 TRANSACTION BREAKDOWN BY TYPE AND CHANNEL
SELECT
    transaction_type,
    channel,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount,
    MAX(amount) AS largest_single_tx
FROM transactions
GROUP BY transaction_type, channel
ORDER BY transaction_type, total_amount DESC;
