BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.no_inventory_pair AS
SELECT f.film_id, s.store_id
FROM film f
CROSS JOIN store s
LEFT JOIN inventory i
  ON i.film_id = f.film_id
 AND i.store_id = s.store_id
GROUP BY f.film_id, s.store_id
HAVING count(i.inventory_id) = 0
ORDER BY f.film_id, s.store_id
LIMIT 1;

SELECT is(
    (
        SELECT count(*)::int
        FROM public.film_in_stock(
            (SELECT film_id FROM pg_temp.no_inventory_pair),
            (SELECT store_id FROM pg_temp.no_inventory_pair)
        )
    ),
    0,
    'film_in_stock returns empty set when the film/store pair has no inventory'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM public.film_not_in_stock(
            (SELECT film_id FROM pg_temp.no_inventory_pair),
            (SELECT store_id FROM pg_temp.no_inventory_pair)
        )
    ),
    0,
    'film_not_in_stock returns empty set when the film/store pair has no inventory'
);

CREATE TEMP TABLE pg_temp.open_rental_sample AS
SELECT rental_id, inventory_id, customer_id
FROM rental
WHERE return_date IS NULL
ORDER BY rental_id
LIMIT 1;

SELECT is(
    (
        SELECT public.inventory_in_stock(inventory_id)
        FROM pg_temp.open_rental_sample
    ),
    false,
    'inventory_in_stock is false for sampled open rental inventory'
);

SELECT is(
    (
        SELECT public.inventory_held_by_customer(inventory_id)
        FROM pg_temp.open_rental_sample
    ),
    (
        SELECT customer_id
        FROM pg_temp.open_rental_sample
    ),
    'inventory_held_by_customer returns the current customer for sampled open rental'
);

CREATE TEMP TABLE pg_temp.closed_rental_only_sample AS
SELECT inventory_id
FROM rental
GROUP BY inventory_id
HAVING count(*) > 0
   AND bool_and(return_date IS NOT NULL)
ORDER BY inventory_id
LIMIT 1;

SELECT is(
    (
        SELECT public.inventory_held_by_customer(inventory_id)
        FROM pg_temp.closed_rental_only_sample
    ),
    NULL,
    'inventory_held_by_customer returns null for inventory with only closed rentals'
);

SELECT * FROM finish();
ROLLBACK;