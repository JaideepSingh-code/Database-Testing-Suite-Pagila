BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'actor_info'
          AND c.relkind = 'v'
    ),
    'View actor_info exists'
);

SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'customer_list'
          AND c.relkind = 'v'
    ),
    'View customer_list exists'
);

SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'film_list'
          AND c.relkind = 'v'
    ),
    'View film_list exists'
);

SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'nicer_but_slower_film_list'
          AND c.relkind = 'v'
    ),
    'View nicer_but_slower_film_list exists'
);

SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'sales_by_film_category'
          AND c.relkind = 'v'
    ),
    'View sales_by_film_category exists'
);

SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'sales_by_store'
          AND c.relkind = 'v'
    ),
    'View sales_by_store exists'
);

SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'staff_list'
          AND c.relkind = 'v'
    ),
    'View staff_list exists'
);

SELECT ok(
    EXISTS (
        SELECT 1 FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'rental_by_category'
          AND c.relkind = 'm'
    ),
    'Materialized view rental_by_category exists'
);

SELECT * FROM finish();
ROLLBACK;