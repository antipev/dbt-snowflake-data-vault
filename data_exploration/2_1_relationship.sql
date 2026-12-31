-- 2.1 Identify primary/foreign keys and check join key types
WITH relationships AS (
    SELECT * FROM (VALUES
        ('accounts', 'customer_id', 'customers', 'customer_id'),
        ('accounts', 'branch_id', 'branches', 'branch_id'),
        ('cards', 'customer_id', 'customers', 'customer_id'),
        ('cards', 'account_id', 'accounts', 'account_id'),
        ('card_transactions', 'card_id', 'cards', 'card_id'),
        ('employees', 'branch_id', 'branches', 'branch_id'),
        ('loans', 'customer_id', 'customers', 'customer_id'),
        ('loans', 'branch_id', 'branches', 'branch_id'),
        ('loan_payments', 'loan_id', 'loans', 'loan_id'),
        ('support_tickets', 'customer_id', 'customers', 'customer_id'),
        ('transactions', 'account_id', 'accounts', 'account_id')
    ) AS t(child_table, fk_column, parent_table, pk_column)
)
SELECT r.child_table,
       r.fk_column,
       r.parent_table,
       r.pk_column,
       c.data_type AS fk_type,
       p.data_type AS pk_type,
       CASE WHEN c.data_type = p.data_type THEN 'MATCH' ELSE 'MISMATCH' END AS type_check
FROM relationships r
LEFT JOIN information_schema.columns c
       ON c.table_name = r.child_table AND c.column_name = r.fk_column
LEFT JOIN information_schema.columns p
       ON p.table_name = r.parent_table AND p.column_name = r.pk_column
ORDER BY r.child_table, r.fk_column;
