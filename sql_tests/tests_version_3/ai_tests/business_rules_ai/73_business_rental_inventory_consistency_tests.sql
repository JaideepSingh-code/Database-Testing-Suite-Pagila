BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::int
        FROM rental
        WHERE return_date IS NOT NULL
          AND return_date < rental_date
    ),
    0,
    'return_date is never before rental_date'
);

SELECT is(
    (SELECT count(*)::int FROM rental WHERE rental_date IS NULL),
    0,
    'all rentals have rental_date'
);

CREATE TEMP TABLE pg_temp.open_inventory AS
SELECT DISTINCT inventory_id
FROM rental
WHERE return_date IS NULL
LIMIT 10;

SELECT is(
    (
        SELECT count(*)::int
        FROM pg_temp.open_inventory oi
        WHERE inventory_in_stock(oi.inventory_id)
    ),
    0,
    'open rentals are not in stock'
);

CREATE TEMP TABLE pg_temp.closed_inventory AS
SELECT inventory_id
FROM rental
GROUP BY inventory_id
HAVING bool_and(return_date IS NOT NULL)
LIMIT 10;

SELECT is(
    (
        SELECT count(*)::int
        FROM pg_temp.closed_inventory ci
        WHERE NOT inventory_in_stock(ci.inventory_id)
    ),
    0,
    'closed rentals are in stock'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM (
            SELECT r.inventory_id, r.customer_id
            FROM rental r
            WHERE r.return_date IS NULL
        ) q
        WHERE inventory_held_by_customer(q.inventory_id) IS DISTINCT FROM q.customer_id
    ),
    0,
    'inventory_held_by_customer matches open rentals'
);

SELECT * FROM finish();
ROLLBACK;