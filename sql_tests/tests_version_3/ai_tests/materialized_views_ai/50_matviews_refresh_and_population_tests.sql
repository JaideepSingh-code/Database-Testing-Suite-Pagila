BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.is_populated_matview(p_schema text, p_rel text)
RETURNS boolean
LANGUAGE sql
AS $$
    SELECT c.relispopulated
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = p_schema
      AND c.relname = p_rel
      AND c.relkind = 'm';
$$;

SELECT ok(
    pg_temp.is_populated_matview('public', 'rental_by_category') IS NOT NULL,
    'rental_by_category has a readable relispopulated state'
);

SELECT lives_ok(
    $$ REFRESH MATERIALIZED VIEW public.rental_by_category $$,
    'rental_by_category refreshes successfully'
);

SELECT is(
    pg_temp.is_populated_matview('public', 'rental_by_category'),
    true,
    'rental_by_category is populated after refresh'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM public.rental_by_category $$,
    'rental_by_category can be queried after refresh'
);

SELECT * FROM finish();
ROLLBACK;