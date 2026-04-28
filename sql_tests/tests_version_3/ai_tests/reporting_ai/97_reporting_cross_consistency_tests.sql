BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

REFRESH MATERIALIZED VIEW public.rental_by_category;

SELECT is(
    (
        SELECT sum(total_sales)::numeric
        FROM sales_by_film_category
    ),
    (
        SELECT sum(total_sales)::numeric
        FROM rental_by_category
    ),
    'category sales and rental_by_category totals match'
);

SELECT is(
    (
        SELECT array_agg(category ORDER BY category)
        FROM sales_by_film_category
    ),
    (
        SELECT array_agg(category ORDER BY category)
        FROM rental_by_category
    ),
    'category sets match between reports'
);

SELECT ok(
    (SELECT count(*) > 0 FROM customer_list),
    'customer_list not empty'
);

SELECT ok(
    (SELECT count(*) > 0 FROM staff_list),
    'staff_list not empty'
);

SELECT ok(
    (SELECT count(*) > 0 FROM film_list),
    'film_list not empty'
);

SELECT ok(
    (SELECT count(*) > 0 FROM sales_by_store),
    'sales_by_store not empty'
);

SELECT ok(
    (SELECT count(*) > 0 FROM sales_by_film_category),
    'sales_by_film_category not empty'
);

SELECT ok(
    (SELECT count(*) > 0 FROM rental_by_category),
    'rental_by_category not empty'
);

SELECT * FROM finish();
ROLLBACK;