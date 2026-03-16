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
    pg_temp.col_signature('public', 'actor'),
    'actor_id:integer:NOT NULL,first_name:text:NOT NULL,last_name:text:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'actor column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'address'),
    'address_id:integer:NOT NULL,address:text:NOT NULL,address2:text:NULL,district:text:NOT NULL,city_id:integer:NOT NULL,postal_code:text:NULL,phone:text:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'address column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'category'),
    'category_id:integer:NOT NULL,name:text:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'category column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'city'),
    'city_id:integer:NOT NULL,city:text:NOT NULL,country_id:integer:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'city column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'country'),
    'country_id:integer:NOT NULL,country:text:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'country column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'customer'),
    'customer_id:integer:NOT NULL,store_id:integer:NOT NULL,first_name:text:NOT NULL,last_name:text:NOT NULL,email:text:NULL,address_id:integer:NOT NULL,activebool:boolean:NOT NULL,create_date:date:NOT NULL,last_update:timestamp with time zone:NULL,active:integer:NULL',
    'customer column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'film'),
    'film_id:integer:NOT NULL,title:text:NOT NULL,description:text:NULL,release_year:year:NULL,language_id:integer:NOT NULL,original_language_id:integer:NULL,rental_duration:smallint:NOT NULL,rental_rate:numeric(4,2):NOT NULL,length:smallint:NULL,replacement_cost:numeric(5,2):NOT NULL,rating:mpaa_rating:NULL,last_update:timestamp with time zone:NOT NULL,special_features:text[]:NULL,fulltext:tsvector:NOT NULL',
    'film column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'film_actor'),
    'actor_id:integer:NOT NULL,film_id:integer:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'film_actor column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'film_category'),
    'film_id:integer:NOT NULL,category_id:integer:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'film_category column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'inventory'),
    'inventory_id:integer:NOT NULL,film_id:integer:NOT NULL,store_id:integer:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'inventory column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'language'),
    'language_id:integer:NOT NULL,name:character(20):NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'language column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'payment'),
    'payment_id:integer:NOT NULL,customer_id:integer:NOT NULL,staff_id:integer:NOT NULL,rental_id:integer:NOT NULL,amount:numeric(5,2):NOT NULL,payment_date:timestamp with time zone:NOT NULL',
    'payment parent table column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'rental'),
    'rental_id:integer:NOT NULL,rental_date:timestamp with time zone:NOT NULL,inventory_id:integer:NOT NULL,customer_id:integer:NOT NULL,return_date:timestamp with time zone:NULL,staff_id:integer:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'rental column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'staff'),
    'staff_id:integer:NOT NULL,first_name:text:NOT NULL,last_name:text:NOT NULL,address_id:integer:NOT NULL,email:text:NULL,store_id:integer:NOT NULL,active:boolean:NOT NULL,username:text:NOT NULL,password:text:NULL,last_update:timestamp with time zone:NOT NULL,picture:bytea:NULL',
    'staff column definitions are correct'
);

SELECT is(
    pg_temp.col_signature('public', 'store'),
    'store_id:integer:NOT NULL,manager_staff_id:integer:NOT NULL,address_id:integer:NOT NULL,last_update:timestamp with time zone:NOT NULL',
    'store column definitions are correct'
);

SELECT * FROM finish();
ROLLBACK;