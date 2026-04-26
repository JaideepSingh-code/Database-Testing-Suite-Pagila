BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT sum(total_sales)::numeric
        FROM sales_by_store
    ),
    (
        SELECT sum(amount)::numeric FROM payment
    ),
    'sales_by_store still reconciles'
);

SELECT is(
    (
        SELECT count(*)::bigint FROM ONLY payment
    ),
    0::bigint,
    'parent payment still empty'
);

SELECT * FROM finish();
ROLLBACK;