BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT throws_ok(
    $$
    DELETE FROM city
    WHERE city_id = (SELECT city_id FROM city ORDER BY city_id LIMIT 1)
    $$,
    '23503',
    'update or delete on table "city" violates foreign key constraint "address_city_id_fkey" on table "address"',
    'referenced city delete fails'
);

SELECT throws_ok(
    $$
    DELETE FROM customer
    WHERE customer_id = (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 1)
    $$,
    '23503',
    'update or delete on table "customer" violates foreign key constraint "payment_p2022_01_customer_id_fkey" on table "payment_p2022_01"',
    'referenced customer delete fails'
);

SELECT throws_ok(
    $$
    DELETE FROM film
    WHERE film_id = (
        SELECT fa.film_id
        FROM film_actor fa
        LIMIT 1
    )
    $$,
    '23503',
    'update or delete on table "film" violates foreign key constraint "film_actor_film_id_fkey" on table "film_actor"',
    'referenced film delete fails'
);

SELECT * FROM finish();
ROLLBACK;