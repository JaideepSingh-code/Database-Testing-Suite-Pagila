BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT ok(
    (
        SELECT count(*) > 0
        FROM film_list
    ),
    'film_list returns rows'
);

CREATE TEMP TABLE pg_temp.film_list_sample AS
SELECT fid, category
FROM film_list
ORDER BY fid, category
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.film_list_sample),
    'film_list sample row exists'
);

SELECT is(
    (
        SELECT title
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.film_list_sample)
          AND category = (SELECT category FROM pg_temp.film_list_sample)
        LIMIT 1
    ),
    (
        SELECT title
        FROM film
        WHERE film_id = (SELECT fid FROM pg_temp.film_list_sample)
    ),
    'film_list.title matches base film.title for sampled row'
);

SELECT is(
    (
        SELECT description
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.film_list_sample)
          AND category = (SELECT category FROM pg_temp.film_list_sample)
        LIMIT 1
    ),
    (
        SELECT description
        FROM film
        WHERE film_id = (SELECT fid FROM pg_temp.film_list_sample)
    ),
    'film_list.description matches base film.description for sampled row'
);

SELECT is(
    (
        SELECT price
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.film_list_sample)
          AND category = (SELECT category FROM pg_temp.film_list_sample)
        LIMIT 1
    ),
    (
        SELECT rental_rate
        FROM film
        WHERE film_id = (SELECT fid FROM pg_temp.film_list_sample)
    ),
    'film_list.price matches film.rental_rate for sampled row'
);

SELECT is(
    (
        SELECT length
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.film_list_sample)
          AND category = (SELECT category FROM pg_temp.film_list_sample)
        LIMIT 1
    ),
    (
        SELECT length
        FROM film
        WHERE film_id = (SELECT fid FROM pg_temp.film_list_sample)
    ),
    'film_list.length matches film.length for sampled row'
);

SELECT is(
    (
        SELECT rating
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.film_list_sample)
          AND category = (SELECT category FROM pg_temp.film_list_sample)
        LIMIT 1
    ),
    (
        SELECT rating
        FROM film
        WHERE film_id = (SELECT fid FROM pg_temp.film_list_sample)
    ),
    'film_list.rating matches film.rating for sampled row'
);

SELECT is(
    (
        SELECT category
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.film_list_sample)
          AND category = (SELECT category FROM pg_temp.film_list_sample)
        LIMIT 1
    ),
    (
        SELECT category FROM pg_temp.film_list_sample
    ),
    'film_list.category matches sampled category'
);

SELECT ok(
    (
        SELECT actors IS NOT NULL
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.film_list_sample)
          AND category = (SELECT category FROM pg_temp.film_list_sample)
        LIMIT 1
    ),
    'film_list.actors is populated for sampled row'
);

SELECT * FROM finish();
ROLLBACK;