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

SELECT ok(to_regclass('public.actor') IS NOT NULL, 'Table actor exists');
SELECT is(pg_temp.relkind_of('public', 'actor')::text, 'r', 'actor is an ordinary table');

SELECT ok(to_regclass('public.address') IS NOT NULL, 'Table address exists');
SELECT is(pg_temp.relkind_of('public', 'address')::text, 'r', 'address is an ordinary table');

SELECT ok(to_regclass('public.category') IS NOT NULL, 'Table category exists');
SELECT is(pg_temp.relkind_of('public', 'category')::text, 'r', 'category is an ordinary table');

SELECT ok(to_regclass('public.city') IS NOT NULL, 'Table city exists');
SELECT is(pg_temp.relkind_of('public', 'city')::text, 'r', 'city is an ordinary table');

SELECT ok(to_regclass('public.country') IS NOT NULL, 'Table country exists');
SELECT is(pg_temp.relkind_of('public', 'country')::text, 'r', 'country is an ordinary table');

SELECT ok(to_regclass('public.customer') IS NOT NULL, 'Table customer exists');
SELECT is(pg_temp.relkind_of('public', 'customer')::text, 'r', 'customer is an ordinary table');

SELECT ok(to_regclass('public.film') IS NOT NULL, 'Table film exists');
SELECT is(pg_temp.relkind_of('public', 'film')::text, 'r', 'film is an ordinary table');

SELECT ok(to_regclass('public.film_actor') IS NOT NULL, 'Table film_actor exists');
SELECT is(pg_temp.relkind_of('public', 'film_actor')::text, 'r', 'film_actor is an ordinary table');

SELECT ok(to_regclass('public.film_category') IS NOT NULL, 'Table film_category exists');
SELECT is(pg_temp.relkind_of('public', 'film_category')::text, 'r', 'film_category is an ordinary table');

SELECT ok(to_regclass('public.inventory') IS NOT NULL, 'Table inventory exists');
SELECT is(pg_temp.relkind_of('public', 'inventory')::text, 'r', 'inventory is an ordinary table');

SELECT ok(to_regclass('public.language') IS NOT NULL, 'Table language exists');
SELECT is(pg_temp.relkind_of('public', 'language')::text, 'r', 'language is an ordinary table');

SELECT ok(to_regclass('public.payment') IS NOT NULL, 'Table payment exists');
SELECT is(pg_temp.relkind_of('public', 'payment')::text, 'p', 'payment is a partitioned table');

SELECT ok(to_regclass('public.payment_p2022_01') IS NOT NULL, 'Table payment_p2022_01 exists');
SELECT is(pg_temp.relkind_of('public', 'payment_p2022_01')::text, 'r', 'payment_p2022_01 is a child table');

SELECT ok(to_regclass('public.payment_p2022_02') IS NOT NULL, 'Table payment_p2022_02 exists');
SELECT is(pg_temp.relkind_of('public', 'payment_p2022_02')::text, 'r', 'payment_p2022_02 is a child table');

SELECT ok(to_regclass('public.payment_p2022_03') IS NOT NULL, 'Table payment_p2022_03 exists');
SELECT is(pg_temp.relkind_of('public', 'payment_p2022_03')::text, 'r', 'payment_p2022_03 is a child table');

SELECT ok(to_regclass('public.payment_p2022_04') IS NOT NULL, 'Table payment_p2022_04 exists');
SELECT is(pg_temp.relkind_of('public', 'payment_p2022_04')::text, 'r', 'payment_p2022_04 is a child table');

SELECT ok(to_regclass('public.payment_p2022_05') IS NOT NULL, 'Table payment_p2022_05 exists');
SELECT is(pg_temp.relkind_of('public', 'payment_p2022_05')::text, 'r', 'payment_p2022_05 is a child table');

SELECT ok(to_regclass('public.payment_p2022_06') IS NOT NULL, 'Table payment_p2022_06 exists');
SELECT is(pg_temp.relkind_of('public', 'payment_p2022_06')::text, 'r', 'payment_p2022_06 is a child table');

SELECT ok(to_regclass('public.payment_p2022_07') IS NOT NULL, 'Table payment_p2022_07 exists');
SELECT is(pg_temp.relkind_of('public', 'payment_p2022_07')::text, 'r', 'payment_p2022_07 is a child table');

SELECT ok(to_regclass('public.rental') IS NOT NULL, 'Table rental exists');
SELECT is(pg_temp.relkind_of('public', 'rental')::text, 'r', 'rental is an ordinary table');

SELECT ok(to_regclass('public.staff') IS NOT NULL, 'Table staff exists');
SELECT is(pg_temp.relkind_of('public', 'staff')::text, 'r', 'staff is an ordinary table');

SELECT ok(to_regclass('public.store') IS NOT NULL, 'Table store exists');
SELECT is(pg_temp.relkind_of('public', 'store')::text, 'r', 'store is an ordinary table');

SELECT * FROM finish();
ROLLBACK;