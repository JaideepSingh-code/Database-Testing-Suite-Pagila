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

CREATE OR REPLACE FUNCTION pg_temp.partition_key_def(p_schema text, p_rel text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pg_get_partkeydef(c.oid)
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = p_schema
      AND c.relname = p_rel;
$$;

CREATE OR REPLACE FUNCTION pg_temp.partition_children(p_schema text, p_rel text)
RETURNS text[]
LANGUAGE sql
AS $$
    SELECT array_agg(child.relname ORDER BY child.relname)
    FROM pg_inherits i
    JOIN pg_class parent     ON parent.oid = i.inhparent
    JOIN pg_namespace pn     ON pn.oid = parent.relnamespace
    JOIN pg_class child      ON child.oid = i.inhrelid
    WHERE pn.nspname = p_schema
      AND parent.relname = p_rel;
$$;

SELECT is(
    pg_temp.relkind_of('public', 'payment')::text,
    'p',
    'payment exists as a partitioned table'
);

SELECT is(
    pg_temp.partition_key_def('public', 'payment'),
    'RANGE (payment_date)',
    'payment is partitioned by RANGE (payment_date)'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM pg_inherits i
        JOIN pg_class p  ON p.oid = i.inhparent
        JOIN pg_namespace n ON n.oid = p.relnamespace
        WHERE n.nspname = 'public'
          AND p.relname = 'payment'
    ),
    7,
    'payment has exactly seven attached partitions'
);

SELECT is(
    pg_temp.partition_children('public', 'payment'),
    ARRAY[
        'payment_p2022_01',
        'payment_p2022_02',
        'payment_p2022_03',
        'payment_p2022_04',
        'payment_p2022_05',
        'payment_p2022_06',
        'payment_p2022_07'
    ]::text[],
    'payment has the exact expected partition child set'
);

SELECT * FROM finish();
ROLLBACK;