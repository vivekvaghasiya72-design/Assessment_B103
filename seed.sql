-- SAMPLE DATA POPULATION (seed.sql)

-- 1. Insert Bank Branches
INSERT INTO branches (branch_code, branch_name, city, address, phone) VALUES
('BR-001', 'Downtown Main Branch', 'New York', '120 Broadway, Suite 100', '+1-212-555-0101'),
('BR-002', 'Northside Business Hub', 'Chicago', '450 Michigan Ave', '+1-312-555-0144'),
('BR-003', 'Westend Financial Center', 'San Francisco', '780 Market Street', '+1-415-555-0198');

-- 2. Insert Account Types
INSERT INTO account_types (type_name, interest_rate, minimum_balance, daily_withdrawal_limit) VALUES
('Savings', 3.50, 500.00, 3000.00),
('Checking', 0.25, 100.00, 5000.00),
('Fixed Deposit', 5.75, 5000.00, 1000.00);

-- 3. Insert Customers
INSERT INTO customers (national_id, first_name, last_name, date_of_birth, email, phone, address, kyc_status, credit_score) VALUES
('NID-901234', 'Alice', 'Johnson', '1992-04-15', 'alice.johnson@email.com', '+1-212-555-1011', '42 Oak Street, New York', 'Verified', 780),
('NID-901235', 'Marcus', 'Chen', '1988-09-22', 'marcus.chen@email.com', '+1-212-555-1022', '89 Pine Avenue, New York', 'Verified', 740),
('NID-901236', 'Elena', 'Rodriguez', '1985-01-30', 'elena.rodriguez@email.com', '+1-312-555-2033', '310 Lake Shore Dr, Chicago', 'Verified', 810),
('NID-901237', 'David', 'Rodriguez', '1984-07-11', 'david.rodriguez@email.com', '+1-312-555-2044', '310 Lake Shore Dr, Chicago', 'Verified', 795),
('NID-901238', 'Priya', 'Patel', '1996-11-05', 'priya.patel@email.com', '+1-415-555-3055', '19 Sunset Blvd, San Francisco', 'Verified', 710),
('NID-901239', 'Liam', 'OConnor', '1999-06-18', 'liam.oconnor@email.com', '+1-415-555-3066', '74 Bay Street, San Francisco', 'Pending', 620);

-- 4. Insert Bank Accounts
INSERT INTO accounts (account_number, branch_id, account_type_id, balance, status, opened_date) VALUES
('ACC-10001', 1, 1, 12500.00, 'Active', '2024-01-15'),
('ACC-10002', 1, 2, 4200.50,  'Active', '2024-02-10'),
('ACC-10003', 2, 1, 28750.00, 'Active', '2023-11-05'),
('ACC-10004', 2, 3, 50000.00, 'Active', '2024-03-01'),
('ACC-10005', 3, 2, 1850.75,  'Active', '2024-05-20'),
('ACC-10006', 3, 1, 620.00,   'Dormant', '2023-08-12'),
('ACC-10007', 1, 2, 9400.00,  'Frozen', '2024-04-18');

-- 5. Insert Account Holders (Includes Joint Account ACC-10003 shared by Elena & David)
INSERT INTO account_holders (account_id, customer_id, holder_role, added_date) VALUES
(1, 1, 'Primary', '2024-01-15'),
(2, 2, 'Primary', '2024-02-10'),
(3, 3, 'Primary', '2023-11-05'),
(3, 4, 'Joint',   '2023-11-05'),
(4, 3, 'Primary', '2024-03-01'),
(5, 5, 'Primary', '2024-05-20'),
(6, 6, 'Primary', '2023-08-12'),
(7, 1, 'Primary', '2024-04-18');

-- 6. Insert Historical Financial Transactions
INSERT INTO transactions (account_id, related_account_id, transaction_type, amount, balance_after, channel, description, transaction_date) VALUES
(1, NULL, 'Deposit',      5000.00, 14150.00, 'Branch',     'Initial Salary Deposit',        '2026-09-01 09:30:00'),
(1, NULL, 'Withdrawal',    800.00, 13350.00, 'ATM',        'ATM Cash Withdrawal',           '2026-09-10 14:15:00'),
(2, NULL, 'Deposit',      3000.00,  4700.50, 'Online',     'Client Consulting Retainer',    '2026-09-12 11:00:00'),
(2, 5,    'Transfer_Out',  500.00,  4200.50, 'Mobile_App', 'Shared Travel Expense',         '2026-09-15 16:45:00'),
(5, 2,    'Transfer_In',   500.00,  2150.75, 'Mobile_App', 'Shared Travel Expense',         '2026-09-15 16:45:00'),
(3, NULL, 'Deposit',     10000.00, 30200.00, 'Branch',     'Quarterly Bonus Deposit',       '2026-09-18 10:20:00'),
(5, NULL, 'Withdrawal',    300.00,  1850.75, 'ATM',        'Weekend Cash Withdrawal',       '2026-09-22 18:10:00'),
(4, NULL, 'Deposit',     50000.00, 50000.00, 'Branch',     '12-Month Term Deposit Opening', '2026-09-25 11:30:00'),
(7, NULL, 'Deposit',      9400.00,  9400.00, 'Online',     'Wire Transfer In',              '2026-09-27 13:05:00'),
(1, NULL, 'Loan_Payment',  850.00, 12500.00, 'Online',     'Auto Loan Installment #1',      '2026-09-29 10:15:00'),
(3, NULL, 'Loan_Payment', 1450.00, 28750.00, 'Online',     'Home Loan Installment #1',      '2026-10-04 14:20:00');

-- 7. Insert Customer Loans
INSERT INTO loans (customer_id, account_id, branch_id, loan_type, principal_amount, interest_rate, tenure_months, monthly_installment, remaining_balance, status, start_date) VALUES
(1, 1, 1, 'Auto',      18000.00,  6.50,  24,  850.00,  18000.00, 'Active',   '2026-09-01'),
(3, 3, 2, 'Home',     120000.00,  5.25, 120, 1450.00, 120000.00, 'Active',   '2026-09-05'),
(2, 2, 1, 'Personal',   5000.00,  8.00,  12,  435.00,   5000.00, 'Approved', '2026-10-01'),
(5, 5, 3, 'Education', 15000.00,  4.50,  36,  446.00,  15000.00, 'Pending',  '2026-10-10');

-- 8. Insert Loan Installments (Paid rows trigger automatic balance reduction on loans)
INSERT INTO loan_payments (loan_id, transaction_id, installment_number, due_date, paid_date, amount_paid, status) VALUES
(1, 10,   1, '2026-10-01', '2026-09-29 10:15:00',  850.00, 'Paid'),
(1, NULL, 2, '2026-11-01', NULL,                   0.00,   'Scheduled'),
(2, 11,   1, '2026-10-05', '2026-10-04 14:20:00', 1450.00, 'Paid'),
(2, NULL, 2, '2026-11-05', NULL,                   0.00,   'Late');