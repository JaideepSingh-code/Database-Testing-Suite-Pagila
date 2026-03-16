BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.col_signature(p_schema text, p_rel text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT string_agg(
        a.attname
        || ':' ||
        regexp_replace(pg_catalog.format_type(a.atttypid, a.atttypmod), '^public\.', '')
        || ':' ||
        CASE WHEN a.attnotnull THEN 'NOT NULL' ELSE 'NULL' END,
        ',' ORDER BY a.attnum
    )
    FROM pg_attribute a
    JOIN pg_class c      ON c.oid = a.attrelid
    JOIN pg_namespace n  ON n.oid = c.relnamespace
    WHERE n.nspname = p_schema
      AND c.relname = p_rel
      AND a.attnum > 0
      AND NOT a.attisdropped;
$$;

SELECT is(
    pg_temp.col_signature('public', 'payment_p2022_01'),
    'payment_id:integer:NOT NULL,customer_id:integer:NOT NULL,staff_id:integer:NOT NULL,rental_id:integer:NOT NULL,amount:numeric(5,2):NOT NULL,payment_date:timestamp with time zone:NOT NULL',
    'payment_p2022_01 column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'payment_p2022_02'),
    'payment_id:integer:NOT NULL,customer_id:integer:NOT NULL,staff_id:integer:NOT NULL,rental_id:integer:NOT NULL,amount:numeric(5,2):NOT NULL,payment_date:timestamp with time zone:NOT NULL',
    'payment_p2022_02 column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'payment_p2022_03'),
    'payment_id:integer:NOT NULL,customer_id:integer:NOT NULL,staff_id:integer:NOT NULL,rental_id:integer:NOT NULL,amount:numeric(5,2):NOT NULL,payment_date:timestamp with time zone:NOT NULL',
    'payment_p2022_03 column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'payment_p2022_04'),
    'payment_id:integer:NOT NULL,customer_id:integer:NOT NULL,staff_id:integer:NOT NULL,rental_id:integer:NOT NULL,amount:numeric(5,2):NOT NULL,payment_date:timestamp with time zone:NOT NULL',
    'payment_p2022_04 column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'payment_p2022_05'),
    'payment_id:integer:NOT NULL,customer_id:integer:NOT NULL,staff_id:integer:NOT NULL,rental_id:integer:NOT NULL,amount:numeric(5,2):NOT NULL,payment_date:timestamp with time zone:NOT NULL',
    'payment_p2022_05 column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'payment_p2022_06'),
    'payment_id:integer:NOT NULL,customer_id:integer:NOT NULL,staff_id:integer:NOT NULL,rental_id:integer:NOT NULL,amount:numeric(5,2):NOT NULL,payment_date:timestamp with time zone:NOT NULL',
    'payment_p2022_06 column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'payment_p2022_07'),
    'payment_id:integer:NOT NULL,customer_id:integer:NOT NULL,staff_id:integer:NOT NULL,rental_id:integer:NOT NULL,amount:numeric(5,2):NOT NULL,payment_date:timestamp with time zone:NOT NULL',
    'payment_p2022_07 column definitions are correct'
);

SELECT * FROM finish();
ROLLBACK;