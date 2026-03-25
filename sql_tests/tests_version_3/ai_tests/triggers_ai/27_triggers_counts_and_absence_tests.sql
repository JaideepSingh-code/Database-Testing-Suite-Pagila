BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.trigger_count(
    p_schema text,
    p_table  text
)
RETURNS integer
LANGUAGE sql
AS $$
    SELECT count(*)::int
    FROM pg_trigger t
    JOIN pg_class c      ON c.oid = t.tgrelid
    JOIN pg_namespace n  ON n.oid = c.relnamespace
    WHERE n.nspname = p_schema
      AND c.relname = p_table
      AND NOT t.tgisinternal;
$$;

SELECT is(pg_temp.trigger_count('public', 'actor'), 1, 'actor has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'address'), 1, 'address has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'category'), 1, 'category has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'city'), 1, 'city has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'country'), 1, 'country has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'customer'), 1, 'customer has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'film_actor'), 1, 'film_actor has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'film_category'), 1, 'film_category has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'inventory'), 1, 'inventory has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'language'), 1, 'language has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'rental'), 1, 'rental has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'staff'), 1, 'staff has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'store'), 1, 'store has exactly one user trigger');
SELECT is(pg_temp.trigger_count('public', 'film'), 2, 'film has exactly two user triggers: film_fulltext_trigger and last_updated');

SELECT is(pg_temp.trigger_count('public', 'payment'), 0, 'payment parent has no user triggers');
SELECT is(pg_temp.trigger_count('public', 'payment_p2022_01'), 0, 'payment_p2022_01 has no user triggers');
SELECT is(pg_temp.trigger_count('public', 'payment_p2022_02'), 0, 'payment_p2022_02 has no user triggers');
SELECT is(pg_temp.trigger_count('public', 'payment_p2022_03'), 0, 'payment_p2022_03 has no user triggers');
SELECT is(pg_temp.trigger_count('public', 'payment_p2022_04'), 0, 'payment_p2022_04 has no user triggers');
SELECT is(pg_temp.trigger_count('public', 'payment_p2022_05'), 0, 'payment_p2022_05 has no user triggers');
SELECT is(pg_temp.trigger_count('public', 'payment_p2022_06'), 0, 'payment_p2022_06 has no user triggers');
SELECT is(pg_temp.trigger_count('public', 'payment_p2022_07'), 0, 'payment_p2022_07 has no user triggers');

SELECT * FROM finish();
ROLLBACK;