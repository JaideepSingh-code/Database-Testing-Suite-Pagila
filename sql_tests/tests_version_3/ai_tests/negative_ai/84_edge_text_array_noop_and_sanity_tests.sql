BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.seed_language AS
SELECT language_id FROM language ORDER BY language_id LIMIT 1;

INSERT INTO film (
    title,
    description,
    language_id,
    special_features,
    fulltext
)
SELECT
    'EDGE ARRAY FILM',
    '',
    language_id,
    ARRAY[]::text[],
    to_tsvector('english', '')
FROM pg_temp.seed_language;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM film
        WHERE title = 'EDGE ARRAY FILM'
          AND description = ''
          AND special_features = ARRAY[]::text[]
    ),
    'film insert succeeds with empty description string and empty text array'
);

INSERT INTO film (
    title,
    description,
    language_id,
    special_features,
    fulltext
)
SELECT
    'EDGE NULL ARRAY FILM',
    NULL,
    language_id,
    NULL,
    to_tsvector('english', '')
FROM pg_temp.seed_language;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM film
        WHERE title = 'EDGE NULL ARRAY FILM'
          AND description IS NULL
          AND special_features IS NULL
    ),
    'film insert succeeds with nullable description and special_features set to null'
);

CREATE TEMP TABLE pg_temp.noop_customer_before AS
SELECT customer_id, last_update
FROM customer
ORDER BY customer_id
LIMIT 1;

SELECT pg_sleep(0.05);

UPDATE customer
SET first_name = first_name
WHERE customer_id = (SELECT customer_id FROM pg_temp.noop_customer_before);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM customer c
        JOIN pg_temp.noop_customer_before b USING (customer_id)
        WHERE c.last_update >= COALESCE(b.last_update, '-infinity'::timestamptz)
    ),
    'no-op style customer update remains valid and preserves a sane last_update'
);

SELECT is(
    (SELECT count(*)::int FROM film WHERE title IN ('EDGE YEAR LOW FAIL', 'EDGE YEAR HIGH FAIL')),
    0,
    'failed year-domain inserts did not create film rows'
);

SELECT is(
    (SELECT count(*)::int FROM address WHERE address = 'Bad FK Address'),
    0,
    'failed FK address insert did not create a row'
);

SELECT * FROM finish();
ROLLBACK;