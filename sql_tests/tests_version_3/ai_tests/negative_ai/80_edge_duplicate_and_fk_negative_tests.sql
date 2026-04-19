BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT throws_ok(
    $$
    INSERT INTO film_category (film_id, category_id)
    SELECT film_id, category_id
    FROM film_category
    ORDER BY film_id, category_id
    LIMIT 1
    $$,
    '23505',
    'duplicate key value violates unique constraint "film_category_pkey"',
    'film_category insert fails on duplicate composite primary key'
);

SELECT throws_ok(
    $$
    INSERT INTO film_actor (actor_id, film_id)
    SELECT actor_id, film_id
    FROM film_actor
    ORDER BY actor_id, film_id
    LIMIT 1
    $$,
    '23505',
    'duplicate key value violates unique constraint "film_actor_pkey"',
    'film_actor insert fails on duplicate composite primary key'
);

SELECT throws_ok(
    $$
    UPDATE inventory
    SET film_id = -1
    WHERE inventory_id = (SELECT inventory_id FROM inventory ORDER BY inventory_id LIMIT 1)
    $$,
    '23503',
    'insert or update on table "inventory" violates foreign key constraint "inventory_film_id_fkey"',
    'inventory update fails when film_id is set to an invalid foreign key'
);

SELECT throws_ok(
    $$
    UPDATE inventory
    SET store_id = -1
    WHERE inventory_id = (SELECT inventory_id FROM inventory ORDER BY inventory_id LIMIT 1)
    $$,
    '23503',
    'insert or update on table "inventory" violates foreign key constraint "inventory_store_id_fkey"',
    'inventory update fails when store_id is set to an invalid foreign key'
);

SELECT throws_ok(
    $$
    INSERT INTO staff (first_name, last_name, address_id, store_id, active, username)
    VALUES ('Bad', 'Staff', -1, (SELECT store_id FROM store ORDER BY store_id LIMIT 1), true, 'badstaffedge')
    $$,
    '23503',
    'insert or update on table "staff" violates foreign key constraint "staff_address_id_fkey"',
    'staff insert fails when address_id is invalid'
);

SELECT * FROM finish();
ROLLBACK;