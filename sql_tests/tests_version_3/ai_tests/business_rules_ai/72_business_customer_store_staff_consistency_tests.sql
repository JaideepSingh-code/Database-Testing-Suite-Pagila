BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (SELECT count(*)::int FROM customer WHERE active IS NULL),
    0,
    'customer.active is fully populated'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM store s
        LEFT JOIN staff st ON st.staff_id = s.manager_staff_id
        WHERE st.staff_id IS NULL
    ),
    0,
    'store manager_staff_id is valid'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM customer c
        LEFT JOIN store s ON s.store_id = c.store_id
        WHERE s.store_id IS NULL
    ),
    0,
    'every customer belongs to valid store'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM staff st
        LEFT JOIN store s ON s.store_id = st.store_id
        WHERE s.store_id IS NULL
    ),
    0,
    'every staff belongs to valid store'
);

SELECT * FROM finish();
ROLLBACK;