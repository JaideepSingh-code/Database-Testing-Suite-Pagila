BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::int
        FROM customer_list
        WHERE notes NOT IN ('active', '')
    ),
    0,
    'customer_list never emits unexpected notes values'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM film_list WHERE actors IS NULL $$,
    'film_list handles null-check predicates safely'
);

SELECT lives_ok(
    $$ REFRESH MATERIALIZED VIEW public.rental_by_category $$,
    'rental_by_category can be refreshed safely during edge-case suite'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM rental_by_category
        WHERE category IS NULL
    ),
    0,
    'rental_by_category contains no null category rows after refresh'
);

SELECT throws_ok(
    $$
    DELETE FROM actor
    WHERE actor_id = (SELECT actor_id FROM film_actor ORDER BY actor_id LIMIT 1)
    $$,
    '23503',
    'update or delete on table "actor" violates foreign key constraint "film_actor_actor_id_fkey" on table "film_actor"',
    'delete fails for an actor referenced by film_actor'
);

SELECT throws_ok(
    $$
    DELETE FROM category
    WHERE category_id = (SELECT category_id FROM film_category ORDER BY category_id LIMIT 1)
    $$,
    '23503',
    'update or delete on table "category" violates foreign key constraint "film_category_category_id_fkey" on table "film_category"',
    'delete fails for a category referenced by film_category'
);

SELECT throws_ok(
    $$
    DELETE FROM inventory
    WHERE inventory_id = (SELECT inventory_id FROM rental ORDER BY inventory_id LIMIT 1)
    $$,
    '23503',
    'update or delete on table "inventory" violates foreign key constraint "rental_inventory_id_fkey" on table "rental"',
    'delete fails for inventory referenced by rental'
);

SELECT * FROM finish();
ROLLBACK;