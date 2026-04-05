BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT ok(
    (
        SELECT count(*) >= 0
        FROM actor_info
        WHERE film_info IS NULL OR film_info IS NOT NULL
    ),
    'actor_info is queryable under null/non-null film_info conditions'
);

SELECT ok(
    (
        SELECT count(*) >= 0
        FROM customer_list
        WHERE "zip code" IS NULL OR "zip code" IS NOT NULL
    ),
    'customer_list is queryable under null/non-null zip code conditions'
);

SELECT ok(
    (
        SELECT count(*) >= 0
        FROM staff_list
        WHERE "zip code" IS NULL OR "zip code" IS NOT NULL
    ),
    'staff_list is queryable under null/non-null zip code conditions'
);

SELECT * FROM finish();
ROLLBACK;