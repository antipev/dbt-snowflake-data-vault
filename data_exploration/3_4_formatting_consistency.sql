-- Distinct categorical values to spot case / label drift
SELECT account_type, COUNT(*) AS n FROM 'data/accounts.csv' GROUP BY 1 ORDER BY 1;
SELECT status, COUNT(*) AS n FROM 'data/accounts.csv' GROUP BY 1 ORDER BY 1;
SELECT card_type, COUNT(*) AS n FROM 'data/cards.csv' GROUP BY 1 ORDER BY 1;
SELECT status, COUNT(*) AS n FROM 'data/cards.csv' GROUP BY 1 ORDER BY 1;
SELECT gender, COUNT(*) AS n FROM 'data/customers.csv' GROUP BY 1 ORDER BY 1;
SELECT occupation, COUNT(*) AS n FROM 'data/customers.csv' GROUP BY 1 ORDER BY 1;
SELECT state, COUNT(*) AS n FROM 'data/customers.csv' GROUP BY 1 ORDER BY 1;
SELECT role, COUNT(*) AS n FROM 'data/employees.csv' GROUP BY 1 ORDER BY 1;
SELECT loan_type, COUNT(*) AS n FROM 'data/loans.csv' GROUP BY 1 ORDER BY 1;
SELECT status, COUNT(*) AS n FROM 'data/loans.csv' GROUP BY 1 ORDER BY 1;
SELECT issue_type, COUNT(*) AS n FROM 'data/support_tickets.csv' GROUP BY 1 ORDER BY 1;
SELECT status, COUNT(*) AS n FROM 'data/support_tickets.csv' GROUP BY 1 ORDER BY 1;
SELECT txn_type, COUNT(*) AS n FROM 'data/transactions.csv' GROUP BY 1 ORDER BY 1;
SELECT channel, COUNT(*) AS n FROM 'data/transactions.csv' GROUP BY 1 ORDER BY 1;
SELECT merchant_category, COUNT(*) AS n FROM 'data/transactions.csv' GROUP BY 1 ORDER BY 1;
SELECT merchant_category, COUNT(*) AS n FROM 'data/card_transactions.csv' GROUP BY 1 ORDER BY 1;

-- Leading / trailing whitespace in categorical values
SELECT 'accounts.status' AS column_name, COUNT(*) AS rows_with_whitespace
FROM 'data/accounts.csv' WHERE status <> TRIM(status)
UNION ALL
SELECT 'accounts.account_type', COUNT(*)
FROM 'data/accounts.csv' WHERE account_type <> TRIM(account_type)
UNION ALL
SELECT 'cards.card_type', COUNT(*)
FROM 'data/cards.csv' WHERE card_type <> TRIM(card_type)
UNION ALL
SELECT 'customers.occupation', COUNT(*)
FROM 'data/customers.csv' WHERE occupation <> TRIM(occupation)
UNION ALL
SELECT 'loans.status', COUNT(*)
FROM 'data/loans.csv' WHERE status <> TRIM(status)
UNION ALL
SELECT 'support_tickets.status', COUNT(*)
FROM 'data/support_tickets.csv' WHERE status <> TRIM(status)
UNION ALL
SELECT 'transactions.txn_type', COUNT(*)
FROM 'data/transactions.csv' WHERE txn_type <> TRIM(txn_type);

-- Duplicate primary keys (each key should be unique)
SELECT 'accounts' AS table_name, COUNT(*) AS duplicate_key_groups
FROM (SELECT account_id FROM 'data/accounts.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'branches', COUNT(*)
FROM (SELECT branch_id FROM 'data/branches.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'cards', COUNT(*)
FROM (SELECT card_id FROM 'data/cards.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'card_transactions', COUNT(*)
FROM (SELECT card_txn_id FROM 'data/card_transactions.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'customers', COUNT(*)
FROM (SELECT customer_id FROM 'data/customers.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'employees', COUNT(*)
FROM (SELECT employee_id FROM 'data/employees.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'loans', COUNT(*)
FROM (SELECT loan_id FROM 'data/loans.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'loan_payments', COUNT(*)
FROM (SELECT payment_id FROM 'data/loan_payments.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'support_tickets', COUNT(*)
FROM (SELECT ticket_id FROM 'data/support_tickets.csv' GROUP BY 1 HAVING COUNT(*) > 1)
UNION ALL
SELECT 'transactions', COUNT(*)
FROM (SELECT transaction_id FROM 'data/transactions.csv' GROUP BY 1 HAVING COUNT(*) > 1);

-- Duplicate business/natural keys
SELECT phone, COUNT(*) AS n
FROM 'data/customers.csv'
GROUP BY phone
HAVING COUNT(*) > 1
ORDER BY n DESC;

SELECT email, COUNT(*) AS n
FROM 'data/customers.csv'
GROUP BY email
HAVING COUNT(*) > 1
ORDER BY n DESC;

SELECT ifsc_code, COUNT(*) AS n
FROM 'data/branches.csv'
GROUP BY ifsc_code
HAVING COUNT(*) > 1
ORDER BY n DESC;

-- Format consistency: IFSC code length/pattern and customer phone/email
SELECT
    MIN(LENGTH(ifsc_code)) AS min_ifsc_length,
    MAX(LENGTH(ifsc_code)) AS max_ifsc_length,
    SUM(CASE WHEN regexp_matches(ifsc_code, '^BNK[0-9]{7}$') THEN 0 ELSE 1 END) AS malformed_ifsc_codes
FROM 'data/branches.csv';

SELECT
    MIN(LENGTH(CAST(phone AS VARCHAR))) AS min_phone_length,
    MAX(LENGTH(CAST(phone AS VARCHAR))) AS max_phone_length,
    SUM(CASE WHEN LENGTH(CAST(phone AS VARCHAR)) = 10 THEN 0 ELSE 1 END) AS malformed_phones
FROM 'data/customers.csv';

SELECT
    MIN(LENGTH(email)) AS min_email_length,
    MAX(LENGTH(email)) AS max_email_length,
    SUM(CASE WHEN email <> LOWER(email) THEN 1 ELSE 0 END) AS not_lowercase_emails
FROM 'data/customers.csv';
