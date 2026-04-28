BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.store_manual AS
SELECT
    (ci.city || ',' || co.country) AS store,
    (m.first_name || ' ' || m.last_name) AS manager,
    sum(p.amount) AS total_sales
FROM payment p
JOIN rental r ON p.rental_id = r.rental_id
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN store s ON i.store_id = s.store_id
JOIN address a ON s.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id
JOIN country co ON ci.country_id = co.country_id
JOIN staff m ON s.manager_staff_id = m.staff_id
GROUP BY 1,2;

SELECT is(
    (SELECT count(*)::int FROM sales_by_store),
    (SELECT count(*)::int FROM pg_temp.store_manual),
    'sales_by_store row count matches manual query'
);

SELECT is(
    (
        SELECT sum(total_sales)::numeric
        FROM sales_by_store
    ),
    (
        SELECT sum(total_sales)::numeric
        FROM pg_temp.store_manual
    ),
    'sales_by_store total matches manual total'
);

SELECT is(
    (
        SELECT sum(total_sales)::numeric
        FROM sales_by_store
    ),
    (
        SELECT sum(amount)::numeric
        FROM payment
    ),
    'sales_by_store total equals total payments'
);

SELECT * FROM finish();
ROLLBACK;