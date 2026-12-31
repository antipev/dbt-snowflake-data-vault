-- 1.3 Check volume and grain
SELECT 'accounts' AS table_name, 'account_id' AS key_column,
       COUNT(*) AS total_rows, COUNT(DISTINCT account_id) AS distinct_keys,
       COUNT(*) - COUNT(DISTINCT account_id) AS duplicate_keys
FROM accounts
UNION ALL
SELECT 'branches', 'branch_id',
       COUNT(*), COUNT(DISTINCT branch_id), COUNT(*) - COUNT(DISTINCT branch_id)
FROM branches
UNION ALL
SELECT 'cards', 'card_id',
       COUNT(*), COUNT(DISTINCT card_id), COUNT(*) - COUNT(DISTINCT card_id)
FROM cards
UNION ALL
SELECT 'card_transactions', 'card_txn_id',
       COUNT(*), COUNT(DISTINCT card_txn_id), COUNT(*) - COUNT(DISTINCT card_txn_id)
FROM card_transactions
UNION ALL
SELECT 'customers', 'customer_id',
       COUNT(*), COUNT(DISTINCT customer_id), COUNT(*) - COUNT(DISTINCT customer_id)
FROM customers
UNION ALL
SELECT 'employees', 'employee_id',
       COUNT(*), COUNT(DISTINCT employee_id), COUNT(*) - COUNT(DISTINCT employee_id)
FROM employees
UNION ALL
SELECT 'loans', 'loan_id',
       COUNT(*), COUNT(DISTINCT loan_id), COUNT(*) - COUNT(DISTINCT loan_id)
FROM loans
UNION ALL
SELECT 'loan_payments', 'payment_id',
       COUNT(*), COUNT(DISTINCT payment_id), COUNT(*) - COUNT(DISTINCT payment_id)
FROM loan_payments
UNION ALL
SELECT 'support_tickets', 'ticket_id',
       COUNT(*), COUNT(DISTINCT ticket_id), COUNT(*) - COUNT(DISTINCT ticket_id)
FROM support_tickets
UNION ALL
SELECT 'transactions', 'transaction_id',
       COUNT(*), COUNT(DISTINCT transaction_id), COUNT(*) - COUNT(DISTINCT transaction_id)
FROM transactions
ORDER BY table_name;
