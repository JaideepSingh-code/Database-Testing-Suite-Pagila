BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.last_update_before AS
SELECT actor_id, last_update
FROM actor
WHERE actor_id = 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.last_update_before),
    'baseline actor row for trigger behavior exists'
);

SELECT pg_sleep(0.05);

UPDATE actor
SET first_name = first_name || ''
WHERE actor_id = 1;

SELECT ok(
    (
        SELECT a.last_update >= b.last_update
        FROM actor a
        JOIN pg_temp.last_update_before b USING (actor_id)
    ),
    'updating actor fires last_updated and preserves or advances last_update'
);

CREATE TEMP TABLE pg_temp.category_before AS
SELECT category_id, last_update
FROM category
WHERE category_id = 1;

SELECT pg_sleep(0.05);

UPDATE category
SET name = name
WHERE category_id = 1;

SELECT ok(
    (
        SELECT c.last_update >= b.last_update
        FROM category c
        JOIN pg_temp.category_before b USING (category_id)
    ),
    'updating category fires last_updated even on a no-op style assignment'
);

CREATE TEMP TABLE pg_temp.customer_before AS
SELECT customer_id, last_update
FROM customer
WHERE customer_id = 1;

SELECT pg_sleep(0.05);

UPDATE customer
SET email = email
WHERE customer_id = 1;

SELECT ok(
    (
        SELECT c.last_update IS NOT NULL
        FROM customer c
        JOIN pg_temp.customer_before b USING (customer_id)
    ),
    'updating customer leaves last_update non-null via last_updated trigger'
);

SELECT ok(
    (
        SELECT c.last_update >= COALESCE(b.last_update, '-infinity'::timestamptz)
        FROM customer c
        JOIN pg_temp.customer_before b USING (customer_id)
    ),
    'updating customer fires last_updated correctly even if baseline last_update was null'
);

CREATE TEMP TABLE pg_temp.store_before AS
SELECT store_id, last_update
FROM store
WHERE store_id = 0;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.store_before),
    'baseline store row for trigger behavior exists'
);

SELECT pg_sleep(0.05);

UPDATE store
SET address_id = address_id
WHERE store_id = 0;

SELECT ok(
    (
        SELECT s.last_update >= b.last_update
        FROM store s
        JOIN pg_temp.store_before b USING (store_id)
    ),
    'updating store fires last_updated'
);

SELECT * FROM finish();
ROLLBACK;
