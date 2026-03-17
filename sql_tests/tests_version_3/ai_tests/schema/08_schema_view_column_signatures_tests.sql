BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.view_signature(p_schema text, p_rel text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT string_agg(
        a.attname
        || ':' ||
        regexp_replace(pg_catalog.format_type(a.atttypid, a.atttypmod), '^public\.', ''),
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
    pg_temp.view_signature('public', 'actor_info'),
    'actor_id:integer,first_name:text,last_name:text,film_info:text',
    'actor_info view column definitions are correct'
);

SELECT is(
    pg_temp.view_signature('public', 'customer_list'),
    'id:integer,name:text,address:text,zip code:text,phone:text,city:text,country:text,notes:text,sid:integer',
    'customer_list view column definitions are correct'
);

SELECT is(
    pg_temp.view_signature('public', 'film_list'),
    'fid:integer,title:text,description:text,category:text,price:numeric(4,2),length:smallint,rating:mpaa_rating,actors:text',
    'film_list view column definitions are correct'
);

SELECT is(
    pg_temp.view_signature('public', 'nicer_but_slower_film_list'),
    'fid:integer,title:text,description:text,category:text,price:numeric(4,2),length:smallint,rating:mpaa_rating,actors:text',
    'nicer_but_slower_film_list view column definitions are correct'
);

SELECT is(
    pg_temp.view_signature('public', 'sales_by_film_category'),
    'category:text,total_sales:numeric',
    'sales_by_film_category view column definitions are correct'
);

SELECT is(
    pg_temp.view_signature('public', 'sales_by_store'),
    'store:text,manager:text,total_sales:numeric',
    'sales_by_store view column definitions are correct'
);

SELECT is(
    pg_temp.view_signature('public', 'staff_list'),
    'id:integer,name:text,address:text,zip code:text,phone:text,city:text,country:text,sid:integer',
    'staff_list view column definitions are correct'
);

SELECT is(
    pg_temp.view_signature('public', 'rental_by_category'),
    'category:text,total_sales:numeric',
    'rental_by_category materialized view column definitions are correct'
);

SELECT * FROM finish();
ROLLBACK;