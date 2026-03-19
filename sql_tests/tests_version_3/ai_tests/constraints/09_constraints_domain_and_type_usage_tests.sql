BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.domain_check_def(p_schema text, p_domain text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pg_get_constraintdef(c.oid)
    FROM pg_constraint c
    JOIN pg_type t       ON t.oid = c.contypid
    JOIN pg_namespace n  ON n.oid = t.typnamespace
    WHERE n.nspname = p_schema
      AND t.typname = p_domain
      AND c.contype = 'c'
    ORDER BY c.conname
    LIMIT 1;
$$;

SELECT ok(
    EXISTS (
        SELECT 1
        FROM pg_type t
        JOIN pg_namespace n ON n.oid = t.typnamespace
        WHERE n.nspname = 'public'
          AND t.typname = 'year'
          AND t.typtype = 'd'
    ),
    'Domain public.year exists'
);

SELECT ok(
    COALESCE(pg_temp.domain_check_def('public', 'year'), '') LIKE '%CHECK (((VALUE >= 1901) AND (VALUE <= 2155)))%',
    'Domain public.year enforces the expected range check'
);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM pg_type t
        JOIN pg_namespace n ON n.oid = t.typnamespace
        WHERE n.nspname = 'public'
          AND t.typname = 'bıgınt'
          AND t.typtype = 'd'
    ),
    'Domain public."bıgınt" exists'
);

SELECT is(
    pg_temp.domain_check_def('public', 'bıgınt'),
    NULL,
    'Domain public."bıgınt" exists without its own domain-level check constraint'
);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'film'
          AND column_name = 'release_year'
          AND domain_name = 'year'
    ),
    'film.release_year uses the custom year domain'
);

SELECT ok(
    EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'film'
          AND column_name = 'rating'
          AND udt_name = 'mpaa_rating'
    ),
    'film.rating uses the custom mpaa_rating enum'
);

SELECT * FROM finish();
ROLLBACK;