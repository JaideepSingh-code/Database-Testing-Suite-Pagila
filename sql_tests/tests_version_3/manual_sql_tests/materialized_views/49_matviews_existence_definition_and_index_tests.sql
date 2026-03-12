BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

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

CREATE OR REPLACE FUNCTION pg_temp.view_def(p_schema text, p_view text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT lower(pg_get_viewdef(format('%I.%I', p_schema, p_view)::regclass, true));
$$;

CREATE OR REPLACE FUNCTION pg_temp.has_unique_index(p_schema text, p_rel text, p_index text)
RETURNS boolean
LANGUAGE sql
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM pg_class i
        JOIN pg_index x      ON x.indexrelid = i.oid
        JOIN pg_class t      ON t.oid = x.indrelid
        JOIN pg_namespace n  ON n.oid = t.relnamespace
        WHERE n.nspname = p_schema
          AND t.relname = p_rel
          AND i.relname = p_index
          AND x.indisunique
    );
$$;

CREATE OR REPLACE FUNCTION pg_temp.index_def(p_schema text, p_index text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT lower(pg_get_indexdef(i.oid))
    FROM pg_class i
    JOIN pg_namespace n ON n.oid = i.relnamespace
    WHERE n.nspname = p_schema
      AND i.relname = p_index;
$$;

SELECT is(
    pg_temp.relkind_of('public', 'rental_by_category')::text,
    'm',
    'rental_by_category exists as a materialized view'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%sum(p.amount) as total_sales%',
    'rental_by_category definition aggregates payment amounts into total_sales'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%payment%' AND
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%rental%' AND
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%p.rental_id = r.rental_id%',
    'rental_by_category definition joins payment to rental'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%rental%' AND
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%inventory%' AND
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%r.inventory_id = i.inventory_id%',
    'rental_by_category definition joins rental to inventory'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%inventory%' AND
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%film%' AND
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%i.film_id = f.film_id%',
    'rental_by_category definition joins inventory to film'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%film_category%' AND
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%f.film_id = fc.film_id%',
    'rental_by_category definition joins film to film_category'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%category%' AND
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%fc.category_id = c.category_id%',
    'rental_by_category definition joins film_category to category'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%group by c.name%',
    'rental_by_category groups by category name'
);

SELECT ok(
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%order by (sum(p.amount)) desc%' OR
    COALESCE(pg_temp.view_def('public', 'rental_by_category'), '') LIKE '%order by sum(p.amount) desc%',
    'rental_by_category orders by descending summed sales'
);

SELECT ok(
    pg_temp.has_unique_index('public', 'rental_by_category', 'rental_category'),
    'rental_by_category has the expected unique index rental_category'
);

SELECT ok(
    COALESCE(pg_temp.index_def('public', 'rental_category'), '') LIKE '%unique index rental_category on public.rental_by_category using btree (category)%',
    'rental_category unique index is defined on (category)'
);

SELECT * FROM finish();
ROLLBACK;