BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT sum(amount)::numeric
        FROM payment
    ),
    (
        SELECT
            COALESCE((SELECT sum(amount) FROM payment_p2022_01), 0) +
            COALESCE((SELECT sum(amount) FROM payment_p2022_02), 0) +
            COALESCE((SELECT sum(amount) FROM payment_p2022_03), 0) +
            COALESCE((SELECT sum(amount) FROM payment_p2022_04), 0) +
            COALESCE((SELECT sum(amount) FROM payment_p2022_05), 0) +
            COALESCE((SELECT sum(amount) FROM payment_p2022_06), 0) +
            COALESCE((SELECT sum(amount) FROM payment_p2022_07), 0)
    )::numeric,
    'sum(amount) through parent matches explicit sum across partitions'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment
        WHERE payment_date >= '2022-05-01 01:00:00+01'::timestamptz
          AND payment_date <  '2022-06-01 01:00:00+01'::timestamptz
    ),
    (
        SELECT count(*)::bigint
        FROM payment_p2022_05
    ),
    'date-filtered parent query for May range matches payment_p2022_05 exactly'
);

SELECT * FROM finish();
ROLLBACK;