BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

REFRESH MATERIALIZED VIEW public.rental_by_category;

SELECT is(
    (
        SELECT array_agg(category ORDER BY category)
        FROM public.rental_by_category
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
    'rental_by_category categories match the manual grouped source query'
);

SELECT is(
    (
        SELECT sum(total_sales)::numeric
        FROM public.rental_by_category
    ),
    (
        SELECT sum(p.amount)::numeric
        FROM payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
    ),
    'rental_by_category total_sales sum reconciles to the manual joined payment total'
);

CREATE TEMP TABLE pg_temp.mv_sample AS
SELECT category
FROM public.rental_by_category
ORDER BY total_sales DESC, category
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.mv_sample),
    'rental_by_category has at least one row after refresh'
);

SELECT is(
    (
        SELECT total_sales
        FROM public.rental_by_category
        WHERE category = (SELECT category FROM pg_temp.mv_sample)
    ),
    (
        SELECT sum(p.amount)
        FROM payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
        WHERE c.name = (SELECT category FROM pg_temp.mv_sample)
    ),
    'sample category total in rental_by_category matches manual recomputation'
);

SELECT * FROM finish();
ROLLBACK;