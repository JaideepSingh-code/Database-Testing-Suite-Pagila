BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.film_store_mix AS
SELECT i.film_id, i.store_id
FROM inventory i
GROUP BY i.film_id, i.store_id
HAVING count(*) > 0
ORDER BY i.film_id, i.store_id
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.film_store_mix),
    'dataset contains at least one film/store combination to test stock functions'
);

SELECT is(
    (
        SELECT array_agg(x ORDER BY x)
        FROM public.film_in_stock(
            (SELECT film_id FROM pg_temp.film_store_mix),
            (SELECT store_id FROM pg_temp.film_store_mix)
        ) AS x
    ),
    (
        SELECT array_agg(i.inventory_id ORDER BY i.inventory_id)
        FROM inventory i
        WHERE i.film_id = (SELECT film_id FROM pg_temp.film_store_mix)
          AND i.store_id = (SELECT store_id FROM pg_temp.film_store_mix)
          AND public.inventory_in_stock(i.inventory_id)
    ),
    'film_in_stock returns exactly the inventory IDs that are in stock for the chosen film/store'
);

SELECT is(
    (
        SELECT array_agg(x ORDER BY x)
        FROM public.film_not_in_stock(
            (SELECT film_id FROM pg_temp.film_store_mix),
            (SELECT store_id FROM pg_temp.film_store_mix)
        ) AS x
    ),
    (
        SELECT array_agg(i.inventory_id ORDER BY i.inventory_id)
        FROM inventory i
        WHERE i.film_id = (SELECT film_id FROM pg_temp.film_store_mix)
          AND i.store_id = (SELECT store_id FROM pg_temp.film_store_mix)
          AND NOT public.inventory_in_stock(i.inventory_id)
    ),
    'film_not_in_stock returns exactly the inventory IDs that are not in stock for the chosen film/store'
);

SELECT is(
    (
        SELECT COALESCE(cardinality(array_agg(x ORDER BY x)), 0)
        FROM public.film_in_stock(
            (SELECT film_id FROM pg_temp.film_store_mix),
            (SELECT store_id FROM pg_temp.film_store_mix)
        ) AS x
    )
    +
    (
        SELECT COALESCE(cardinality(array_agg(x ORDER BY x)), 0)
        FROM public.film_not_in_stock(
            (SELECT film_id FROM pg_temp.film_store_mix),
            (SELECT store_id FROM pg_temp.film_store_mix)
        ) AS x
    ),
    (
        SELECT count(*)
        FROM inventory i
        WHERE i.film_id = (SELECT film_id FROM pg_temp.film_store_mix)
          AND i.store_id = (SELECT store_id FROM pg_temp.film_store_mix)
    )::int,
    'film_in_stock and film_not_in_stock partition the inventory IDs for the chosen film/store'
);

CREATE TEMP TABLE pg_temp.film_store_none AS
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

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.film_store_none),
    'dataset contains at least one film/store combination with no inventory'
);

SELECT is(
    (
        SELECT count(*)
        FROM public.film_in_stock(
            (SELECT film_id FROM pg_temp.film_store_none),
            (SELECT store_id FROM pg_temp.film_store_none)
        )
    )::int,
    0,
    'film_in_stock returns no rows when the film/store combination has no inventory'
);

SELECT is(
    (
        SELECT count(*)
        FROM public.film_not_in_stock(
            (SELECT film_id FROM pg_temp.film_store_none),
            (SELECT store_id FROM pg_temp.film_store_none)
        )
    )::int,
    0,
    'film_not_in_stock returns no rows when the film/store combination has no inventory'
);

SELECT * FROM finish();
ROLLBACK;