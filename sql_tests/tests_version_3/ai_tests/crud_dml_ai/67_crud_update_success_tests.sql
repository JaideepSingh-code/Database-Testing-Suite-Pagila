BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.customer_target AS
SELECT customer_id, last_update
FROM customer
ORDER BY customer_id
LIMIT 1;

CREATE TEMP TABLE pg_temp.film_target AS
SELECT film_id, title
FROM film
ORDER BY film_id
LIMIT 1;

CREATE TEMP TABLE pg_temp.payment_target AS
SELECT payment_id, payment_date
FROM payment
ORDER BY payment_date, payment_id
LIMIT 1;

UPDATE customer
SET first_name = 'UpdatedCrud',
    last_name  = 'CustomerUpdated'
WHERE customer_id = (SELECT customer_id FROM pg_temp.customer_target);

SELECT is(
    (
        SELECT first_name
        FROM customer
        WHERE customer_id = (SELECT customer_id FROM pg_temp.customer_target)
    ),
    'UpdatedCrud',
    'customer update succeeds'
);

SELECT ok(
    (
        SELECT last_update >= (SELECT last_update FROM pg_temp.customer_target)
        FROM customer
        WHERE customer_id = (SELECT customer_id FROM pg_temp.customer_target)
    ),
    'customer update refreshes last_update'
);

UPDATE film
SET title = 'UPDATED CRUD FILM TITLE'
WHERE film_id = (SELECT film_id FROM pg_temp.film_target);

SELECT is(
    (
        SELECT title
        FROM film
        WHERE film_id = (SELECT film_id FROM pg_temp.film_target)
    ),
    'UPDATED CRUD FILM TITLE',
    'film title update succeeds'
);

SELECT ok(
    (
        SELECT fulltext @@ to_tsquery('updated')
        FROM film
        WHERE film_id = (SELECT film_id FROM pg_temp.film_target)
    ),
    'film fulltext column reflects updated title'
);

UPDATE payment
SET amount = 66.66
WHERE payment_id = (SELECT payment_id FROM pg_temp.payment_target);

SELECT is(
    (
        SELECT amount
        FROM payment
        WHERE payment_id = (SELECT payment_id FROM pg_temp.payment_target)
    ),
    66.66::numeric,
    'payment update through partitioned parent succeeds'
);

SELECT * FROM finish();
ROLLBACK;