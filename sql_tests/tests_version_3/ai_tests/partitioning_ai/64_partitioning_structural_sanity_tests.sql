BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::int
        FROM pg_trigger t
        JOIN pg_class c ON c.oid = t.tgrelid
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public'
          AND c.relname = 'payment'
          AND NOT t.tgisinternal
    ),
    0,
    'payment parent has no user triggers'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM pg_constraint c
        JOIN pg_class r ON r.oid = c.conrelid
        JOIN pg_namespace n ON n.oid = r.relnamespace
        WHERE n.nspname = 'public'
          AND r.relname = 'payment'
          AND c.contype = 'f'
    ),
    0,
    'payment parent has no direct FK constraints in this schema'
);

SELECT * FROM finish();
ROLLBACK;