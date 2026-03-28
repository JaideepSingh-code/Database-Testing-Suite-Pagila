BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.inv_no_rentals AS
SELECT i.inventory_id
FROM inventory i
LEFT JOIN rental r ON r.inventory_id = i.inventory_id
GROUP BY i.inventory_id
HAVING count(r.rental_id) = 0
ORDER BY i.inventory_id
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.inv_no_rentals),
    'dataset contains at least one inventory item with no rental history'
);

SELECT is(
    (SELECT public.inventory_in_stock(inventory_id) FROM pg_temp.inv_no_rentals),
    true,
    'inventory_in_stock returns true for inventory with no rental history'
);

CREATE TEMP TABLE pg_temp.inv_open AS
SELECT DISTINCT r.inventory_id
FROM rental r
WHERE r.return_date IS NULL
ORDER BY r.inventory_id
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.inv_open),
    'dataset contains at least one currently checked-out inventory item'
);

SELECT is(
    (SELECT public.inventory_in_stock(inventory_id) FROM pg_temp.inv_open),
    false,
    'inventory_in_stock returns false for inventory with an open rental'
);

CREATE TEMP TABLE pg_temp.inv_closed_only AS
SELECT r.inventory_id
FROM rental r
GROUP BY r.inventory_id
HAVING count(*) > 0
   AND bool_and(r.return_date IS NOT NULL)
ORDER BY r.inventory_id
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.inv_closed_only),
    'dataset contains at least one inventory item with only closed rentals'
);

SELECT is(
    (SELECT public.inventory_in_stock(inventory_id) FROM pg_temp.inv_closed_only),
    true,
    'inventory_in_stock returns true for inventory whose rentals are all closed'
);

SELECT is(
    (
        SELECT public.inventory_held_by_customer(i.inventory_id)
        FROM pg_temp.inv_open i
    ),
    (
        SELECT r.customer_id
        FROM rental r
        WHERE r.inventory_id = (SELECT inventory_id FROM pg_temp.inv_open)
          AND r.return_date IS NULL
        ORDER BY r.rental_id
        LIMIT 1
    ),
    'inventory_held_by_customer returns the correct customer for an open rental'
);

SELECT is(
    (
        SELECT public.inventory_held_by_customer(i.inventory_id)
        FROM pg_temp.inv_closed_only i
    ),
    NULL,
    'inventory_held_by_customer returns null when the inventory is not currently held'
);

SELECT is(
    (
        SELECT public.inventory_held_by_customer(i.inventory_id)
        FROM pg_temp.inv_no_rentals i
    ),
    NULL,
    'inventory_held_by_customer returns null when inventory has never been rented'
);

SELECT * FROM finish();
ROLLBACK;