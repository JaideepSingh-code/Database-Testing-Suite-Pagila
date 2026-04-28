BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (SELECT count(*)::int FROM customer_list),
    (SELECT count(*)::int FROM customer),
    'customer_list row count matches customer'
);

SELECT is(
    (SELECT array_agg(id ORDER BY id) FROM customer_list),
    (SELECT array_agg(customer_id ORDER BY customer_id) FROM customer),
    'customer_list IDs match customer IDs'
);

SELECT is(
    (SELECT count(*)::int FROM staff_list),
    (SELECT count(*)::int FROM staff),
    'staff_list row count matches staff'
);

SELECT is(
    (SELECT array_agg(id ORDER BY id) FROM staff_list),
    (SELECT array_agg(staff_id ORDER BY staff_id) FROM staff),
    'staff_list IDs match staff IDs'
);

SELECT * FROM finish();
ROLLBACK;