BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (SELECT count(*)::bigint FROM payment),
    (
        SELECT
            (SELECT count(*) FROM payment_p2022_01) +
            (SELECT count(*) FROM payment_p2022_02) +
            (SELECT count(*) FROM payment_p2022_03) +
            (SELECT count(*) FROM payment_p2022_04) +
            (SELECT count(*) FROM payment_p2022_05) +
            (SELECT count(*) FROM payment_p2022_06) +
            (SELECT count(*) FROM payment_p2022_07)
    )::bigint,
    'parent payment row count equals the sum of all partition row counts'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM ONLY payment
    ),
    0::bigint,
    'ONLY payment contains no directly stored rows'
);

SELECT * FROM finish();
ROLLBACK;