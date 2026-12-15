-- BUSINESS LOGIC (Stored Procedure, Trigger & Views)

-- 1 STORED PROCEDURE: Execute an ACID-compliant transfer of $500 from Account 1 to Account 2
CALL transfer_funds(1, 2, 500.00, 'Monthly Freelance Payment');

-- Verify updated balances on both accounts
SELECT account_id, account_number, balance
FROM accounts
WHERE account_id IN (1, 2);

-- Verify the two paired ledger records created automatically
SELECT transaction_id, account_id, related_account_id, transaction_type, amount, balance_after, description
FROM transactions
ORDER BY transaction_id DESC
LIMIT 2;

-- 2 TRIGGER TEST: Mark Loan 1's 2nd installment as 'Paid' and confirm remaining_balance drops automatically
UPDATE loan_payments
SET status = 'Paid',
    amount_paid = 850.00,
    paid_date = CURRENT_TIMESTAMP
WHERE loan_id = 1
  AND installment_number = 2;

SELECT loan_id, loan_type, principal_amount, remaining_balance, status
FROM loans
WHERE loan_id = 1;

-- 3 REPORTING VIEWS: Query pre-built customer and loan summary views
SELECT * FROM customer_account_summary ORDER BY customer_id, account_number;
SELECT * FROM active_loans_overview ORDER BY remaining_balance DESC;
