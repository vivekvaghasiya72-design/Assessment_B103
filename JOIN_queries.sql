-- MULTI-TABLE JOINS

-- 1 FOUR-TABLE INNER JOIN: Full account statement with owner name and branch info
SELECT
    t.transaction_id,
    t.transaction_date::DATE AS tx_date,
    c.first_name || ' ' || c.last_name AS primary_owner,
    a.account_number,
    b.branch_name,
    t.transaction_type,
    t.channel,
    t.amount,
    t.balance_after
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN branches b ON a.branch_id = b.branch_id
JOIN account_holders ah ON a.account_id = ah.account_id AND ah.holder_role = 'Primary'
JOIN customers c ON ah.customer_id = c.customer_id
ORDER BY t.transaction_date DESC;

-- 2 LEFT JOIN (Anti-Join Pattern): Identify verified customers without any loans (Cross-sell targets)
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    c.credit_score
FROM customers c
LEFT JOIN loans l ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL
  AND c.kyc_status = 'Verified'
ORDER BY c.credit_score DESC;

-- 3 SELF-JOIN: Pair outgoing transfers with their matching incoming transfer records
SELECT
    out_tx.transaction_id AS debit_tx_id,
    in_tx.transaction_id AS credit_tx_id,
    a_from.account_number AS sender_account,
    a_to.account_number AS receiver_account,
    out_tx.amount,
    out_tx.description,
    out_tx.transaction_date
FROM transactions out_tx
JOIN transactions in_tx
    ON out_tx.account_id = in_tx.related_account_id
   AND out_tx.related_account_id = in_tx.account_id
   AND out_tx.amount = in_tx.amount
   AND out_tx.transaction_date = in_tx.transaction_date
JOIN accounts a_from ON out_tx.account_id = a_from.account_id
JOIN accounts a_to ON in_tx.account_id = a_to.account_id
WHERE out_tx.transaction_type = 'Transfer_Out';
