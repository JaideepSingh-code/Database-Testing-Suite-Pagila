BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT array_agg(store ORDER BY store)
        FROM sales_by_store
    ),
    (
        SELECT array_agg(store ORDER BY store)
        FROM (
            SELECT ((c.city || ',') || cy.country) AS store
            FROM payment p
            JOIN rental r ON p.rental_id = r.rental_id
            JOIN inventory i ON r.inventory_id = i.inventory_id
            JOIN store s ON i.store_id = s.store_id
            JOIN address a ON s.address_id = a.address_id
            JOIN city c ON a.city_id = c.city_id
            JOIN country cy ON c.country_id = cy.country_id
            GROUP BY ((c.city || ',') || cy.country)
        ) q
    ),
    'sales_by_store store labels match manual grouped query'
);

SELECT is(
    (
        SELECT sum(total_sales)::numeric
        FROM sales_by_store
    ),
    (
        SELECT sum(p.amount)::numeric
        FROM payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN store s ON i.store_id = s.store_id
    ),
    'sales_by_store total_sales reconciles to manual payment totals by sold inventory store'
);

CREATE TEMP TABLE pg_temp.store_sales_sample AS
SELECT store, manager
FROM sales_by_store
ORDER BY total_sales DESC, store
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.store_sales_sample),
    'sales_by_store sample row exists'
);

SELECT is(
    (
        SELECT total_sales
        FROM sales_by_store
        WHERE store = (SELECT store FROM pg_temp.store_sales_sample)
          AND manager = (SELECT manager FROM pg_temp.store_sales_sample)
    ),
    (
        SELECT sum(p.amount)
        FROM payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN store s ON i.store_id = s.store_id
        JOIN address a ON s.address_id = a.address_id
        JOIN city c ON a.city_id = c.city_id
        JOIN country cy ON c.country_id = cy.country_id
        JOIN staff m ON s.manager_staff_id = m.staff_id
        WHERE ((c.city || ',') || cy.country) = (SELECT store FROM pg_temp.store_sales_sample)
          AND ((m.first_name || ' ') || m.last_name) = (SELECT manager FROM pg_temp.store_sales_sample)
    ),
    'sales_by_store total matches manual grouped amount for sampled store/manager row'
);

SELECT * FROM finish();
ROLLBACK;