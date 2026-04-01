BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT actor_id
        FROM actor_info
        ORDER BY actor_id
        LIMIT 1
    ),
    (
        SELECT actor_id
        FROM actor
        ORDER BY actor_id
        LIMIT 1
    ),
    'actor_info includes actor IDs from actor table'
);

SELECT is(
    (
        SELECT first_name
        FROM actor_info
        WHERE actor_id = 1
    ),
    (
        SELECT first_name
        FROM actor
        WHERE actor_id = 1
    ),
    'actor_info.first_name matches actor.first_name for sample row'
);

SELECT is(
    (
        SELECT last_name
        FROM actor_info
        WHERE actor_id = 1
    ),
    (
        SELECT last_name
        FROM actor
        WHERE actor_id = 1
    ),
    'actor_info.last_name matches actor.last_name for sample row'
);

SELECT ok(
    (
        SELECT film_info IS NOT NULL
        FROM actor_info
        WHERE actor_id = 1
    ),
    'actor_info.film_info is populated for sampled actor'
);

SELECT ok(
    (
        SELECT position(': ' in film_info) > 0
        FROM actor_info
        WHERE actor_id = 1
    ),
    'actor_info.film_info contains category-to-film formatting with colon separator'
);

SELECT * FROM finish();
ROLLBACK;