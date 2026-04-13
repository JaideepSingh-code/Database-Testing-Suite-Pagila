BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.route_seed AS
SELECT customer_id, staff_id, rental_id
FROM payment
ORDER BY payment_date, payment_id
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.route_seed),
    'route seed row exists for boundary-routing inserts'
);

INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
SELECT customer_id, staff_id, rental_id, 33.33, '2022-02-01 00:00:00+00'::timestamptz
FROM pg_temp.route_seed;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_02
        WHERE amount = 33.33
          AND payment_date = '2022-02-01 00:00:00+00'::timestamptz
    ),
    1,
    'lower-bound boundary value routes into payment_p2022_02'
);

INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
SELECT customer_id, staff_id, rental_id, 44.44, '2022-04-01 01:00:00+01'::timestamptz
FROM pg_temp.route_seed;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_04
        WHERE amount = 44.44
          AND payment_date = '2022-04-01 01:00:00+01'::timestamptz
    ),
    1,
    'DST-adjusted lower-bound boundary value routes into payment_p2022_04'
);

SELECT throws_ok(
    $$
    INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
    SELECT customer_id, staff_id, rental_id, 99.99, '2021-12-31 23:59:59+00'::timestamptz
    FROM pg_temp.route_seed
    $$,
    NULL,
    'no partition of relation "payment" found for row',
    'insert before the first partition range fails as expected'
);

SELECT throws_ok(
    $$
    INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
    SELECT customer_id, staff_id, rental_id, 100.00, '2022-08-01 01:00:00+01'::timestamptz
    FROM pg_temp.route_seed
    $$,
    NULL,
    'no partition of relation "payment" found for row',
    'insert at the exclusive upper bound beyond the last partition fails as expected'
);

SELECT * FROM finish();
ROLLBACK;