BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

-- address insert success
INSERT INTO address (
    address, district, city_id, postal_code, phone
)
SELECT
    'CRUD SUCCESS ADDRESS',
    'Ontario',
    city_id,
    'A1A1A1',
    '111-111-1111'
FROM city
ORDER BY city_id
LIMIT 1;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM address
        WHERE address = 'CRUD SUCCESS ADDRESS'
    ),
    'valid address insert succeeds'
);

-- customer insert success
INSERT INTO customer (
    store_id, first_name, last_name, email, address_id, activebool
)
SELECT
    (SELECT store_id FROM store LIMIT 1),
    'Crud',
    'Success',
    'crud.success@example.com',
    (SELECT address_id FROM address LIMIT 1),
    true;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM customer
        WHERE email = 'crud.success@example.com'
    ),
    'valid customer insert succeeds'
);

-- film insert success
INSERT INTO film (
    title, description, release_year, language_id, rental_duration,
    rental_rate, length, replacement_cost, rating
)
SELECT
    'CRUD SUCCESS FILM',
    'success insert',
    2022,
    language_id,
    3,
    4.99,
    90,
    19.99,
    'PG'
FROM language
LIMIT 1;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM film
        WHERE title = 'CRUD SUCCESS FILM'
    ),
    'valid film insert succeeds'
);

-- payment insert success (partitioned)
INSERT INTO payment (
    customer_id, staff_id, rental_id, amount, payment_date
)
SELECT
    customer_id,
    staff_id,
    rental_id,
    55.55,
    '2022-07-15 12:00:00+00'::timestamptz
FROM payment
ORDER BY payment_date
LIMIT 1;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM payment
        WHERE amount = 55.55
    ),
    'valid payment insert succeeds'
);

SELECT * FROM finish();
ROLLBACK;