BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.constraint_def(p_schema text, p_table text, p_conname text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pg_get_constraintdef(c.oid)
    FROM pg_constraint c
    JOIN pg_class r      ON r.oid = c.conrelid
    JOIN pg_namespace n  ON n.oid = r.relnamespace
    WHERE n.nspname = p_schema
      AND r.relname = p_table
      AND c.conname = p_conname;
$$;

CREATE OR REPLACE FUNCTION pg_temp.count_constraints(p_schema text, p_table text, p_contype "char")
RETURNS integer
LANGUAGE sql
AS $$
    SELECT count(*)::int
    FROM pg_constraint c
    JOIN pg_class r      ON r.oid = c.conrelid
    JOIN pg_namespace n  ON n.oid = r.relnamespace
    WHERE n.nspname = p_schema
      AND r.relname = p_table
      AND c.contype = p_contype;
$$;

SELECT is(
    pg_temp.constraint_def('public', 'store', 'store_manager_staff_id_fkey'),
    NULL,
    'store.manager_staff_id has no declared foreign key in the provided schema'
);

SELECT ok(
    pg_temp.constraint_def('public', 'store', 'store_address_id_fkey') IS NOT NULL,
    'store keeps only address_id as a declared foreign key'
);

SELECT is(pg_temp.count_constraints('public', 'actor', 'f'), 0, 'actor has no foreign keys');
SELECT is(pg_temp.count_constraints('public', 'category', 'f'), 0, 'category has no foreign keys');
SELECT is(pg_temp.count_constraints('public', 'country', 'f'), 0, 'country has no foreign keys');
SELECT is(pg_temp.count_constraints('public', 'language', 'f'), 0, 'language has no foreign keys');

SELECT is(pg_temp.count_constraints('public', 'actor', 'u'), 0, 'actor has no table-level unique constraints');
SELECT is(pg_temp.count_constraints('public', 'film', 'u'), 0, 'film has no table-level unique constraints');
SELECT is(pg_temp.count_constraints('public', 'customer', 'u'), 0, 'customer has no table-level unique constraints');
SELECT is(pg_temp.count_constraints('public', 'payment', 'u'), 0, 'payment has no table-level unique constraints apart from its primary key');

SELECT * FROM finish();
ROLLBACK;