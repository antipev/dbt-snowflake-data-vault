-- accounts
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN account_id IS NULL THEN 1 ELSE 0 END) AS null_account_id,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN branch_id IS NULL THEN 1 ELSE 0 END) AS null_branch_id,
    SUM(CASE WHEN account_type IS NULL THEN 1 ELSE 0 END) AS null_account_type,
    SUM(CASE WHEN balance IS NULL THEN 1 ELSE 0 END) AS null_balance,
    SUM(CASE WHEN open_date IS NULL THEN 1 ELSE 0 END) AS null_open_date,
    SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) AS null_status
FROM 'data/accounts.csv';

-- branches
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN branch_id IS NULL THEN 1 ELSE 0 END) AS null_branch_id,
    SUM(CASE WHEN branch_name IS NULL THEN 1 ELSE 0 END) AS null_branch_name,
    SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_city,
    SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS null_state,
    SUM(CASE WHEN opened_date IS NULL THEN 1 ELSE 0 END) AS null_opened_date,
    SUM(CASE WHEN ifsc_code IS NULL THEN 1 ELSE 0 END) AS null_ifsc_code
FROM 'data/branches.csv';

-- cards
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN card_id IS NULL THEN 1 ELSE 0 END) AS null_card_id,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN account_id IS NULL THEN 1 ELSE 0 END) AS null_account_id,
    SUM(CASE WHEN card_type IS NULL THEN 1 ELSE 0 END) AS null_card_type,
    SUM(CASE WHEN issue_date IS NULL THEN 1 ELSE 0 END) AS null_issue_date,
    SUM(CASE WHEN expiry_date IS NULL THEN 1 ELSE 0 END) AS null_expiry_date,
    SUM(CASE WHEN credit_limit IS NULL THEN 1 ELSE 0 END) AS null_credit_limit,
    SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) AS null_status
FROM 'data/cards.csv';

-- card_transactions
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN card_txn_id IS NULL THEN 1 ELSE 0 END) AS null_card_txn_id,
    SUM(CASE WHEN card_id IS NULL THEN 1 ELSE 0 END) AS null_card_id,
    SUM(CASE WHEN txn_date IS NULL THEN 1 ELSE 0 END) AS null_txn_date,
    SUM(CASE WHEN merchant_category IS NULL THEN 1 ELSE 0 END) AS null_merchant_category,
    SUM(CASE WHEN amount IS NULL THEN 1 ELSE 0 END) AS null_amount,
    SUM(CASE WHEN is_fraud IS NULL THEN 1 ELSE 0 END) AS null_is_fraud
FROM 'data/card_transactions.csv';

-- customers
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS null_name,
    SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END) AS null_gender,
    SUM(CASE WHEN date_of_birth IS NULL THEN 1 ELSE 0 END) AS null_date_of_birth,
    SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_city,
    SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS null_state,
    SUM(CASE WHEN phone IS NULL THEN 1 ELSE 0 END) AS null_phone,
    SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END) AS null_email,
    SUM(CASE WHEN occupation IS NULL THEN 1 ELSE 0 END) AS null_occupation,
    SUM(CASE WHEN annual_income IS NULL THEN 1 ELSE 0 END) AS null_annual_income,
    SUM(CASE WHEN join_date IS NULL THEN 1 ELSE 0 END) AS null_join_date,
    SUM(CASE WHEN credit_score IS NULL THEN 1 ELSE 0 END) AS null_credit_score
FROM 'data/customers.csv';

-- employees
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN employee_id IS NULL THEN 1 ELSE 0 END) AS null_employee_id,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS null_name,
    SUM(CASE WHEN branch_id IS NULL THEN 1 ELSE 0 END) AS null_branch_id,
    SUM(CASE WHEN role IS NULL THEN 1 ELSE 0 END) AS null_role,
    SUM(CASE WHEN hire_date IS NULL THEN 1 ELSE 0 END) AS null_hire_date,
    SUM(CASE WHEN salary IS NULL THEN 1 ELSE 0 END) AS null_salary
FROM 'data/employees.csv';

-- loans
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN loan_id IS NULL THEN 1 ELSE 0 END) AS null_loan_id,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN branch_id IS NULL THEN 1 ELSE 0 END) AS null_branch_id,
    SUM(CASE WHEN loan_type IS NULL THEN 1 ELSE 0 END) AS null_loan_type,
    SUM(CASE WHEN loan_amount IS NULL THEN 1 ELSE 0 END) AS null_loan_amount,
    SUM(CASE WHEN interest_rate IS NULL THEN 1 ELSE 0 END) AS null_interest_rate,
    SUM(CASE WHEN term_months IS NULL THEN 1 ELSE 0 END) AS null_term_months,
    SUM(CASE WHEN start_date IS NULL THEN 1 ELSE 0 END) AS null_start_date,
    SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) AS null_status
FROM 'data/loans.csv';

-- loan_payments
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN payment_id IS NULL THEN 1 ELSE 0 END) AS null_payment_id,
    SUM(CASE WHEN loan_id IS NULL THEN 1 ELSE 0 END) AS null_loan_id,
    SUM(CASE WHEN payment_date IS NULL THEN 1 ELSE 0 END) AS null_payment_date,
    SUM(CASE WHEN amount_paid IS NULL THEN 1 ELSE 0 END) AS null_amount_paid,
    SUM(CASE WHEN principal_component IS NULL THEN 1 ELSE 0 END) AS null_principal_component,
    SUM(CASE WHEN interest_component IS NULL THEN 1 ELSE 0 END) AS null_interest_component,
    SUM(CASE WHEN late_payment_flag IS NULL THEN 1 ELSE 0 END) AS null_late_payment_flag
FROM 'data/loan_payments.csv';

-- support_tickets
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN ticket_id IS NULL THEN 1 ELSE 0 END) AS null_ticket_id,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN issue_type IS NULL THEN 1 ELSE 0 END) AS null_issue_type,
    SUM(CASE WHEN date_opened IS NULL THEN 1 ELSE 0 END) AS null_date_opened,
    SUM(CASE WHEN date_resolved IS NULL THEN 1 ELSE 0 END) AS null_date_resolved,
    SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) AS null_status,
    SUM(CASE WHEN satisfaction_score IS NULL THEN 1 ELSE 0 END) AS null_satisfaction_score
FROM 'data/support_tickets.csv';

-- transactions
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN transaction_id IS NULL THEN 1 ELSE 0 END) AS null_transaction_id,
    SUM(CASE WHEN account_id IS NULL THEN 1 ELSE 0 END) AS null_account_id,
    SUM(CASE WHEN txn_date IS NULL THEN 1 ELSE 0 END) AS null_txn_date,
    SUM(CASE WHEN txn_type IS NULL THEN 1 ELSE 0 END) AS null_txn_type,
    SUM(CASE WHEN amount IS NULL THEN 1 ELSE 0 END) AS null_amount,
    SUM(CASE WHEN channel IS NULL THEN 1 ELSE 0 END) AS null_channel,
    SUM(CASE WHEN merchant_category IS NULL THEN 1 ELSE 0 END) AS null_merchant_category
FROM 'data/transactions.csv';
