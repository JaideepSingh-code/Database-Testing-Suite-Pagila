BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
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

CREATE OR REPLACE FUNCTION pg_temp.parent_name_of(p_schema text, p_rel text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pn.nspname || '.' || pc.relname
    FROM pg_inherits i
    JOIN pg_class child      ON child.oid = i.inhrelid
    JOIN pg_namespace childn ON childn.oid = child.relnamespace
    JOIN pg_class pc         ON pc.oid = i.inhparent
    JOIN pg_namespace pn     ON pn.oid = pc.relnamespace
    WHERE childn.nspname = p_schema
      AND child.relname = p_rel;
$$;

SELECT is(pg_temp.relkind_of('public', 'payment_p2022_01')::text, 'r',
    'payment_p2022_01 exists as a regular child table');
SELECT is(pg_temp.parent_name_of('public', 'payment_p2022_01'),
    'public.payment',
    'payment_p2022_01 is attached to public.payment');

SELECT is(pg_temp.relkind_of('public', 'payment_p2022_02')::text, 'r',
    'payment_p2022_02 exists as a regular child table');
SELECT is(pg_temp.parent_name_of('public', 'payment_p2022_02'),
    'public.payment',
    'payment_p2022_02 is attached to public.payment');

SELECT is(pg_temp.relkind_of('public', 'payment_p2022_03')::text, 'r',
    'payment_p2022_03 exists as a regular child table');
SELECT is(pg_temp.parent_name_of('public', 'payment_p2022_03'),
    'public.payment',
    'payment_p2022_03 is attached to public.payment');

SELECT is(pg_temp.relkind_of('public', 'payment_p2022_04')::text, 'r',
    'payment_p2022_04 exists as a regular child table');
SELECT is(pg_temp.parent_name_of('public', 'payment_p2022_04'),
    'public.payment',
    'payment_p2022_04 is attached to public.payment');

SELECT is(pg_temp.relkind_of('public', 'payment_p2022_05')::text, 'r',
    'payment_p2022_05 exists as a regular child table');
SELECT is(pg_temp.parent_name_of('public', 'payment_p2022_05'),
    'public.payment',
    'payment_p2022_05 is attached to public.payment');

SELECT is(pg_temp.relkind_of('public', 'payment_p2022_06')::text, 'r',
    'payment_p2022_06 exists as a regular child table');
SELECT is(pg_temp.parent_name_of('public', 'payment_p2022_06'),
    'public.payment',
    'payment_p2022_06 is attached to public.payment');

SELECT is(pg_temp.relkind_of('public', 'payment_p2022_07')::text, 'r',
    'payment_p2022_07 exists as a regular child table');
SELECT is(pg_temp.parent_name_of('public', 'payment_p2022_07'),
    'public.payment',
    'payment_p2022_07 is attached to public.payment');

SELECT * FROM finish();
ROLLBACK;