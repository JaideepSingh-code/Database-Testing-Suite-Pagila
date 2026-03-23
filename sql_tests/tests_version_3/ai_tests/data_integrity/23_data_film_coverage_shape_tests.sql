BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film f
        LEFT JOIN film_category fc ON fc.film_id = f.film_id
        WHERE fc.film_id IS NULL
    ),
    0::bigint,
    'every film has at least one category in the loaded data'
);

SELECT ok(
    (
        SELECT count(*) > 0
        FROM film f
        LEFT JOIN film_actor fa ON fa.film_id = f.film_id
        WHERE fa.film_id IS NULL
    ),
    'loaded data intentionally includes some films without actors; test recognizes real dataset shape'
);

SELECT ok(
    (
        SELECT count(*) > 0
        FROM film f
        LEFT JOIN inventory i ON i.film_id = f.film_id
        WHERE i.film_id IS NULL
    ),
    'loaded data intentionally includes some films with no inventory; test recognizes real dataset shape'
);

SELECT * FROM finish();
ROLLBACK;