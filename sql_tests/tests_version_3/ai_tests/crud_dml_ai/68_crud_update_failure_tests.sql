BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT throws_ok(
    $$
    UPDATE customer
    SET store_id = -99999
    WHERE customer_id = (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 1)
    $$,
    '23503',
    'insert or update on table "customer" violates foreign key constraint "customer_store_id_fkey"',
    'customer update fails for invalid store foreign key'
);

SELECT throws_ok(
    $$
    UPDATE film
    SET release_year = 10000
    WHERE film_id = (SELECT film_id FROM film ORDER BY film_id LIMIT 1)
    $$,
    '23514',
    'value for domain year violates check constraint "year_check"',
    'film update fails for invalid release_year'
);

SELECT * FROM finish();
ROLLBACK;