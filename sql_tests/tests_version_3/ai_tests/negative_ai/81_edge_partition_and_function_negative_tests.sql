BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT throws_ok(
    $$
    INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
    VALUES (
        (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 1),
        (SELECT staff_id FROM staff ORDER BY staff_id LIMIT 1),
        (SELECT rental_id FROM rental ORDER BY rental_id LIMIT 1),
        9.99,
        '2022-08-01 01:00:00+01'::timestamptz
    )
    $$,
    '23514',
    'no partition of relation "payment" found for row',
    'payment insert fails exactly at the exclusive upper bound beyond the last partition'
);

SELECT throws_ok(
    $$
    INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
    VALUES (
        (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 1),
        (SELECT staff_id FROM staff ORDER BY staff_id LIMIT 1),
        (SELECT rental_id FROM rental ORDER BY rental_id LIMIT 1),
        9.99,
        '2021-01-01 00:00:00+00'::timestamptz
    )
    $$,
    '23514',
    'no partition of relation "payment" found for row',
    'payment insert fails far before the partitioned range'
);

INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
VALUES (
    (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 1),
    (SELECT staff_id FROM staff ORDER BY staff_id LIMIT 1),
    (SELECT rental_id FROM rental ORDER BY rental_id LIMIT 1),
    8.88,
    '2022-02-01 00:00:00+00'::timestamptz
);

SELECT is(
    (SELECT count(*)::int FROM payment_p2022_02 WHERE amount = 8.88 AND payment_date = '2022-02-01 00:00:00+00'::timestamptz),
    1,
    'payment insert succeeds exactly on a valid lower partition boundary'
);

SELECT is(
    public.last_day(NULL::timestamptz),
    NULL,
    'last_day returns null on null input'
);

SELECT is(
    public._group_concat(NULL, NULL),
    NULL,
    '_group_concat returns null when both inputs are null'
);

SELECT is(
    public.inventory_held_by_customer(-1),
    NULL,
    'inventory_held_by_customer returns null for a nonexistent inventory_id'
);

SELECT is(
    public.inventory_in_stock(-1),
    true,
    'inventory_in_stock returns true for a nonexistent inventory_id because there are no blocking rental rows'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM public.film_in_stock(-1, -1)
    ),
    0,
    'film_in_stock returns an empty set for a nonexistent film/store combination'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM public.film_not_in_stock(-1, -1)
    ),
    0,
    'film_not_in_stock returns an empty set for a nonexistent film/store combination'
);

SELECT throws_ok(
    $$ SELECT * FROM public.rewards_report(0, 10.00) $$,
    'P0001',
    'Minimum monthly purchases parameter must be > 0',
    'rewards_report rejects zero minimum purchase count'
);

SELECT throws_ok(
    $$ SELECT * FROM public.rewards_report(1, 0.00) $$,
    'P0001',
    'Minimum monthly dollar amount purchased parameter must be > $0.00',
    'rewards_report rejects zero dollar threshold'
);

SELECT * FROM finish();
ROLLBACK;