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
    to_regprocedure('public.last_updated()') IS NOT NULL,
    'Trigger function public.last_updated() exists'
);

SELECT ok(
    COALESCE(pg_get_functiondef(to_regprocedure('public.last_updated()')), '') LIKE '%NEW.last_update = CURRENT_TIMESTAMP;%',
    'last_updated() function sets NEW.last_update = CURRENT_TIMESTAMP'
);

SELECT ok(
    COALESCE(pg_get_functiondef(to_regprocedure('public.last_updated()')), '') LIKE '%RETURN NEW;%',
    'last_updated() function returns NEW'
);

SELECT ok(
    pg_temp.trigger_exists('public', 'film', 'film_fulltext_trigger'),
    'film_fulltext_trigger exists on film'
);

SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'film', 'film_fulltext_trigger'), '') LIKE 'CREATE TRIGGER film_fulltext_trigger BEFORE INSERT OR UPDATE ON public.film FOR EACH ROW EXECUTE FUNCTION tsvector_update_trigger(%',
    'film_fulltext_trigger is BEFORE INSERT OR UPDATE FOR EACH ROW on film'
);

SELECT ok(
    COALESCE(pg_temp.trigger_def('public', 'film', 'film_fulltext_trigger'), '') LIKE '%tsvector_update_trigger(''fulltext'', ''pg_catalog.english'', ''title'', ''description'')%',
    'film_fulltext_trigger uses tsvector_update_trigger on fulltext/title/description with english config'
);

SELECT * FROM finish();
ROLLBACK;