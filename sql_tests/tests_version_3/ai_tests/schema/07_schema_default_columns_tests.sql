BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.defaulted_columns(p_schema text, p_rel text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT string_agg(a.attname, ',' ORDER BY a.attnum)
    FROM pg_attribute a
    JOIN pg_class c      ON c.oid = a.attrelid
    JOIN pg_namespace n  ON n.oid = c.relnamespace
    JOIN pg_attrdef d    ON d.adrelid = a.attrelid AND d.adnum = a.attnum
    WHERE n.nspname = p_schema
      AND c.relname = p_rel
      AND a.attnum > 0
      AND NOT a.attisdropped;
$$;

SELECT is(pg_temp.defaulted_columns('public', 'actor'), 'actor_id,last_update', 'actor defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'address'), 'address_id,last_update', 'address defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'category'), 'category_id,last_update', 'category defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'city'), 'city_id,last_update', 'city defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'country'), 'country_id,last_update', 'country defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'customer'), 'customer_id,activebool,create_date,last_update', 'customer defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'film'), 'film_id,rental_duration,rental_rate,replacement_cost,rating,last_update', 'film defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'film_actor'), 'last_update', 'film_actor defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'film_category'), 'last_update', 'film_category defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'inventory'), 'inventory_id,last_update', 'inventory defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'language'), 'language_id,last_update', 'language defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'payment'), 'payment_id', 'payment parent defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'payment_p2022_01'), 'payment_id', 'payment_p2022_01 defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'payment_p2022_02'), 'payment_id', 'payment_p2022_02 defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'payment_p2022_03'), 'payment_id', 'payment_p2022_03 defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'payment_p2022_04'), 'payment_id', 'payment_p2022_04 defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'payment_p2022_05'), 'payment_id', 'payment_p2022_05 defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'payment_p2022_06'), 'payment_id', 'payment_p2022_06 defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'payment_p2022_07'), 'payment_id', 'payment_p2022_07 defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'rental'), 'rental_id,last_update', 'rental defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'staff'), 'staff_id,active,last_update', 'staff defaulted columns are correct');
SELECT is(pg_temp.defaulted_columns('public', 'store'), 'store_id,last_update', 'store defaulted columns are correct');

SELECT * FROM finish();
ROLLBACK;