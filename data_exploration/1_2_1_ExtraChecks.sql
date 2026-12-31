-- Extra schema/value checks to spot label drift, unexpected categories and odd ranges

-- accounts: account types and statuses
SELECT
    account_type,
    status,
    COUNT(*) AS row_count
FROM 'data/accounts.csv'
GROUP BY ALL
ORDER BY account_type, status;

-- branches: state / city label consistency
SELECT
    state,
    COUNT(*) AS branch_count
FROM 'data/branches.csv'
GROUP BY ALL
ORDER BY state;

SELECT
    city,
    COUNT(*) AS branch_count
FROM 'data/branches.csv'
GROUP BY ALL
ORDER BY city;

-- cards: card types, statuses and credit limit ranges
SELECT
    card_type,
    status,
    COUNT(*) AS row_count,
    MIN(credit_limit) AS min_credit_limit,
    MAX(credit_limit) AS max_credit_limit,
    SUM(CASE WHEN credit_limit = 0 THEN 1 ELSE 0 END) AS zero_credit_limit_rows
FROM 'data/cards.csv'
GROUP BY ALL
ORDER BY card_type, status;

-- card_transactions: categories and fraud flag values
SELECT
    merchant_category,
    COUNT(*) AS row_count
FROM 'data/card_transactions.csv'
GROUP BY ALL
ORDER BY merchant_category;

SELECT
    is_fraud,
    COUNT(*) AS row_count
FROM 'data/card_transactions.csv'
GROUP BY ALL
ORDER BY is_fraud;

-- customers: demographics and numeric ranges
SELECT
    gender,
    COUNT(*) AS row_count
FROM 'data/customers.csv'
GROUP BY ALL
ORDER BY gender;

SELECT
    occupation,
    COUNT(*) AS row_count
FROM 'data/customers.csv'
GROUP BY ALL
ORDER BY occupation;

SELECT
    state,
    COUNT(*) AS row_count
FROM 'data/customers.csv'
GROUP BY ALL
ORDER BY state;

SELECT
    MIN(annual_income) AS min_annual_income,
    MAX(annual_income) AS max_annual_income,
    MIN(credit_score) AS min_credit_score,
    MAX(credit_score) AS max_credit_score
FROM 'data/customers.csv';

-- employees: roles and salary ranges
SELECT
    role,
    COUNT(*) AS row_count,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary
FROM 'data/employees.csv'
GROUP BY ALL
ORDER BY role;

-- loans: loan types, statuses and rate/term ranges
SELECT
    loan_type,
    status,
    COUNT(*) AS row_count,
    MIN(interest_rate) AS min_interest_rate,
    MAX(interest_rate) AS max_interest_rate,
    MIN(term_months) AS min_term_months,
    MAX(term_months) AS max_term_months
FROM 'data/loans.csv'
GROUP BY ALL
ORDER BY loan_type, status;

-- loan_payments: late payment flag values
SELECT
    late_payment_flag,
    COUNT(*) AS row_count,
    MIN(amount_paid) AS min_amount_paid,
    MAX(amount_paid) AS max_amount_paid
FROM 'data/loan_payments.csv'
GROUP BY ALL
ORDER BY late_payment_flag;

-- support_tickets: issue types, statuses and satisfaction scores
SELECT
    issue_type,
    status,
    COUNT(*) AS row_count
FROM 'data/support_tickets.csv'
GROUP BY ALL
ORDER BY issue_type, status;

SELECT
    satisfaction_score,
    COUNT(*) AS row_count
FROM 'data/support_tickets.csv'
GROUP BY ALL
ORDER BY satisfaction_score;

-- transactions: transaction types, channels and categories
SELECT
    txn_type,
    channel,
    COUNT(*) AS row_count
FROM 'data/transactions.csv'
GROUP BY ALL
ORDER BY txn_type, channel;

SELECT
    merchant_category,
    COUNT(*) AS row_count
FROM 'data/transactions.csv'
GROUP BY ALL
ORDER BY merchant_category;
