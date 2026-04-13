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
    'route seed row exists for partition-routing inserts'
);

INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
SELECT customer_id, staff_id, rental_id, 11.11, '2022-01-15 12:00:00+00'::timestamptz
FROM pg_temp.route_seed;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_01
        WHERE amount = 11.11
          AND payment_date = '2022-01-15 12:00:00+00'::timestamptz
    ),
    1,
    'insert dated January routes to payment_p2022_01'
);

INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
SELECT customer_id, staff_id, rental_id, 22.22, '2022-03-20 12:00:00+00'::timestamptz
FROM pg_temp.route_seed;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_03
        WHERE amount = 22.22
          AND payment_date = '2022-03-20 12:00:00+00'::timestamptz
    ),
    1,
    'insert dated March routes to payment_p2022_03'
);

INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
SELECT customer_id, staff_id, rental_id, 77.77, '2022-07-15 12:00:00+00'::timestamptz
FROM pg_temp.route_seed;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_07
        WHERE amount = 77.77
          AND payment_date = '2022-07-15 12:00:00+00'::timestamptz
    ),
    1,
    'insert dated July routes to payment_p2022_07'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM payment
        WHERE amount IN (11.11, 22.22, 77.77)
    ),
    3,
    'rows inserted through the partitioned parent are visible through the parent query'
);

SELECT * FROM finish();
ROLLBACK;