-- Extra grain checks: duplicate keys and key ranges across every table

SELECT 'accounts' AS table_name, account_id AS duplicate_key, COUNT(*) AS n
FROM 'data/accounts.csv'
GROUP BY account_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'branches', branch_id, COUNT(*)
FROM 'data/branches.csv'
GROUP BY branch_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'cards', card_id, COUNT(*)
FROM 'data/cards.csv'
GROUP BY card_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'card_transactions', card_txn_id, COUNT(*)
FROM 'data/card_transactions.csv'
GROUP BY card_txn_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'customers', customer_id, COUNT(*)
FROM 'data/customers.csv'
GROUP BY customer_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'employees', employee_id, COUNT(*)
FROM 'data/employees.csv'
GROUP BY employee_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'loans', loan_id, COUNT(*)
FROM 'data/loans.csv'
GROUP BY loan_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'loan_payments', payment_id, COUNT(*)
FROM 'data/loan_payments.csv'
GROUP BY payment_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'support_tickets', ticket_id, COUNT(*)
FROM 'data/support_tickets.csv'
GROUP BY ticket_id
HAVING COUNT(*) > 1
UNION ALL
SELECT 'transactions', transaction_id, COUNT(*)
FROM 'data/transactions.csv'
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- Key range / volume at a glance
SELECT 'accounts' AS table_name, MIN(account_id) AS min_key, MAX(account_id) AS max_key FROM 'data/accounts.csv'
UNION ALL
SELECT 'branches', MIN(branch_id), MAX(branch_id) FROM 'data/branches.csv'
UNION ALL
SELECT 'cards', MIN(card_id), MAX(card_id) FROM 'data/cards.csv'
UNION ALL
SELECT 'card_transactions', MIN(card_txn_id), MAX(card_txn_id) FROM 'data/card_transactions.csv'
UNION ALL
SELECT 'customers', MIN(customer_id), MAX(customer_id) FROM 'data/customers.csv'
UNION ALL
SELECT 'employees', MIN(employee_id), MAX(employee_id) FROM 'data/employees.csv'
UNION ALL
SELECT 'loans', MIN(loan_id), MAX(loan_id) FROM 'data/loans.csv'
UNION ALL
SELECT 'loan_payments', MIN(payment_id), MAX(payment_id) FROM 'data/loan_payments.csv'
UNION ALL
SELECT 'support_tickets', MIN(ticket_id), MAX(ticket_id) FROM 'data/support_tickets.csv'
UNION ALL
SELECT 'transactions', MIN(transaction_id), MAX(transaction_id) FROM 'data/transactions.csv';

-- Inspect sample records by primary key
SELECT * FROM 'data/accounts.csv' WHERE account_id = 1;
SELECT * FROM 'data/cards.csv' WHERE card_id = 1;
SELECT * FROM 'data/loans.csv' WHERE loan_id = 1;
SELECT * FROM 'data/support_tickets.csv' WHERE ticket_id = 1;
