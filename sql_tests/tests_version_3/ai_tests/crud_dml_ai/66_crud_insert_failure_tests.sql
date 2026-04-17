BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT throws_ok(
    $$
    INSERT INTO address (district, city_id, postal_code, phone)
    VALUES ('Ontario', 1, 'A1A1A1', '111-111-1111')
    $$,
    '23502',
    'null value in column "address" of relation "address" violates not-null constraint',
    'address insert fails when required address value is missing'
);

SELECT throws_ok(
    $$
    INSERT INTO address (address, district, city_id, postal_code, phone)
    VALUES ('Bad FK Address', 'Ontario', -99999, 'A1A1A1', '111-111-1111')
    $$,
    '23503',
    'insert or update on table "address" violates foreign key constraint "address_city_id_fkey"',
    'address insert fails for invalid city foreign key'
);

SELECT throws_ok(
    $$
    INSERT INTO customer (store_id, first_name, last_name, email, address_id, activebool)
    VALUES (-99999, 'Bad', 'Customer', 'bad.customer@example.com', 1, true)
    $$,
    '23503',
    'insert or update on table "customer" violates foreign key constraint "customer_store_id_fkey"',
    'customer insert fails for invalid store foreign key'
);

SELECT throws_ok(
    $$
    INSERT INTO film (
        title, description, release_year, language_id, rental_duration,
        rental_rate, length, replacement_cost, rating
    )
    VALUES (
        'BAD FILM YEAR',
        'bad year',
        10000,
        1,
        3,
        4.99,
        90,
        19.99,
        'PG'
    )
    $$,
    '23514',
    'value for domain year violates check constraint "year_check"',
    'film insert fails for invalid release_year'
);

SELECT throws_ok(
    $$
    INSERT INTO film (
        title, description, release_year, language_id, rental_duration,
        rental_rate, length, replacement_cost, rating
    )
    VALUES (
        NULL,
        'null title',
        2022,
        1,
        3,
        4.99,
        90,
        19.99,
        'PG'
    )
    $$,
    '23502',
    'null value in column "title" of relation "film" violates not-null constraint',
    'film insert fails when title is null'
);

SELECT throws_ok(
    $$
    INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
    VALUES (1, 1, 1, 99.99, '2021-12-31 23:59:59+00'::timestamptz)
    $$,
    '23514',
    'no partition of relation "payment" found for row',
    'payment insert fails when payment_date is outside partition range'
);

SELECT * FROM finish();
ROLLBACK;