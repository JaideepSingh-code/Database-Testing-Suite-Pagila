BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

REFRESH MATERIALIZED VIEW public.rental_by_category;

SELECT is(
    (
        SELECT array_agg(category ORDER BY ord)
        FROM (
            SELECT category, row_number() OVER () AS ord
            FROM public.rental_by_category
        ) s
    ),
    (
        SELECT array_agg(category ORDER BY ord)
        FROM (
            SELECT category, row_number() OVER () AS ord
            FROM (
                SELECT c.name AS category, sum(p.amount) AS total_sales
                FROM payment p
                JOIN rental r ON p.rental_id = r.rental_id
                JOIN inventory i ON r.inventory_id = i.inventory_id
                JOIN film f ON i.film_id = f.film_id
                JOIN film_category fc ON f.film_id = fc.film_id
                JOIN category c ON fc.category_id = c.category_id
                GROUP BY c.name
                ORDER BY sum(p.amount) DESC, c.name
            ) q
        ) ordered_q
    ),
    'rental_by_category row order matches the ORDER BY sum(amount) DESC definition'
);

SELECT ok(
    (
        SELECT count(*) = count(DISTINCT category)
        FROM public.rental_by_category
    ),
    'rental_by_category contains one row per category'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM public.rental_by_category
        WHERE category IS NULL
    ),
    0,
    'rental_by_category has no null category values'
);

SELECT * FROM finish();
ROLLBACK;