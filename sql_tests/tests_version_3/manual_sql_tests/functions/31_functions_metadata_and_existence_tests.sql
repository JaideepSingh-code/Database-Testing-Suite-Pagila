BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.proc_lang(p_sig text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT l.lanname
    FROM pg_proc p
    JOIN pg_language l ON l.oid = p.prolang
    WHERE p.oid = to_regprocedure(p_sig);
$$;

CREATE OR REPLACE FUNCTION pg_temp.proc_volatile(p_sig text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT p.provolatile::text
    FROM pg_proc p
    WHERE p.oid = to_regprocedure(p_sig);
$$;

CREATE OR REPLACE FUNCTION pg_temp.proc_is_strict(p_sig text)
RETURNS boolean
LANGUAGE sql
AS $$
    SELECT p.proisstrict
    FROM pg_proc p
    WHERE p.oid = to_regprocedure(p_sig);
$$;

CREATE OR REPLACE FUNCTION pg_temp.proc_is_security_definer(p_sig text)
RETURNS boolean
LANGUAGE sql
AS $$
    SELECT p.prosecdef
    FROM pg_proc p
    WHERE p.oid = to_regprocedure(p_sig);
$$;

CREATE OR REPLACE FUNCTION pg_temp.proc_returns_set(p_sig text)
RETURNS boolean
LANGUAGE sql
AS $$
    SELECT p.proretset
    FROM pg_proc p
    WHERE p.oid = to_regprocedure(p_sig);
$$;

SELECT ok(
    to_regprocedure('public._group_concat(text,text)') IS NOT NULL,
    'Function _group_concat(text,text) exists'
);
SELECT is(pg_temp.proc_lang('public._group_concat(text,text)'), 'sql',
    '_group_concat is an SQL-language function');
SELECT is(pg_temp.proc_volatile('public._group_concat(text,text)'), 'i',
    '_group_concat is IMMUTABLE');
SELECT is(pg_temp.proc_is_strict('public._group_concat(text,text)'), false,
    '_group_concat is not STRICT');

SELECT ok(
    to_regprocedure('public.inventory_in_stock(integer)') IS NOT NULL,
    'Function inventory_in_stock(integer) exists'
);
SELECT is(pg_temp.proc_lang('public.inventory_in_stock(integer)'), 'plpgsql',
    'inventory_in_stock is a PL/pgSQL function');
SELECT is(pg_temp.proc_returns_set('public.inventory_in_stock(integer)'), false,
    'inventory_in_stock is scalar-returning');

SELECT ok(
    to_regprocedure('public.inventory_held_by_customer(integer)') IS NOT NULL,
    'Function inventory_held_by_customer(integer) exists'
);
SELECT is(pg_temp.proc_lang('public.inventory_held_by_customer(integer)'), 'plpgsql',
    'inventory_held_by_customer is a PL/pgSQL function');
SELECT is(pg_temp.proc_returns_set('public.inventory_held_by_customer(integer)'), false,
    'inventory_held_by_customer is scalar-returning');

SELECT ok(
    to_regprocedure('public.film_in_stock(integer,integer)') IS NOT NULL,
    'Function film_in_stock(integer,integer) exists'
);
SELECT is(pg_temp.proc_lang('public.film_in_stock(integer,integer)'), 'sql',
    'film_in_stock is an SQL-language function');
SELECT is(pg_temp.proc_returns_set('public.film_in_stock(integer,integer)'), true,
    'film_in_stock is set-returning');

SELECT ok(
    to_regprocedure('public.film_not_in_stock(integer,integer)') IS NOT NULL,
    'Function film_not_in_stock(integer,integer) exists'
);
SELECT is(pg_temp.proc_lang('public.film_not_in_stock(integer,integer)'), 'sql',
    'film_not_in_stock is an SQL-language function');
SELECT is(pg_temp.proc_returns_set('public.film_not_in_stock(integer,integer)'), true,
    'film_not_in_stock is set-returning');

SELECT ok(
    to_regprocedure('public.get_customer_balance(integer,timestamp with time zone)') IS NOT NULL,
    'Function get_customer_balance(integer,timestamptz) exists'
);
SELECT is(pg_temp.proc_lang('public.get_customer_balance(integer,timestamp with time zone)'), 'plpgsql',
    'get_customer_balance is a PL/pgSQL function');
SELECT is(pg_temp.proc_returns_set('public.get_customer_balance(integer,timestamp with time zone)'), false,
    'get_customer_balance is scalar-returning');

SELECT ok(
    to_regprocedure('public.last_day(timestamp with time zone)') IS NOT NULL,
    'Function last_day(timestamptz) exists'
);
SELECT is(pg_temp.proc_lang('public.last_day(timestamp with time zone)'), 'sql',
    'last_day is an SQL-language function');
SELECT is(pg_temp.proc_volatile('public.last_day(timestamp with time zone)'), 'i',
    'last_day is IMMUTABLE');
SELECT is(pg_temp.proc_is_strict('public.last_day(timestamp with time zone)'), true,
    'last_day is STRICT');

SELECT ok(
    to_regprocedure('public.rewards_report(integer,numeric)') IS NOT NULL,
    'Function rewards_report(integer,numeric) exists'
);
SELECT is(pg_temp.proc_lang('public.rewards_report(integer,numeric)'), 'plpgsql',
    'rewards_report is a PL/pgSQL function');
SELECT is(pg_temp.proc_returns_set('public.rewards_report(integer,numeric)'), true,
    'rewards_report is set-returning');
SELECT is(pg_temp.proc_is_security_definer('public.rewards_report(integer,numeric)'), true,
    'rewards_report is SECURITY DEFINER');

SELECT ok(
    EXISTS (
        SELECT 1
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.proname = 'group_concat'
          AND p.prokind = 'a'
    ),
    'Aggregate group_concat(text) exists'
);

SELECT * FROM finish();
ROLLBACK;