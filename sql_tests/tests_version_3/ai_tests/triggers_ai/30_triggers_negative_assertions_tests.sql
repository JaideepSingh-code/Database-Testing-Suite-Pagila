BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.trigger_exists(
    p_schema text,
    p_table  text,
    p_trigger text
)
RETURNS boolean
LANGUAGE sql
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM pg_trigger t
        JOIN pg_class c      ON c.oid = t.tgrelid
        JOIN pg_namespace n  ON n.oid = c.relnamespace
        WHERE n.nspname = p_schema
          AND c.relname = p_table
          AND t.tgname = p_trigger
          AND NOT t.tgisinternal
    );
$$;

SELECT ok(
    NOT pg_temp.trigger_exists('public', 'payment', 'last_updated'),
    'payment does not have a last_updated trigger in the provided schema'
);

SELECT ok(
    NOT pg_temp.trigger_exists('public', 'payment_p2022_07', 'last_updated'),
    'payment_p2022_07 does not have a last_updated trigger in the provided schema'
);

SELECT ok(
    NOT pg_temp.trigger_exists('public', 'customer_list', 'last_updated'),
    'view customer_list has no user trigger'
);

SELECT * FROM finish();
ROLLBACK;