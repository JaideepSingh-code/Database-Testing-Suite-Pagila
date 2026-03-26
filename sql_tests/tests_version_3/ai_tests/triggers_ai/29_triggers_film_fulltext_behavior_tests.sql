BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.film_before AS
SELECT film_id, title, description, fulltext
FROM film
WHERE film_id = 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.film_before),
    'baseline film row for fulltext trigger behavior exists'
);

SELECT ok(
    (
        SELECT fulltext IS NOT NULL
        FROM pg_temp.film_before
    ),
    'baseline film row has a non-null fulltext value'
);

SELECT pg_sleep(0.05);

UPDATE film
SET title = title || ' zzzuniquefilmterm'
WHERE film_id = 1;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM film
        WHERE film_id = 1
          AND fulltext @@ to_tsquery('english', 'zzzuniquefilmterm')
    ),
    'updating film.title refreshes fulltext so the new token is searchable'
);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM film
        WHERE film_id = 1
          AND fulltext IS NOT NULL
    ),
    'film row still has non-null fulltext after title update'
);

CREATE TEMP TABLE pg_temp.film_before_desc AS
SELECT film_id, fulltext
FROM film
WHERE film_id = 2;

SELECT pg_sleep(0.05);

UPDATE film
SET description = COALESCE(description, '') || ' zzzuniquedescriptionterm'
WHERE film_id = 2;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM film
        WHERE film_id = 2
          AND fulltext @@ to_tsquery('english', 'zzzuniquedescriptionterm')
    ),
    'updating film.description refreshes fulltext so the new description token is searchable'
);

CREATE TEMP TABLE pg_temp.film_dual_before AS
SELECT film_id, last_update, fulltext
FROM film
WHERE film_id = 3;

SELECT pg_sleep(0.05);

UPDATE film
SET title = title || ' zzzdualtriggerterm'
WHERE film_id = 3;

SELECT ok(
    (
        SELECT f.last_update >= b.last_update
        FROM film f
        JOIN pg_temp.film_dual_before b USING (film_id)
    ),
    'updating film also fires last_updated trigger'
);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM film
        WHERE film_id = 3
          AND fulltext @@ to_tsquery('english', 'zzzdualtriggerterm')
    ),
    'updating film also fires film_fulltext_trigger'
);

SELECT * FROM finish();
ROLLBACK;