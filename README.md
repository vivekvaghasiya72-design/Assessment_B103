# Banking System Database (PostgreSQL)

A relational database project for a simple banking system. It covers branches, customers, accounts (including joint accounts), transactions and loans, with sample data and example queries.

## Features

- 8 related tables with primary keys, foreign keys and check constraints
- A `transfer_funds` stored procedure for atomic money transfers
- A trigger that reduces the loan balance when an installment is paid
- Views for customer accounts and active loans
- Indexes for common joins and statement lookups

## Tables

| Table | Description |
|---|---|
| `branches` | Bank branches |
| `customers` | Customer details, KYC status and credit score |
| `account_types` | Interest rate, minimum balance and withdrawal limit |
| `accounts` | Bank accounts |
| `account_holders` | Links customers to accounts |
| `transactions` | Deposits, withdrawals, transfers and loan payments |
| `loans` | Customer loans |
| `loan_payments` | Loan installments |

## Project Files

| File | Contents |
|---|---|
| `schema.sql` | Tables, indexes, trigger, procedure and views |
| `seed.sql` | Sample data |
| `CRUD_Operations.sql` | Insert, select, update and delete |
| `JOIN_queries.sql` | Inner, left and self joins |
| `Aggregation_&_Grouping_Queries.sql` | `GROUP BY` and `HAVING` reports |
| `Advanced_Queries.sql` | Subqueries, CTEs and window functions |
| `Business_Logic_Queries.sql` | Procedure, trigger and view examples |
| `Index_&_Query_Optimization.sql` | Index check with `EXPLAIN ANALYZE` |

## Getting Started

You need PostgreSQL 11 or later.

```bash
git clone https://github.com/vivekvaghasiya72-design/Assessment_B103.git
cd Assessment_B103

createdb banking_db
psql -d banking_db -f schema.sql
psql -d banking_db -f seed.sql
```

Then run any query file:

```bash
psql -d banking_db -f JOIN_queries.sql
psql -d banking_db -f "Aggregation_&_Grouping_Queries.sql"
```

**Note:** `CRUD_Operations.sql` and `Business_Logic_Queries.sql` change the data. To start again, drop the database and repeat the setup steps.

## Example

Transfer 500 from account 1 to account 2:

```sql
CALL transfer_funds(1, 2, 500.00, 'Monthly Freelance Payment');
```
