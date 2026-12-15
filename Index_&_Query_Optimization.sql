-- INDEX & QUERY OPTIMIZATION VERIFICATION

-- Run EXPLAIN ANALYZE to verify composite index usage (idx_transactions_account_date)
EXPLAIN ANALYZE
SELECT transaction_id, transaction_type, amount, balance_after, transaction_date
FROM transactions
WHERE account_id = 1
ORDER BY transaction_date DESC;