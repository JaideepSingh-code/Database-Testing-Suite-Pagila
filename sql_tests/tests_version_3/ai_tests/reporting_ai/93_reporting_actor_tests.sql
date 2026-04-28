BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (SELECT count(*)::int FROM actor_info),
    (SELECT count(*)::int FROM actor),
    'actor_info row count matches actor'
);

SELECT is(
    (SELECT array_agg(actor_id ORDER BY actor_id) FROM actor_info),
    (SELECT array_agg(actor_id ORDER BY actor_id) FROM actor),
    'actor_info IDs match actor IDs'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM actor_info
        WHERE film_info IS NULL
    ),
    0,
    'actor_info film_info always populated'
);

SELECT * FROM finish();
ROLLBACK;