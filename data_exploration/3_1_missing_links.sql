-- Summary of orphan child rows for every FK -> PK relationship
SELECT 'accounts.customer_id -> customers.customer_id' AS relationship,
       COUNT(*) AS orphan_child_rows
FROM 'data/accounts.csv' AS a
LEFT JOIN 'data/customers.csv' AS c ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'accounts.branch_id -> branches.branch_id',
       COUNT(*)
FROM 'data/accounts.csv' AS a
LEFT JOIN 'data/branches.csv' AS b ON a.branch_id = b.branch_id
WHERE b.branch_id IS NULL
UNION ALL
SELECT 'cards.customer_id -> customers.customer_id',
       COUNT(*)
FROM 'data/cards.csv' AS cd
LEFT JOIN 'data/customers.csv' AS c ON cd.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'cards.account_id -> accounts.account_id',
       COUNT(*)
FROM 'data/cards.csv' AS cd
LEFT JOIN 'data/accounts.csv' AS a ON cd.account_id = a.account_id
WHERE a.account_id IS NULL
UNION ALL
SELECT 'card_transactions.card_id -> cards.card_id',
       COUNT(*)
FROM 'data/card_transactions.csv' AS ct
LEFT JOIN 'data/cards.csv' AS c ON ct.card_id = c.card_id
WHERE c.card_id IS NULL
UNION ALL
SELECT 'employees.branch_id -> branches.branch_id',
       COUNT(*)
FROM 'data/employees.csv' AS e
LEFT JOIN 'data/branches.csv' AS b ON e.branch_id = b.branch_id
WHERE b.branch_id IS NULL
UNION ALL
SELECT 'loans.customer_id -> customers.customer_id',
       COUNT(*)
FROM 'data/loans.csv' AS l
LEFT JOIN 'data/customers.csv' AS c ON l.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'loans.branch_id -> branches.branch_id',
       COUNT(*)
FROM 'data/loans.csv' AS l
LEFT JOIN 'data/branches.csv' AS b ON l.branch_id = b.branch_id
WHERE b.branch_id IS NULL
UNION ALL
SELECT 'loan_payments.loan_id -> loans.loan_id',
       COUNT(*)
FROM 'data/loan_payments.csv' AS p
LEFT JOIN 'data/loans.csv' AS l ON p.loan_id = l.loan_id
WHERE l.loan_id IS NULL
UNION ALL
SELECT 'support_tickets.customer_id -> customers.customer_id',
       COUNT(*)
FROM 'data/support_tickets.csv' AS t
LEFT JOIN 'data/customers.csv' AS c ON t.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'transactions.account_id -> accounts.account_id',
       COUNT(*)
FROM 'data/transactions.csv' AS t
LEFT JOIN 'data/accounts.csv' AS a ON t.account_id = a.account_id
WHERE a.account_id IS NULL;

-- accounts with no matching customer
SELECT a.customer_id AS orphaned_customer_id, COUNT(*) AS impact_row_count
FROM 'data/accounts.csv' AS a
LEFT JOIN 'data/customers.csv' AS c ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- accounts with no matching branch
SELECT a.branch_id AS orphaned_branch_id, COUNT(*) AS impact_row_count
FROM 'data/accounts.csv' AS a
LEFT JOIN 'data/branches.csv' AS b ON a.branch_id = b.branch_id
WHERE b.branch_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- cards with no matching customer
SELECT cd.customer_id AS orphaned_customer_id, COUNT(*) AS impact_row_count
FROM 'data/cards.csv' AS cd
LEFT JOIN 'data/customers.csv' AS c ON cd.customer_id = c.customer_id
WHERE c.customer_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- cards with no matching account
SELECT cd.account_id AS orphaned_account_id, COUNT(*) AS impact_row_count
FROM 'data/cards.csv' AS cd
LEFT JOIN 'data/accounts.csv' AS a ON cd.account_id = a.account_id
WHERE a.account_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- card transactions with no matching card
SELECT ct.card_id AS orphaned_card_id, COUNT(*) AS impact_row_count
FROM 'data/card_transactions.csv' AS ct
LEFT JOIN 'data/cards.csv' AS c ON ct.card_id = c.card_id
WHERE c.card_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- employees with no matching branch
SELECT e.branch_id AS orphaned_branch_id, COUNT(*) AS impact_row_count
FROM 'data/employees.csv' AS e
LEFT JOIN 'data/branches.csv' AS b ON e.branch_id = b.branch_id
WHERE b.branch_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- loans with no matching customer
SELECT l.customer_id AS orphaned_customer_id, COUNT(*) AS impact_row_count
FROM 'data/loans.csv' AS l
LEFT JOIN 'data/customers.csv' AS c ON l.customer_id = c.customer_id
WHERE c.customer_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- loans with no matching branch
SELECT l.branch_id AS orphaned_branch_id, COUNT(*) AS impact_row_count
FROM 'data/loans.csv' AS l
LEFT JOIN 'data/branches.csv' AS b ON l.branch_id = b.branch_id
WHERE b.branch_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- loan payments with no matching loan
SELECT p.loan_id AS orphaned_loan_id, COUNT(*) AS impact_row_count
FROM 'data/loan_payments.csv' AS p
LEFT JOIN 'data/loans.csv' AS l ON p.loan_id = l.loan_id
WHERE l.loan_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- support tickets with no matching customer
SELECT t.customer_id AS orphaned_customer_id, COUNT(*) AS impact_row_count
FROM 'data/support_tickets.csv' AS t
LEFT JOIN 'data/customers.csv' AS c ON t.customer_id = c.customer_id
WHERE c.customer_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- transactions with no matching account
SELECT t.account_id AS orphaned_account_id, COUNT(*) AS impact_row_count
FROM 'data/transactions.csv' AS t
LEFT JOIN 'data/accounts.csv' AS a ON t.account_id = a.account_id
WHERE a.account_id IS NULL
GROUP BY 1
ORDER BY impact_row_count DESC;

-- Detail: account rows whose customer is missing
SELECT a.*
FROM 'data/accounts.csv' AS a
LEFT JOIN 'data/customers.csv' AS c ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Detail: loan payment rows whose loan is missing
SELECT p.*
FROM 'data/loan_payments.csv' AS p
LEFT JOIN 'data/loans.csv' AS l ON p.loan_id = l.loan_id
WHERE l.loan_id IS NULL;
