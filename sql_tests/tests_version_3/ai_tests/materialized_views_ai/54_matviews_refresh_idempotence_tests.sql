BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

REFRESH MATERIALIZED VIEW public.rental_by_category;

CREATE TEMP TABLE pg_temp.mv_after_first_refresh AS
SELECT category, total_sales
FROM public.rental_by_category
ORDER BY category;

REFRESH MATERIALIZED VIEW public.rental_by_category;

SELECT is(
    (
        SELECT json_agg(row_to_json(t) ORDER BY category)::text
        FROM (
            SELECT category, total_sales
            FROM public.rental_by_category
            ORDER BY category
        ) t
    ),
    (
        SELECT json_agg(row_to_json(t) ORDER BY category)::text
        FROM (
            SELECT category, total_sales
            FROM pg_temp.mv_after_first_refresh
            ORDER BY category
        ) t
    ),
    'repeated refresh without further changes is idempotent'
);

SELECT * FROM finish();
ROLLBACK;