BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::int
        FROM film
        WHERE rental_rate <= 0
    ),
    0,
    'all films have positive rental_rate'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM film
        WHERE replacement_cost <= 0
    ),
    0,
    'all films have positive replacement_cost'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM film
        WHERE rental_duration <= 0
    ),
    0,
    'all films have positive rental_duration'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM film
        WHERE length IS NULL OR length <= 0
    ),
    0,
    'all films have positive non-null length'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM film f
        LEFT JOIN film_category fc ON fc.film_id = f.film_id
        WHERE fc.film_id IS NULL
    ),
    0,
    'every film belongs to at least one category'
);

SELECT * FROM finish();
ROLLBACK;