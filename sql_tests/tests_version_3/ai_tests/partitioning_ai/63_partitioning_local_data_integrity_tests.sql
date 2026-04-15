BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_01
        WHERE payment_date < '2022-01-01 00:00:00+00'::timestamptz
           OR payment_date >= '2022-02-01 00:00:00+00'::timestamptz
    ),
    0,
    'payment_p2022_01 contains no out-of-range rows'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_07
        WHERE payment_date < '2022-07-01 01:00:00+01'::timestamptz
           OR payment_date >= '2022-08-01 01:00:00+01'::timestamptz
    ),
    0,
    'payment_p2022_07 contains no out-of-range rows'
);

SELECT ok(
    (
        SELECT count(DISTINCT payment_id) = count(*)
        FROM payment
    ),
    'payment_id values are unique across the full partitioned payment table'
);

SELECT * FROM finish();
ROLLBACK;