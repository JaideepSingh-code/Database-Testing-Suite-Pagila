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

SELECT is(pg_temp.count_constraints('public', 'actor', 'p'), 1, 'actor has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'actor', 'actor_pkey'),
          'PRIMARY KEY (actor_id)',
          'actor primary key is on actor_id');

SELECT is(pg_temp.count_constraints('public', 'address', 'p'), 1, 'address has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'address', 'address_pkey'),
          'PRIMARY KEY (address_id)',
          'address primary key is on address_id');

SELECT is(pg_temp.count_constraints('public', 'category', 'p'), 1, 'category has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'category', 'category_pkey'),
          'PRIMARY KEY (category_id)',
          'category primary key is on category_id');

SELECT is(pg_temp.count_constraints('public', 'city', 'p'), 1, 'city has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'city', 'city_pkey'),
          'PRIMARY KEY (city_id)',
          'city primary key is on city_id');

SELECT is(pg_temp.count_constraints('public', 'country', 'p'), 1, 'country has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'country', 'country_pkey'),
          'PRIMARY KEY (country_id)',
          'country primary key is on country_id');

SELECT is(pg_temp.count_constraints('public', 'customer', 'p'), 1, 'customer has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'customer', 'customer_pkey'),
          'PRIMARY KEY (customer_id)',
          'customer primary key is on customer_id');

SELECT is(pg_temp.count_constraints('public', 'film', 'p'), 1, 'film has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'film', 'film_pkey'),
          'PRIMARY KEY (film_id)',
          'film primary key is on film_id');

SELECT is(pg_temp.count_constraints('public', 'film_actor', 'p'), 1, 'film_actor has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'film_actor', 'film_actor_pkey'),
          'PRIMARY KEY (actor_id, film_id)',
          'film_actor primary key is the expected composite key');

SELECT is(pg_temp.count_constraints('public', 'film_category', 'p'), 1, 'film_category has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'film_category', 'film_category_pkey'),
          'PRIMARY KEY (film_id, category_id)',
          'film_category primary key is the expected composite key');

SELECT is(pg_temp.count_constraints('public', 'inventory', 'p'), 1, 'inventory has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'inventory', 'inventory_pkey'),
          'PRIMARY KEY (inventory_id)',
          'inventory primary key is on inventory_id');

SELECT is(pg_temp.count_constraints('public', 'language', 'p'), 1, 'language has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'language', 'language_pkey'),
          'PRIMARY KEY (language_id)',
          'language primary key is on language_id');

SELECT is(pg_temp.count_constraints('public', 'rental', 'p'), 1, 'rental has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'rental', 'rental_pkey'),
          'PRIMARY KEY (rental_id)',
          'rental primary key is on rental_id');

SELECT is(pg_temp.count_constraints('public', 'staff', 'p'), 1, 'staff has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'staff', 'staff_pkey'),
          'PRIMARY KEY (staff_id)',
          'staff primary key is on staff_id');

SELECT is(pg_temp.count_constraints('public', 'store', 'p'), 1, 'store has exactly one primary key');
SELECT is(pg_temp.constraint_def('public', 'store', 'store_pkey'),
          'PRIMARY KEY (store_id)',
          'store primary key is on store_id');

SELECT is(pg_temp.count_constraints('public', 'payment', 'p'), 1, 'payment has exactly one primary key');
SELECT is(
    pg_temp.constraint_def('public', 'payment', 'payment_pkey'),
    'PRIMARY KEY (payment_date, payment_id)',
    'payment parent primary key is the expected partition-compatible composite key'
);

SELECT is(pg_temp.count_constraints('public', 'payment_p2022_01', 'p'), 1,
    'payment_p2022_01 has one primary key constraint');
SELECT is(pg_temp.count_constraints('public', 'payment_p2022_02', 'p'), 1,
    'payment_p2022_02 has one primary key constraint');
SELECT is(pg_temp.count_constraints('public', 'payment_p2022_03', 'p'), 1,
    'payment_p2022_03 has one primary key constraint');
SELECT is(pg_temp.count_constraints('public', 'payment_p2022_04', 'p'), 1,
    'payment_p2022_04 has one primary key constraint');
SELECT is(pg_temp.count_constraints('public', 'payment_p2022_05', 'p'), 1,
    'payment_p2022_05 has one primary key constraint');
SELECT is(pg_temp.count_constraints('public', 'payment_p2022_06', 'p'), 1,
    'payment_p2022_06 has one primary key constraint');
SELECT is(pg_temp.count_constraints('public', 'payment_p2022_07', 'p'), 1,
    'payment_p2022_07 has one primary key constraint');

SELECT * FROM finish();
ROLLBACK;