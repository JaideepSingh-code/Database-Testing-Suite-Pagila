BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment
        WHERE payment_date >= '2022-01-01 00:00:00+00'::timestamptz
          AND payment_date <  '2022-08-01 01:00:00+01'::timestamptz
    ),
    (SELECT count(*)::int FROM payment),
    'all payment rows lie within the combined declared partition ranges'
);

SELECT is(
    (
        SELECT min(payment_date)
        FROM payment
    ),
    (
        SELECT min(payment_date)
        FROM payment_p2022_01
    ),
    'earliest payment date is in the first partition'
);

SELECT is(
    (
        SELECT max(payment_date)
        FROM payment
    ),
    (
        SELECT max(payment_date)
        FROM payment_p2022_07
    ),
    'latest payment date is in the last partition'
);

SELECT ok(
    (
        SELECT max(payment_date) < '2022-02-01 00:00:00+00'::timestamptz
        FROM payment_p2022_01
    ),
    'all rows in payment_p2022_01 are below its exclusive upper bound'
);

SELECT ok(
    (
        SELECT min(payment_date) >= '2022-02-01 00:00:00+00'::timestamptz
        FROM payment_p2022_02
    ),
    'all rows in payment_p2022_02 are at or above its inclusive lower bound'
);

SELECT ok(
    (
        SELECT max(payment_date) < '2022-03-01 00:00:00+00'::timestamptz
        FROM payment_p2022_02
    ),
    'all rows in payment_p2022_02 are below its exclusive upper bound'
);

SELECT ok(
    (
        SELECT min(payment_date) >= '2022-03-01 00:00:00+00'::timestamptz
        FROM payment_p2022_03
    ),
    'all rows in payment_p2022_03 are at or above its inclusive lower bound'
);

SELECT ok(
    (
        SELECT max(payment_date) < '2022-04-01 01:00:00+01'::timestamptz
        FROM payment_p2022_03
    ),
    'all rows in payment_p2022_03 are below its exclusive upper bound'
);

SELECT ok(
    (
        SELECT min(payment_date) >= '2022-04-01 01:00:00+01'::timestamptz
        FROM payment_p2022_04
    ),
    'all rows in payment_p2022_04 are at or above its inclusive lower bound'
);

SELECT ok(
    (
        SELECT max(payment_date) < '2022-05-01 01:00:00+01'::timestamptz
        FROM payment_p2022_04
    ),
    'all rows in payment_p2022_04 are below its exclusive upper bound'
);

SELECT ok(
    (
        SELECT min(payment_date) >= '2022-05-01 01:00:00+01'::timestamptz
        FROM payment_p2022_05
    ),
    'all rows in payment_p2022_05 are at or above its inclusive lower bound'
);

SELECT ok(
    (
        SELECT max(payment_date) < '2022-06-01 01:00:00+01'::timestamptz
        FROM payment_p2022_05
    ),
    'all rows in payment_p2022_05 are below its exclusive upper bound'
);

SELECT ok(
    (
        SELECT min(payment_date) >= '2022-06-01 01:00:00+01'::timestamptz
        FROM payment_p2022_06
    ),
    'all rows in payment_p2022_06 are at or above its inclusive lower bound'
);

SELECT ok(
    (
        SELECT max(payment_date) < '2022-07-01 01:00:00+01'::timestamptz
        FROM payment_p2022_06
    ),
    'all rows in payment_p2022_06 are below its exclusive upper bound'
);

SELECT ok(
    (
        SELECT min(payment_date) >= '2022-07-01 01:00:00+01'::timestamptz
        FROM payment_p2022_07
    ),
    'all rows in payment_p2022_07 are at or above its inclusive lower bound'
);

SELECT ok(
    (
        SELECT max(payment_date) < '2022-08-01 01:00:00+01'::timestamptz
        FROM payment_p2022_07
    ),
    'all rows in payment_p2022_07 are below its exclusive upper bound'
);

SELECT * FROM finish();
ROLLBACK;