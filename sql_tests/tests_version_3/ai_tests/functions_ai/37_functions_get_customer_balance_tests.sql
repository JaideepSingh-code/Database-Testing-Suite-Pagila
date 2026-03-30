BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.balance_case AS
SELECT c.customer_id,
       max(COALESCE(p.payment_date, r.rental_date, CURRENT_TIMESTAMP)) AS effective_date
FROM customer c
LEFT JOIN rental r  ON r.customer_id = c.customer_id
LEFT JOIN payment p ON p.customer_id = c.customer_id
GROUP BY c.customer_id
ORDER BY c.customer_id
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.balance_case),
    'dataset provides at least one customer/effective-date pair for balance testing'
);

SELECT throws_ok(
    $$
    SELECT public.get_customer_balance(
        (SELECT customer_id FROM pg_temp.balance_case),
        (SELECT effective_date FROM pg_temp.balance_case)
    )
    $$,
    '42883',
    NULL,
    'get_customer_balance currently fails because the provided schema contains an invalid IF(...) call for PostgreSQL'
);

SELECT * FROM finish();
ROLLBACK;