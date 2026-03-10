BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (SELECT count(*)::bigint FROM customer WHERE email IS NULL),
    0::bigint,
    'loaded dataset contains no customers with NULL email values'
);

SELECT is(
    (SELECT count(*)::bigint FROM staff WHERE email IS NULL),
    0::bigint,
    'loaded dataset contains no staff rows with NULL email values'
);

SELECT is(
    (SELECT count(*)::bigint FROM staff WHERE password IS NULL),
    0::bigint,
    'loaded dataset contains no staff rows with NULL password values'
);

SELECT ok(
    (SELECT count(*) > 0 FROM store WHERE store_id = 0),
    'loaded dataset includes store_id 0'
);

SELECT ok(
    (SELECT count(*) > 0 FROM staff WHERE staff_id = 0),
    'loaded dataset includes staff_id 0'
);

SELECT * FROM finish();
ROLLBACK;