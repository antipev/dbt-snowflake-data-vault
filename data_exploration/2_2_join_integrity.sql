-- 2.2 Test join integrity: match rate between linked tables
SELECT 'accounts.customer_id -> customers.customer_id' AS relationship,
       COUNT(*) AS total_rows,
       COUNT(c.customer_id) AS matched_rows,
       COUNT(*) - COUNT(c.customer_id) AS orphan_rows,
       ROUND(100.0 * COUNT(c.customer_id) / COUNT(*), 2) AS match_pct
FROM accounts a
LEFT JOIN customers c ON a.customer_id = c.customer_id
UNION ALL
SELECT 'accounts.branch_id -> branches.branch_id',
       COUNT(*), COUNT(b.branch_id), COUNT(*) - COUNT(b.branch_id),
       ROUND(100.0 * COUNT(b.branch_id) / COUNT(*), 2)
FROM accounts a
LEFT JOIN branches b ON a.branch_id = b.branch_id
UNION ALL
SELECT 'cards.customer_id -> customers.customer_id',
       COUNT(*), COUNT(c.customer_id), COUNT(*) - COUNT(c.customer_id),
       ROUND(100.0 * COUNT(c.customer_id) / COUNT(*), 2)
FROM cards ca
LEFT JOIN customers c ON ca.customer_id = c.customer_id
UNION ALL
SELECT 'cards.account_id -> accounts.account_id',
       COUNT(*), COUNT(a.account_id), COUNT(*) - COUNT(a.account_id),
       ROUND(100.0 * COUNT(a.account_id) / COUNT(*), 2)
FROM cards ca
LEFT JOIN accounts a ON ca.account_id = a.account_id
UNION ALL
SELECT 'card_transactions.card_id -> cards.card_id',
       COUNT(*), COUNT(ca.card_id), COUNT(*) - COUNT(ca.card_id),
       ROUND(100.0 * COUNT(ca.card_id) / COUNT(*), 2)
FROM card_transactions ct
LEFT JOIN cards ca ON ct.card_id = ca.card_id
UNION ALL
SELECT 'employees.branch_id -> branches.branch_id',
       COUNT(*), COUNT(b.branch_id), COUNT(*) - COUNT(b.branch_id),
       ROUND(100.0 * COUNT(b.branch_id) / COUNT(*), 2)
FROM employees e
LEFT JOIN branches b ON e.branch_id = b.branch_id
UNION ALL
SELECT 'loans.customer_id -> customers.customer_id',
       COUNT(*), COUNT(c.customer_id), COUNT(*) - COUNT(c.customer_id),
       ROUND(100.0 * COUNT(c.customer_id) / COUNT(*), 2)
FROM loans l
LEFT JOIN customers c ON l.customer_id = c.customer_id
UNION ALL
SELECT 'loans.branch_id -> branches.branch_id',
       COUNT(*), COUNT(b.branch_id), COUNT(*) - COUNT(b.branch_id),
       ROUND(100.0 * COUNT(b.branch_id) / COUNT(*), 2)
FROM loans l
LEFT JOIN branches b ON l.branch_id = b.branch_id
UNION ALL
SELECT 'loan_payments.loan_id -> loans.loan_id',
       COUNT(*), COUNT(l.loan_id), COUNT(*) - COUNT(l.loan_id),
       ROUND(100.0 * COUNT(l.loan_id) / COUNT(*), 2)
FROM loan_payments lp
LEFT JOIN loans l ON lp.loan_id = l.loan_id
UNION ALL
SELECT 'support_tickets.customer_id -> customers.customer_id',
       COUNT(*), COUNT(c.customer_id), COUNT(*) - COUNT(c.customer_id),
       ROUND(100.0 * COUNT(c.customer_id) / COUNT(*), 2)
FROM support_tickets st
LEFT JOIN customers c ON st.customer_id = c.customer_id
UNION ALL
SELECT 'transactions.account_id -> accounts.account_id',
       COUNT(*), COUNT(a.account_id), COUNT(*) - COUNT(a.account_id),
       ROUND(100.0 * COUNT(a.account_id) / COUNT(*), 2)
FROM transactions t
LEFT JOIN accounts a ON t.account_id = a.account_id
ORDER BY relationship;
