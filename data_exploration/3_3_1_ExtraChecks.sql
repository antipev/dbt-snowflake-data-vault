-- Follow-up checks for the data issues surfaced in 3_3_logical_outliers.sql

-- 1. Debit cards carrying a credit limit (sample)
SELECT card_id, customer_id, account_id, card_type, credit_limit, status
FROM 'data/cards.csv'
WHERE card_type = 'Debit' AND credit_limit > 0
ORDER BY card_id
LIMIT 25;

-- 2. Credit card limit distribution by type
SELECT
    card_type,
    COUNT(*) AS total_cards,
    SUM(CASE WHEN credit_limit = 0 THEN 1 ELSE 0 END) AS zero_limit_cards,
    MIN(credit_limit) AS min_limit,
    MAX(credit_limit) AS max_limit
FROM 'data/cards.csv'
WHERE card_type LIKE 'Credit%'
GROUP BY card_type
ORDER BY card_type;

-- 3. Cards linked to an account owned by a different customer (sample)
SELECT
    cd.card_id,
    cd.customer_id AS card_customer_id,
    cd.account_id,
    a.customer_id AS account_customer_id
FROM 'data/cards.csv' AS cd
JOIN 'data/accounts.csv' AS a ON cd.account_id = a.account_id
WHERE cd.customer_id <> a.customer_id
ORDER BY cd.card_id
LIMIT 25;

-- 4. Card transactions outside the card's issue/expiry window (sample)
SELECT
    ct.card_txn_id,
    ct.card_id,
    ct.txn_date,
    c.issue_date,
    c.expiry_date
FROM 'data/card_transactions.csv' AS ct
JOIN 'data/cards.csv' AS c ON ct.card_id = c.card_id
WHERE ct.txn_date < c.issue_date
   OR ct.txn_date > c.expiry_date
ORDER BY ct.card_txn_id
LIMIT 25;

-- 5. Loan payments dated before the loan start date (sample)
SELECT
    p.payment_id,
    p.loan_id,
    p.payment_date,
    l.start_date
FROM 'data/loan_payments.csv' AS p
JOIN 'data/loans.csv' AS l ON p.loan_id = l.loan_id
WHERE p.payment_date < l.start_date
ORDER BY p.payment_id
LIMIT 25;

-- 6. Customers who joined before turning 18 (sample)
SELECT customer_id, name, date_of_birth, join_date
FROM 'data/customers.csv'
WHERE join_date < date_of_birth + INTERVAL 18 YEAR
ORDER BY customer_id
LIMIT 25;

-- 7. Duplicate phone numbers shared by multiple customers
SELECT
    c.phone,
    COUNT(*) AS customer_count,
    LIST(c.customer_id) AS customer_ids,
    LIST(c.name) AS customer_names
FROM 'data/customers.csv' AS c
GROUP BY c.phone
HAVING COUNT(*) > 1
ORDER BY customer_count DESC, c.phone;

-- 8. Non-resolved support tickets that still have resolution data
SELECT status, COUNT(*) AS ticket_count
FROM 'data/support_tickets.csv'
WHERE status <> 'Resolved'
  AND (date_resolved IS NOT NULL OR satisfaction_score IS NOT NULL)
GROUP BY status
ORDER BY status;

SELECT ticket_id, customer_id, date_opened, date_resolved, status, satisfaction_score
FROM 'data/support_tickets.csv'
WHERE status = 'Open'
ORDER BY ticket_id
LIMIT 25;

-- 9. Accounts opened before their branch was opened (sample)
SELECT
    a.account_id,
    a.branch_id,
    a.open_date,
    b.opened_date
FROM 'data/accounts.csv' AS a
JOIN 'data/branches.csv' AS b ON a.branch_id = b.branch_id
WHERE a.open_date < b.opened_date
ORDER BY a.account_id
LIMIT 25;

-- 10. Accounts opened before the customer joined (sample)
SELECT
    a.account_id,
    a.customer_id,
    a.open_date,
    c.join_date
FROM 'data/accounts.csv' AS a
JOIN 'data/customers.csv' AS c ON a.customer_id = c.customer_id
WHERE a.open_date < c.join_date
ORDER BY a.account_id
LIMIT 25;

-- 11. Calendar date spine covering the transaction history (useful for date dimensions)
WITH bounds AS (
    SELECT
        MIN(CAST(txn_date AS TIMESTAMP)) AS min_dt,
        MAX(CAST(txn_date AS TIMESTAMP)) + INTERVAL 1 DAY AS max_dt
    FROM 'data/transactions.csv'
)
SELECT
    t.d::DATE AS calendar_date
