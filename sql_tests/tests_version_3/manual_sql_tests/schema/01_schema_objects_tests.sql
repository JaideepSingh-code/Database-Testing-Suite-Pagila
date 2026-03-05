BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT ok(to_regnamespace('public') IS NOT NULL, 'Schema public exists');

SELECT ok(
    EXISTS (
        SELECT 1
        FROM pg_type t
        JOIN pg_namespace n ON n.oid = t.typnamespace
        WHERE n.nspname = 'public'
          AND t.typname = 'year'
          AND t.typtype = 'd'
    ),
    'Domain public.year exists'
);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM pg_type t
        JOIN pg_namespace n ON n.oid = t.typnamespace
        WHERE n.nspname = 'public'
          AND t.typname = 'bıgınt'
          AND t.typtype = 'd'
    ),
    'Domain public."bıgınt" exists'
);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM pg_type t
        JOIN pg_namespace n ON n.oid = t.typnamespace
        WHERE n.nspname = 'public'
          AND t.typname = 'mpaa_rating'
          AND t.typtype = 'e'
    ),
    'Enum type public.mpaa_rating exists'
);

SELECT ok(
    to_regprocedure('public._group_concat(text,text)') IS NOT NULL,
    'Routine public._group_concat(text,text) exists'
);

SELECT ok(
    to_regprocedure('public.film_in_stock(integer,integer)') IS NOT NULL,
    'Routine public.film_in_stock(integer,integer) exists'
);

SELECT ok(
    to_regprocedure('public.film_not_in_stock(integer,integer)') IS NOT NULL,
    'Routine public.film_not_in_stock(integer,integer) exists'
);

SELECT ok(
    to_regprocedure('public.get_customer_balance(integer,timestamp with time zone)') IS NOT NULL,
    'Routine public.get_customer_balance(integer,timestamptz) exists'
);

SELECT ok(
    to_regprocedure('public.inventory_held_by_customer(integer)') IS NOT NULL,
    'Routine public.inventory_held_by_customer(integer) exists'
);

SELECT ok(
    to_regprocedure('public.inventory_in_stock(integer)') IS NOT NULL,
    'Routine public.inventory_in_stock(integer) exists'
);

SELECT ok(
    to_regprocedure('public.last_day(timestamp with time zone)') IS NOT NULL,
    'Routine public.last_day(timestamptz) exists'
);

SELECT ok(
    to_regprocedure('public.last_updated()') IS NOT NULL,
    'Routine public.last_updated() exists'
);

SELECT ok(
    to_regprocedure('public.rewards_report(integer,numeric)') IS NOT NULL,
    'Routine public.rewards_report(integer,numeric) exists'
);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.proname = 'group_concat'
          AND p.prokind = 'a'
    ),
    'Aggregate public.group_concat(text) exists'
);

SELECT * FROM finish();
ROLLBACK;