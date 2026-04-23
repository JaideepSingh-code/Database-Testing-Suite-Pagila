BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT ok(
    (
        SELECT count(*) = count(DISTINCT (payment_date, payment_id))
        FROM payment
    ),
    'payment composite identity remains unique'
);

SELECT * FROM finish();
ROLLBACK;