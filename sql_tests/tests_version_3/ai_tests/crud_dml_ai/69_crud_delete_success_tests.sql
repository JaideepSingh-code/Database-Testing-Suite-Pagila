BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.seed_city AS
SELECT city_id
FROM city
ORDER BY city_id
LIMIT 1;

CREATE TEMP TABLE pg_temp.seed_language AS
SELECT language_id
FROM language
ORDER BY language_id
LIMIT 1;

CREATE TEMP TABLE pg_temp.seed_payment_route AS
SELECT customer_id, staff_id, rental_id
FROM payment
ORDER BY payment_date, payment_id
LIMIT 1;

INSERT INTO address (
    address, district, city_id, postal_code, phone
)
SELECT
    'CRUD DELETE ADDRESS',
    'Ontario',
    city_id,
    'Z9Z9Z9',
    '999-999-9999'
FROM pg_temp.seed_city;

DELETE FROM address
WHERE address = 'CRUD DELETE ADDRESS';

SELECT is(
    (
        SELECT count(*)::int
        FROM address
        WHERE address = 'CRUD DELETE ADDRESS'
    ),
    0,
    'isolated address delete succeeds'
);

INSERT INTO film (
    title, description, release_year, language_id, rental_duration,
    rental_rate, length, replacement_cost, rating
)
SELECT
    'CRUD DELETE FILM',
    'delete me',
    2022,
    language_id,
    3,
    4.99,
    90,
    19.99,
    'PG'
FROM pg_temp.seed_language;

DELETE FROM film
WHERE title = 'CRUD DELETE FILM';

SELECT is(
    (
        SELECT count(*)::int
        FROM film
        WHERE title = 'CRUD DELETE FILM'
    ),
    0,
    'isolated film delete succeeds'
);

INSERT INTO payment (
    customer_id, staff_id, rental_id, amount, payment_date
)
SELECT
    customer_id,
    staff_id,
    rental_id,
    88.88,
    '2022-07-20 12:00:00+00'::timestamptz
FROM pg_temp.seed_payment_route;

DELETE FROM payment
WHERE amount = 88.88
  AND payment_date = '2022-07-20 12:00:00+00'::timestamptz;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment
        WHERE amount = 88.88
          AND payment_date = '2022-07-20 12:00:00+00'::timestamptz
    ),
    0,
    'payment delete through partitioned parent succeeds'
);

SELECT * FROM finish();
ROLLBACK;