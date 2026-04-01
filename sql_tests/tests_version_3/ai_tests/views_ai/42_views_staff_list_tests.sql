BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT array_agg(id ORDER BY id)
        FROM staff_list
    ),
    (
        SELECT array_agg(staff_id ORDER BY staff_id)
        FROM staff
    ),
    'staff_list.id matches staff.staff_id exactly'
);

SELECT is(
    (
        SELECT name
        FROM staff_list
        WHERE id = 0
    ),
    (
        SELECT first_name || ' ' || last_name
        FROM staff
        WHERE staff_id = 0
    ),
    'staff_list.name matches concatenated staff first and last name for sample row'
);

SELECT is(
    (
        SELECT sid
        FROM staff_list
        WHERE id = 0
    ),
    (
        SELECT store_id
        FROM staff
        WHERE staff_id = 0
    ),
    'staff_list.sid matches staff.store_id for sample row'
);

SELECT * FROM finish();
ROLLBACK;