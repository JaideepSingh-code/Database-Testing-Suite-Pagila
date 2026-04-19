BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.seed_language AS
SELECT language_id FROM language ORDER BY language_id LIMIT 1;

CREATE TEMP TABLE pg_temp.seed_store AS
SELECT store_id FROM store ORDER BY store_id LIMIT 1;

CREATE TEMP TABLE pg_temp.seed_city AS
SELECT city_id FROM city ORDER BY city_id LIMIT 1;

INSERT INTO film (title, language_id, release_year, fulltext)
SELECT 'EDGE YEAR LOW OK', language_id, 1901, to_tsvector('english', 'edge year low ok')
FROM pg_temp.seed_language;

SELECT is(
    (SELECT release_year::int FROM film WHERE title = 'EDGE YEAR LOW OK'),
    1901,
    'film insert succeeds at lower year-domain boundary 1901'
);

INSERT INTO film (title, language_id, release_year, fulltext)
SELECT 'EDGE YEAR HIGH OK', language_id, 2155, to_tsvector('english', 'edge year high ok')
FROM pg_temp.seed_language;

SELECT is(
    (SELECT release_year::int FROM film WHERE title = 'EDGE YEAR HIGH OK'),
    2155,
    'film insert succeeds at upper year-domain boundary 2155'
);

SELECT throws_ok(
    $$
    INSERT INTO film (title, language_id, release_year, fulltext)
    VALUES ('EDGE YEAR LOW FAIL', (SELECT language_id FROM language ORDER BY language_id LIMIT 1), 1900, to_tsvector('english','edge'))
    $$,
    '23514',
    'value for domain year violates check constraint "year_check"',
    'film insert fails just below the year-domain lower boundary'
);

SELECT throws_ok(
    $$
    INSERT INTO film (title, language_id, release_year, fulltext)
    VALUES ('EDGE YEAR HIGH FAIL', (SELECT language_id FROM language ORDER BY language_id LIMIT 1), 2156, to_tsvector('english','edge'))
    $$,
    '23514',
    'value for domain year violates check constraint "year_check"',
    'film insert fails just above the year-domain upper boundary'
);

SELECT throws_ok(
    $$
    INSERT INTO customer (store_id, first_name, last_name, address_id)
    VALUES (NULL, 'Null', 'Store', (SELECT address_id FROM address ORDER BY address_id LIMIT 1))
    $$,
    '23502',
    'null value in column "store_id" of relation "customer" violates not-null constraint',
    'customer insert fails when required store_id is null'
);

SELECT throws_ok(
    $$
    INSERT INTO customer (store_id, first_name, last_name, address_id)
    VALUES ((SELECT store_id FROM store ORDER BY store_id LIMIT 1), NULL, 'Last', (SELECT address_id FROM address ORDER BY address_id LIMIT 1))
    $$,
    '23502',
    'null value in column "first_name" of relation "customer" violates not-null constraint',
    'customer insert fails when required first_name is null'
);

SELECT throws_ok(
    $$
    INSERT INTO customer (store_id, first_name, last_name, address_id)
    VALUES ((SELECT store_id FROM store ORDER BY store_id LIMIT 1), 'First', NULL, (SELECT address_id FROM address ORDER BY address_id LIMIT 1))
    $$,
    '23502',
    'null value in column "last_name" of relation "customer" violates not-null constraint',
    'customer insert fails when required last_name is null'
);

INSERT INTO customer (
    store_id,
    first_name,
    last_name,
    email,
    address_id
)
SELECT
    (SELECT store_id FROM pg_temp.seed_store),
    'NULLABLE',
    'EMAIL_OK',
    NULL,
    address_id
FROM address
ORDER BY address_id
LIMIT 1;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM customer
        WHERE first_name = 'NULLABLE'
          AND last_name = 'EMAIL_OK'
          AND email IS NULL
    ),
    'customer insert succeeds with nullable email set to null'
);

INSERT INTO address (
    address,
    address2,
    district,
    city_id,
    postal_code,
    phone
)
SELECT
    'NULLABLE ADDRESS2',
    NULL,
    'Ontario',
    (SELECT city_id FROM pg_temp.seed_city),
    NULL,
    '555-0200';

SELECT ok(
    EXISTS (
        SELECT 1
        FROM address
        WHERE address = 'NULLABLE ADDRESS2'
          AND address2 IS NULL
          AND postal_code IS NULL
    ),
    'address insert succeeds with nullable address2 and postal_code as null'
);

SELECT * FROM finish();
ROLLBACK;