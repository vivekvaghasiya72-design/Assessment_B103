-- BASIC CRUD OPERATIONS (Insert, Select, Update, Delete)

-- 1 CREATE (INSERT): Onboard a new verified customer, open an account, and assign holders
INSERT INTO customers (national_id, first_name, last_name, date_of_birth, email, phone, address, kyc_status, credit_score)
VALUES ('NID-901240', 'Sara', 'Malik', '1994-03-12', 'sara.malik@email.com', '+1-212-555-1099', '15 Madison Ave, New York', 'Verified', 760);

INSERT INTO accounts (account_number, branch_id, account_type_id, balance, status)
VALUES ('ACC-10008', 1, 1, 6500.00, 'Active');

INSERT INTO account_holders (account_id, customer_id, holder_role)
VALUES
    (8, 7, 'Primary'),
    (8, 2, 'Joint');

-- 2 READ (SELECT): Retrieve all verified customers with credit scores above 720
SELECT
    customer_id,
    first_name || ' ' || last_name AS full_name,
    email,
    kyc_status,
    credit_score
FROM customers
WHERE kyc_status = 'Verified'
  AND credit_score > 720
ORDER BY credit_score DESC;

-- 3 UPDATE: Approve pending KYC verification for Liam OConnor and adjust credit score
UPDATE customers
SET kyc_status = 'Verified',
    credit_score = 685
WHERE customer_id = 6;

-- Verify the update
SELECT customer_id, first_name, last_name, kyc_status, credit_score
FROM customers
WHERE customer_id = 6;

-- 4 DELETE: Remove the secondary joint holder from Account ACC-10008
DELETE FROM account_holders
WHERE account_id = 8
  AND customer_id = 2
  AND holder_role = 'Joint';

-- Verify remaining holder on Account 8
SELECT * FROM account_holders WHERE account_id = 8;