FROM bounds,
LATERAL range(bounds.min_dt, bounds.max_dt, INTERVAL 1 DAY) AS t(d);


--- Extra Problem found: cards.customer_id does not match the owner of cards.account_id (64,998 / 65,000 cards differ, only 2 match) -> check

SELECT COUNT(*) AS cards,
       COUNT(*) FILTER (WHERE a.customer_id = c.customer_id) AS same_customer,
       COUNT(*) FILTER (WHERE a.customer_id <> c.customer_id) AS diff_customer
FROM 'data/cards.csv' c
LEFT JOIN 'data/accounts.csv' a ON c.account_id = a.account_id;
---

SELECT
    a.card_id,
    a.account_id  AS account_a,
    c.name        AS name_a,
    b.account_id  AS account_b,
    d.name        AS name_b,
    a.customer_id AS custo_a,
    b.customer_id AS custo_b
FROM 'data/cards.csv' a
LEFT JOIN 'data/accounts.csv' b ON a.account_id = b.account_id
LEFT JOIN 'data/customers.csv' c ON a.customer_id = c.customer_id
LEFT JOIN 'data/customers.csv' d ON b.customer_id = d.customer_id;
--WHERE a.customer_id IS NULL;

-- Hypothesis: cards.account_id is not the cardholder's account (random id only).
-- cards -> customers via customer_id, accounts -> customers via customer_id.

-- A. card customer vs account owner
SELECT COUNT(*) AS cards,
       COUNT(*) FILTER (WHERE a.customer_id = c.customer_id) AS same_customer,
       COUNT(*) FILTER (WHERE a.customer_id <> c.customer_id) AS diff_customer,
       ROUND(100.0 * COUNT(*) FILTER (WHERE a.customer_id = c.customer_id) / COUNT(*), 4) AS match_pct
FROM 'data/cards.csv' c
LEFT JOIN 'data/accounts.csv' a ON c.account_id = a.account_id;

-- B. chance expectation if cards.account_id is random
SELECT (SELECT COUNT(*) FROM 'data/cards.csv') AS cards,
       (SELECT COUNT(*) FROM 'data/customers.csv') AS customers,
       ROUND((SELECT COUNT(*) FROM 'data/cards.csv') * 1.0 / (SELECT COUNT(*) FROM 'data/customers.csv'), 2) AS expected_same_if_random;

-- C. cards.account_id usage vs accounts
SELECT (SELECT COUNT(*) FROM 'data/cards.csv') AS cards,
       COUNT(DISTINCT account_id) AS distinct_accounts,
       MIN(account_id) AS min_account_id,
       MAX(account_id) AS max_account_id
FROM 'data/cards.csv';

-- D. accounts per customer
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN n = 0 THEN 1 ELSE 0 END) AS customers_without_accounts,
       ROUND(AVG(n), 2) AS avg_accounts,
       MIN(n) AS min_accounts,
       MAX(n) AS max_accounts
FROM (
    SELECT c.customer_id, COUNT(a.account_id) AS n
    FROM 'data/customers.csv' c
    LEFT JOIN 'data/accounts.csv' a ON c.customer_id = a.customer_id
    GROUP BY c.customer_id
);

-- E. cards per used account (cards.account_id)
SELECT COUNT(*) AS accounts_used_by_cards,
       MAX(n) AS max_cards_per_account,
       ROUND(AVG(n), 2) AS avg_cards_per_account
FROM (SELECT account_id, COUNT(*) AS n FROM 'data/cards.csv' GROUP BY account_id);

-- F. cards per customer (cards.customer_id)
SELECT COUNT(*) AS customers_with_cards,
       MAX(n) AS max_cards_per_customer,
       ROUND(AVG(n), 2) AS avg_cards_per_customer
FROM (SELECT customer_id, COUNT(*) AS n FROM 'data/cards.csv' GROUP BY customer_id);

-- G. FK checks: all pass by id range, but cards.account_id has no ownership meaning
SELECT 'cards.customer_id -> customers' AS rel, COUNT(*) AS total, COUNT(c.customer_id) AS matched
FROM 'data/cards.csv' ca LEFT JOIN 'data/customers.csv' c ON ca.customer_id = c.customer_id
UNION ALL
SELECT 'cards.account_id -> accounts', COUNT(*), COUNT(a.account_id)
FROM 'data/cards.csv' ca LEFT JOIN 'data/accounts.csv' a ON ca.account_id = a.account_id
UNION ALL
SELECT 'accounts.customer_id -> customers', COUNT(*), COUNT(c.customer_id)
FROM 'data/accounts.csv' ac LEFT JOIN 'data/customers.csv' c ON ac.customer_id = c.customer_id;
