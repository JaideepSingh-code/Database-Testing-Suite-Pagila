BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT array_agg(category ORDER BY category)
        FROM sales_by_film_category
    ),
    (
        SELECT array_agg(category ORDER BY category)
        FROM (
            SELECT c.name AS category
            FROM payment p
            JOIN rental r ON p.rental_id = r.rental_id
            JOIN inventory i ON r.inventory_id = i.inventory_id
            JOIN film f ON i.film_id = f.film_id
            JOIN film_category fc ON f.film_id = fc.film_id
            JOIN category c ON fc.category_id = c.category_id
            GROUP BY c.name
        ) q
    ),
    'sales_by_film_category categories match manual grouped query'
);

SELECT is(
    (
        SELECT sum(total_sales)::numeric
        FROM sales_by_film_category
    ),
    (
        SELECT sum(amount)::numeric
        FROM (
            SELECT p.amount
            FROM payment p
            JOIN rental r ON p.rental_id = r.rental_id
            JOIN inventory i ON r.inventory_id = i.inventory_id
            JOIN film f ON i.film_id = f.film_id
            JOIN film_category fc ON f.film_id = fc.film_id
        ) q
    ),
    'sales_by_film_category total_sales reconciles to manual joined payment totals'
);

CREATE TEMP TABLE pg_temp.category_sales_sample AS
SELECT category
FROM sales_by_film_category
ORDER BY total_sales DESC, category
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.category_sales_sample),
    'sales_by_film_category sample row exists'
);

SELECT is(
    (
        SELECT total_sales
        FROM sales_by_film_category
        WHERE category = (SELECT category FROM pg_temp.category_sales_sample)
    ),
    (
        SELECT sum(p.amount)
        FROM payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
        WHERE c.name = (SELECT category FROM pg_temp.category_sales_sample)
    ),
    'sales_by_film_category total matches manual grouped amount for sampled category'
);

SELECT * FROM finish();
ROLLBACK;