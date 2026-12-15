-- BANKING SYSTEM DATABASE SCHEMA (PostgreSQL)

-- 1. Bank Branches
CREATE TABLE branches (
    branch_id       SERIAL PRIMARY KEY,
    branch_code     VARCHAR(10) NOT NULL UNIQUE,
    branch_name     VARCHAR(100) NOT NULL,
    city            VARCHAR(50) NOT NULL,
    address         VARCHAR(200) NOT NULL,
    phone           VARCHAR(20) NOT NULL UNIQUE
);

-- 2. Customers
CREATE TABLE customers (
    customer_id     SERIAL PRIMARY KEY,
    national_id     VARCHAR(25) NOT NULL UNIQUE,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    date_of_birth   DATE NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    phone           VARCHAR(20) NOT NULL UNIQUE,
    address         VARCHAR(200) NOT NULL,
    kyc_status      VARCHAR(20) NOT NULL DEFAULT 'Pending'
                    CHECK (kyc_status IN ('Pending', 'Verified', 'Rejected')),
    credit_score    INT NOT NULL DEFAULT 650
                    CHECK (credit_score BETWEEN 300 AND 850),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Account Types (3NF Lookup Table: separates product rules from individual accounts)
CREATE TABLE account_types (
    account_type_id         SERIAL PRIMARY KEY,
    type_name               VARCHAR(50) NOT NULL UNIQUE,
    interest_rate           NUMERIC(5, 2) NOT NULL DEFAULT 0.00 CHECK (interest_rate >= 0),
    minimum_balance         NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (minimum_balance >= 0),
    daily_withdrawal_limit  NUMERIC(12, 2) NOT NULL DEFAULT 5000.00 CHECK (daily_withdrawal_limit > 0)
);

-- 4. Bank Accounts
CREATE TABLE accounts (
    account_id      SERIAL PRIMARY KEY,
    account_number  VARCHAR(20) NOT NULL UNIQUE,
    branch_id       INT NOT NULL REFERENCES branches(branch_id) ON DELETE RESTRICT,
    account_type_id INT NOT NULL REFERENCES account_types(account_type_id) ON DELETE RESTRICT,
    balance         NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (balance >= 0),
    status          VARCHAR(20) NOT NULL DEFAULT 'Active'
                    CHECK (status IN ('Active', 'Dormant', 'Frozen', 'Closed')),
    opened_date     DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 5. Account Holders (Junction Table resolving Many-to-Many for Joint Accounts)
CREATE TABLE account_holders (
    account_id      INT NOT NULL REFERENCES accounts(account_id) ON DELETE CASCADE,
    customer_id     INT NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    holder_role     VARCHAR(20) NOT NULL DEFAULT 'Primary'
                    CHECK (holder_role IN ('Primary', 'Joint')),
    added_date      DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (account_id, customer_id)
);

-- 6. Financial Transactions
CREATE TABLE transactions (
    transaction_id      SERIAL PRIMARY KEY,
    account_id          INT NOT NULL REFERENCES accounts(account_id) ON DELETE RESTRICT,
    related_account_id  INT REFERENCES accounts(account_id) ON DELETE RESTRICT,
    transaction_type    VARCHAR(20) NOT NULL
                        CHECK (transaction_type IN ('Deposit', 'Withdrawal', 'Transfer_In', 'Transfer_Out', 'Loan_Payment')),
    amount              NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    balance_after       NUMERIC(12, 2) NOT NULL CHECK (balance_after >= 0),
    channel             VARCHAR(20) NOT NULL DEFAULT 'Online'
                        CHECK (channel IN ('ATM', 'Online', 'Mobile_App', 'Branch')),
    description         VARCHAR(200),
    transaction_date    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (related_account_id IS NULL OR related_account_id <> account_id)
);

-- 7. Loans
CREATE TABLE loans (
    loan_id             SERIAL PRIMARY KEY,
    customer_id         INT NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    account_id          INT NOT NULL REFERENCES accounts(account_id) ON DELETE RESTRICT,
    branch_id           INT NOT NULL REFERENCES branches(branch_id) ON DELETE RESTRICT,
    loan_type           VARCHAR(30) NOT NULL
                        CHECK (loan_type IN ('Personal', 'Home', 'Auto', 'Education')),
    principal_amount    NUMERIC(12, 2) NOT NULL CHECK (principal_amount > 0),
    interest_rate       NUMERIC(5, 2) NOT NULL CHECK (interest_rate > 0),
    tenure_months       INT NOT NULL CHECK (tenure_months > 0),
    monthly_installment NUMERIC(12, 2) NOT NULL CHECK (monthly_installment > 0),
    remaining_balance   NUMERIC(12, 2) NOT NULL
                        CHECK (remaining_balance >= 0 AND remaining_balance <= principal_amount),
    status              VARCHAR(20) NOT NULL DEFAULT 'Pending'
                        CHECK (status IN ('Pending', 'Approved', 'Active', 'Paid_Off', 'Defaulted')),
    start_date          DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 8. Loan Installment Payments
CREATE TABLE loan_payments (
    payment_id          SERIAL PRIMARY KEY,
    loan_id             INT NOT NULL REFERENCES loans(loan_id) ON DELETE CASCADE,
    transaction_id      INT UNIQUE REFERENCES transactions(transaction_id) ON DELETE RESTRICT,
    installment_number  INT NOT NULL CHECK (installment_number > 0),
    due_date            DATE NOT NULL,
    paid_date           TIMESTAMP,
    amount_paid         NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (amount_paid >= 0),
    status              VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
                        CHECK (status IN ('Scheduled', 'Paid', 'Late', 'Missed')),
    UNIQUE (loan_id, installment_number)
);

-- INDEXES (For Foreign Key Joins & Statement Lookups)

CREATE INDEX idx_accounts_branch ON accounts(branch_id);
CREATE INDEX idx_account_holders_customer ON account_holders(customer_id);
CREATE INDEX idx_transactions_account_date ON transactions(account_id, transaction_date DESC);
CREATE INDEX idx_loans_customer ON loans(customer_id);
CREATE INDEX idx_loan_payments_loan ON loan_payments(loan_id);


-- TRIGGER & STORED PROCEDURE (Business Logic)

-- Trigger: Automatically reduce remaining loan balance when an installment is paid
CREATE OR REPLACE FUNCTION fn_update_loan_on_payment()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'Paid' AND (TG_OP = 'INSERT' OR OLD.status <> 'Paid') THEN
        UPDATE loans
        SET remaining_balance = GREATEST(remaining_balance - NEW.amount_paid, 0.00),
            status = CASE
                WHEN remaining_balance - NEW.amount_paid <= 0.00 THEN 'Paid_Off'
                ELSE status
            END
        WHERE loan_id = NEW.loan_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_loan_payment_update
AFTER INSERT OR UPDATE ON loan_payments
FOR EACH ROW
EXECUTE FUNCTION fn_update_loan_on_payment();

-- Stored Procedure: Atomic fund transfer between two active accounts
CREATE OR REPLACE PROCEDURE transfer_funds(
    p_from_account INT,
    p_to_account   INT,
    p_amount       NUMERIC(12, 2),
    p_description  VARCHAR(200) DEFAULT 'Account Transfer'
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_from_balance NUMERIC(12, 2);
    v_to_balance   NUMERIC(12, 2);
    v_from_status  VARCHAR(20);
    v_to_status    VARCHAR(20);
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'Transfer amount must be greater than zero.';
    END IF;

    SELECT balance, status INTO v_from_balance, v_from_status
    FROM accounts WHERE account_id = p_from_account FOR UPDATE;

    SELECT balance, status INTO v_to_balance, v_to_status
    FROM accounts WHERE account_id = p_to_account FOR UPDATE;

    IF v_from_status IS NULL OR v_to_status IS NULL THEN
        RAISE EXCEPTION 'One or both account IDs do not exist.';
    END IF;

    IF v_from_status <> 'Active' OR v_to_status <> 'Active' THEN
        RAISE EXCEPTION 'Both accounts must be Active to transfer funds.';
    END IF;

    IF v_from_balance < p_amount THEN
        RAISE EXCEPTION 'Insufficient balance (Available: %, Requested: %).', v_from_balance, p_amount;
    END IF;

    UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_from_account;
    UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_to_account;

    INSERT INTO transactions (account_id, related_account_id, transaction_type, amount, balance_after, description)
    VALUES (p_from_account, p_to_account, 'Transfer_Out', p_amount, v_from_balance - p_amount, p_description);

    INSERT INTO transactions (account_id, related_account_id, transaction_type, amount, balance_after, description)
    VALUES (p_to_account, p_from_account, 'Transfer_In', p_amount, v_to_balance + p_amount, p_description);
END;
$$;


-- REPORTING VIEWS

CREATE VIEW customer_account_summary AS
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.kyc_status,
    a.account_number,
    at.type_name AS account_type,
    ah.holder_role,
    a.balance,
    a.status AS account_status
FROM customers c
JOIN account_holders ah ON c.customer_id = ah.customer_id
JOIN accounts a ON ah.account_id = a.account_id
JOIN account_types at ON a.account_type_id = at.account_type_id;

CREATE VIEW active_loans_overview AS
SELECT
    l.loan_id,
    c.first_name || ' ' || c.last_name AS borrower_name,
    b.branch_name,
    l.loan_type,
    l.principal_amount,
    l.remaining_balance,
    l.monthly_installment,
    l.status
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
JOIN branches b ON l.branch_id = b.branch_id
WHERE l.status IN ('Approved', 'Active');