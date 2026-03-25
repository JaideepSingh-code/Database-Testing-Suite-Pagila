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

CREATE OR REPLACE FUNCTION pg_temp.trigger_def(
    p_schema text,
    p_table  text,
    p_trigger text
)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pg_get_triggerdef(t.oid)
    FROM pg_trigger t
    JOIN pg_class c      ON c.oid = t.tgrelid
    JOIN pg_namespace n  ON n.oid = c.relnamespace
    WHERE n.nspname = p_schema
      AND c.relname = p_table
      AND t.tgname = p_trigger
      AND NOT t.tgisinternal;
$$;

SELECT ok(
    pg_temp.trigger_exists('public', 'actor', 'last_updated'),
    'last_updated trigger exists on actor'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'actor', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.actor FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'actor last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'address', 'last_updated'),
    'last_updated trigger exists on address'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'address', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.address FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'address last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'category', 'last_updated'),
    'last_updated trigger exists on category'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'category', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.category FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'category last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'city', 'last_updated'),
    'last_updated trigger exists on city'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'city', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.city FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'city last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'country', 'last_updated'),
    'last_updated trigger exists on country'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'country', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.country FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'country last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'customer', 'last_updated'),
    'last_updated trigger exists on customer'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'customer', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.customer FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'customer last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'film', 'last_updated'),
    'last_updated trigger exists on film'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'film', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.film FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'film last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'film_actor', 'last_updated'),
    'last_updated trigger exists on film_actor'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'film_actor', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.film_actor FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'film_actor last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'film_category', 'last_updated'),
    'last_updated trigger exists on film_category'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'film_category', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.film_category FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'film_category last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'inventory', 'last_updated'),
    'last_updated trigger exists on inventory'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'inventory', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.inventory FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'inventory last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'language', 'last_updated'),
    'last_updated trigger exists on language'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'language', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.language FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'language last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'rental', 'last_updated'),
    'last_updated trigger exists on rental'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'rental', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.rental FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'rental last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'staff', 'last_updated'),
    'last_updated trigger exists on staff'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'staff', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.staff FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'staff last_updated trigger definition is correct'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'store', 'last_updated'),
    'last_updated trigger exists on store'
);
SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'store', 'last_updated'), '') LIKE
    'CREATE TRIGGER last_updated BEFORE UPDATE ON public.store FOR EACH ROW EXECUTE FUNCTION last_updated()',
    'store last_updated trigger definition is correct'
);

SELECT * FROM finish();
ROLLBACK;