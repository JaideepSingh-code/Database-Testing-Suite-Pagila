BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::int
        FROM store s
        LEFT JOIN staff st ON st.staff_id = s.manager_staff_id
        WHERE st.staff_id IS NULL
    ),
    0,
    'store managers still valid'
);

SELECT ok(
    (
        SELECT count(DISTINCT manager_staff_id) = count(*)
        FROM store
    ),
    'manager ids remain unique'
);

SELECT * FROM finish();
ROLLBACK;