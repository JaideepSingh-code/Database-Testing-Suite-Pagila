BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.view_def(p_schema text, p_view text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pg_get_viewdef(format('%I.%I', p_schema, p_view)::regclass, true);
$$;

CREATE OR REPLACE FUNCTION pg_temp.relkind_of(p_schema text, p_rel text)
RETURNS "char"
LANGUAGE sql
AS $$
    SELECT c.relkind
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = p_schema
      AND c.relname = p_rel;
$$;

SELECT is(pg_temp.relkind_of('public', 'actor_info')::text, 'v',
    'actor_info exists as a normal view');

SELECT is(pg_temp.relkind_of('public', 'customer_list')::text, 'v',
    'customer_list exists as a normal view');

SELECT is(pg_temp.relkind_of('public', 'film_list')::text, 'v',
    'film_list exists as a normal view');

SELECT is(pg_temp.relkind_of('public', 'nicer_but_slower_film_list')::text, 'v',
    'nicer_but_slower_film_list exists as a normal view');

SELECT is(pg_temp.relkind_of('public', 'sales_by_film_category')::text, 'v',
    'sales_by_film_category exists as a normal view');

SELECT is(pg_temp.relkind_of('public', 'sales_by_store')::text, 'v',
    'sales_by_store exists as a normal view');

SELECT is(pg_temp.relkind_of('public', 'staff_list')::text, 'v',
    'staff_list exists as a normal view');

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'actor_info'), '') ILIKE '%group_concat%',
    'actor_info definition uses group_concat-based aggregation'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'customer_list'), '') ILIKE '%activebool%',
    'customer_list definition references customer.activebool'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'film_list'), '') ILIKE '%group_concat%',
    'film_list definition uses group_concat-based actor aggregation'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'nicer_but_slower_film_list'), '') ILIKE '%substring%',
    'nicer_but_slower_film_list definition uses substring-based name formatting'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'sales_by_film_category'), '') ILIKE '%sum(%amount%',
    'sales_by_film_category definition aggregates payment amounts'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'sales_by_store'), '') ILIKE '%country%',
    'sales_by_store definition references country in store formatting'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'staff_list'), '') ILIKE '%first_name%'
    AND COALESCE(pg_temp.view_def('public', 'staff_list'), '') ILIKE '%last_name%',
    'staff_list definition builds staff name from first_name and last_name'
);

SELECT * FROM finish();
ROLLBACK;