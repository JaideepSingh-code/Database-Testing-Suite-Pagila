BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT throws_ok(
    $$ SELECT * FROM public.rewards_report(0, 10.00) $$,
    NULL,
    'Minimum monthly purchases parameter must be > 0',
    'rewards_report rejects zero minimum monthly purchases'
);

SELECT throws_ok(
    $$ SELECT * FROM public.rewards_report(1, 0.00) $$,
    NULL,
    'Minimum monthly dollar amount purchased parameter must be > $0.00',
    'rewards_report rejects zero minimum dollar amount'
);

CREATE TEMP TABLE pg_temp.expected_rewards AS
WITH bounds AS (
    SELECT
        to_date(
            extract(YEAR FROM (CURRENT_DATE - '3 month'::interval))::text || '-' ||
            extract(MONTH FROM (CURRENT_DATE - '3 month'::interval))::text || '-01',
            'YYYY-MM-DD'
        ) AS last_month_start
),
r AS (
    SELECT p.customer_id
    FROM payment p
    CROSS JOIN bounds b
    WHERE DATE(p.payment_date) BETWEEN b.last_month_start AND public.last_day(b.last_month_start)
    GROUP BY p.customer_id
    HAVING SUM(p.amount) > 20.00
       AND COUNT(customer_id) > 1
)
SELECT array_agg(customer_id ORDER BY customer_id) AS customer_ids
FROM r;

SELECT lives_ok(
    $$ SELECT count(*) FROM public.rewards_report(1, 20.00) $$,
    'rewards_report executes successfully for valid parameters'
);

SELECT is(
    (
        SELECT array_agg(customer_id ORDER BY customer_id)
        FROM public.rewards_report(1, 20.00)
    ),
    (
        SELECT customer_ids FROM pg_temp.expected_rewards
    ),
    'rewards_report returns the expected customer IDs for valid parameters'
);

SELECT * FROM finish();
ROLLBACK;