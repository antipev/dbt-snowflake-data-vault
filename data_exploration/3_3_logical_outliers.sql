-- Date range sanity for every date column
SELECT 'accounts' AS table_name, 'open_date' AS column_name,
       MIN(TRY_CAST(open_date AS DATE)) AS min_date,
       MAX(TRY_CAST(open_date AS DATE)) AS max_date,
       SUM(CASE WHEN TRY_CAST(open_date AS DATE) IS NULL THEN 1 ELSE 0 END) AS bad_dates
FROM 'data/accounts.csv'
UNION ALL
SELECT 'branches', 'opened_date',
       MIN(TRY_CAST(opened_date AS DATE)), MAX(TRY_CAST(opened_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(opened_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/branches.csv'
UNION ALL
SELECT 'cards', 'issue_date',
       MIN(TRY_CAST(issue_date AS DATE)), MAX(TRY_CAST(issue_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(issue_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/cards.csv'
UNION ALL
SELECT 'cards', 'expiry_date',
       MIN(TRY_CAST(expiry_date AS DATE)), MAX(TRY_CAST(expiry_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(expiry_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/cards.csv'
UNION ALL
SELECT 'card_transactions', 'txn_date',
       MIN(TRY_CAST(txn_date AS DATE)), MAX(TRY_CAST(txn_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(txn_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/card_transactions.csv'
UNION ALL
SELECT 'customers', 'date_of_birth',
       MIN(TRY_CAST(date_of_birth AS DATE)), MAX(TRY_CAST(date_of_birth AS DATE)),
       SUM(CASE WHEN TRY_CAST(date_of_birth AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/customers.csv'
UNION ALL
SELECT 'customers', 'join_date',
       MIN(TRY_CAST(join_date AS DATE)), MAX(TRY_CAST(join_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(join_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/customers.csv'
UNION ALL
SELECT 'employees', 'hire_date',
       MIN(TRY_CAST(hire_date AS DATE)), MAX(TRY_CAST(hire_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(hire_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/employees.csv'
UNION ALL
SELECT 'loans', 'start_date',
       MIN(TRY_CAST(start_date AS DATE)), MAX(TRY_CAST(start_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(start_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/loans.csv'
UNION ALL
SELECT 'loan_payments', 'payment_date',
       MIN(TRY_CAST(payment_date AS DATE)), MAX(TRY_CAST(payment_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(payment_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/loan_payments.csv'
UNION ALL
SELECT 'support_tickets', 'date_opened',
       MIN(TRY_CAST(date_opened AS DATE)), MAX(TRY_CAST(date_opened AS DATE)),
       SUM(CASE WHEN TRY_CAST(date_opened AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/support_tickets.csv'
UNION ALL
SELECT 'support_tickets', 'date_resolved',
       MIN(TRY_CAST(date_resolved AS DATE)), MAX(TRY_CAST(date_resolved AS DATE)),
       SUM(CASE WHEN TRY_CAST(date_resolved AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/support_tickets.csv'
UNION ALL
SELECT 'transactions', 'txn_date',
       MIN(TRY_CAST(txn_date AS DATE)), MAX(TRY_CAST(txn_date AS DATE)),
       SUM(CASE WHEN TRY_CAST(txn_date AS DATE) IS NULL THEN 1 ELSE 0 END)
FROM 'data/transactions.csv';

-- accounts: negative balance or implausible open date
SELECT account_id, balance, open_date
FROM 'data/accounts.csv'
WHERE balance < 0
   OR open_date < DATE '2000-01-01'
   OR open_date > CURRENT_DATE;

-- branches: future opened_date or malformed IFSC code
SELECT branch_id, opened_date, ifsc_code
FROM 'data/branches.csv'
WHERE opened_date > CURRENT_DATE
   OR NOT regexp_matches(ifsc_code, '^BNK[0-9]{7}$');

-- cards: inverted expiry, negative limit, or credit-limit / card-type mismatch
SELECT
    COUNT(*) AS total_cards,
    SUM(CASE WHEN expiry_date <= issue_date THEN 1 ELSE 0 END) AS expiry_not_after_issue,
    SUM(CASE WHEN credit_limit < 0 THEN 1 ELSE 0 END) AS negative_credit_limit,
    SUM(CASE WHEN card_type = 'Debit' AND credit_limit > 0 THEN 1 ELSE 0 END) AS debit_with_credit_limit,
    SUM(CASE WHEN card_type LIKE 'Credit%' AND credit_limit = 0 THEN 1 ELSE 0 END) AS credit_card_zero_limit
FROM 'data/cards.csv';

SELECT card_id, card_type, issue_date, expiry_date, credit_limit, status
FROM 'data/cards.csv'
WHERE card_type = 'Debit' AND credit_limit > 0
LIMIT 20;

-- card_transactions: non-positive amount or invalid fraud flag
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN amount <= 0 THEN 1 ELSE 0 END) AS non_positive_amount,
    SUM(CASE WHEN is_fraud NOT IN (0, 1) THEN 1 ELSE 0 END) AS invalid_fraud_flag
FROM 'data/card_transactions.csv';

-- card_transactions used before issue date or after expiry date
SELECT
    COUNT(*) AS total_card_transactions,
    SUM(CASE WHEN ct.txn_date < c.issue_date THEN 1 ELSE 0 END) AS before_card_issue,
    SUM(CASE WHEN ct.txn_date > c.expiry_date THEN 1 ELSE 0 END) AS after_card_expiry
FROM 'data/card_transactions.csv' AS ct
JOIN 'data/cards.csv' AS c ON ct.card_id = c.card_id;

-- customers: impossible dates, underage join, odd income/credit score, bad phone/email
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN join_date < date_of_birth THEN 1 ELSE 0 END) AS join_before_birth,
    SUM(CASE WHEN join_date < date_of_birth + INTERVAL 18 YEAR THEN 1 ELSE 0 END) AS joined_under_18,
    SUM(CASE WHEN annual_income <= 0 THEN 1 ELSE 0 END) AS non_positive_income,
    SUM(CASE WHEN credit_score NOT BETWEEN 300 AND 900 THEN 1 ELSE 0 END) AS credit_score_out_of_range,
    SUM(CASE WHEN LENGTH(CAST(phone AS VARCHAR)) <> 10 THEN 1 ELSE 0 END) AS phone_not_10_digits,
    SUM(CASE WHEN email NOT LIKE '%@%.%' THEN 1 ELSE 0 END) AS malformed_email
FROM 'data/customers.csv';

-- duplicate customer phone numbers (candidate data-quality issue)
SELECT phone, COUNT(*) AS n
FROM 'data/customers.csv'
GROUP BY phone
HAVING COUNT(*) > 1
ORDER BY n DESC;

-- employees: non-positive salary, future hire date, or hired before branch opened
SELECT
    COUNT(*) AS total_employees,
    SUM(CASE WHEN salary <= 0 THEN 1 ELSE 0 END) AS non_positive_salary,
    SUM(CASE WHEN hire_date > CURRENT_DATE THEN 1 ELSE 0 END) AS future_hire_date
FROM 'data/employees.csv';

SELECT COUNT(*) AS employees_hired_before_branch_opened
FROM 'data/employees.csv' AS e
JOIN 'data/branches.csv' AS b ON e.branch_id = b.branch_id
WHERE e.hire_date < b.opened_date;

-- accounts opened before their branch opened or before the customer joined
SELECT COUNT(*) AS accounts_opened_before_branch_opened
FROM 'data/accounts.csv' AS a
JOIN 'data/branches.csv' AS b ON a.branch_id = b.branch_id
WHERE a.open_date < b.opened_date;

SELECT COUNT(*) AS accounts_opened_before_customer_join
FROM 'data/accounts.csv' AS a
JOIN 'data/customers.csv' AS c ON a.customer_id = c.customer_id
WHERE a.open_date < c.join_date;

-- loans: non-positive amounts/rates/terms, future start, or starts before customer join
SELECT
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_amount <= 0 THEN 1 ELSE 0 END) AS non_positive_loan_amount,
    SUM(CASE WHEN interest_rate <= 0 OR interest_rate > 30 THEN 1 ELSE 0 END) AS unusual_interest_rate,
    SUM(CASE WHEN term_months <= 0 THEN 1 ELSE 0 END) AS non_positive_term,
    SUM(CASE WHEN start_date > CURRENT_DATE THEN 1 ELSE 0 END) AS future_start_date
FROM 'data/loans.csv';

SELECT COUNT(*) AS loans_started_before_customer_join
FROM 'data/loans.csv' AS l
JOIN 'data/customers.csv' AS c ON l.customer_id = c.customer_id
WHERE l.start_date < c.join_date;

-- loan_payments: bad amounts, components not adding up, or payment before loan start
SELECT
    COUNT(*) AS total_payments,
    SUM(CASE WHEN amount_paid <= 0 THEN 1 ELSE 0 END) AS non_positive_amount_paid,
    SUM(CASE WHEN principal_component < 0 OR interest_component < 0 THEN 1 ELSE 0 END) AS negative_component,
    SUM(CASE WHEN ABS(amount_paid - (principal_component + interest_component)) > 0.01 THEN 1 ELSE 0 END) AS components_do_not_add_up,
    SUM(CASE WHEN late_payment_flag NOT IN (0, 1) THEN 1 ELSE 0 END) AS invalid_late_flag
FROM 'data/loan_payments.csv';

SELECT COUNT(*) AS payments_before_loan_start
FROM 'data/loan_payments.csv' AS p
JOIN 'data/loans.csv' AS l ON p.loan_id = l.loan_id
WHERE p.payment_date < l.start_date;

SELECT COUNT(*) AS payments_after_loan_term
FROM 'data/loan_payments.csv' AS p
JOIN 'data/loans.csv' AS l ON p.loan_id = l.loan_id
WHERE p.payment_date > l.start_date + l.term_months * INTERVAL 1 MONTH;

-- support_tickets: inverted dates, non-resolved tickets with resolution data, bad score
SELECT
    COUNT(*) AS total_tickets,
    SUM(CASE WHEN date_resolved < date_opened THEN 1 ELSE 0 END) AS resolved_before_opened,
    SUM(CASE WHEN status = 'Resolved' AND date_resolved IS NULL THEN 1 ELSE 0 END) AS resolved_without_date,
    SUM(CASE WHEN status <> 'Resolved' AND date_resolved IS NOT NULL THEN 1 ELSE 0 END) AS unresolved_with_date,
    SUM(CASE WHEN satisfaction_score NOT BETWEEN 1 AND 5 THEN 1 ELSE 0 END) AS score_out_of_range,
    SUM(CASE WHEN status <> 'Resolved' AND satisfaction_score IS NOT NULL THEN 1 ELSE 0 END) AS unresolved_with_score
FROM 'data/support_tickets.csv';

-- transactions: non-positive amount, future date, or date before account opened
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN amount <= 0 THEN 1 ELSE 0 END) AS non_positive_amount,
    SUM(CASE WHEN txn_date > CURRENT_DATE THEN 1 ELSE 0 END) AS future_txn_date
FROM 'data/transactions.csv';

SELECT COUNT(*) AS transactions_before_account_open
FROM 'data/transactions.csv' AS t
JOIN 'data/accounts.csv' AS a ON t.account_id = a.account_id
WHERE t.txn_date < a.open_date;

-- cards whose owner does not match the owner of the linked account
SELECT COUNT(*) AS cards_with_owner_mismatch
FROM 'data/cards.csv' AS cd
JOIN 'data/accounts.csv' AS a ON cd.account_id = a.account_id
WHERE cd.customer_id <> a.customer_id;
