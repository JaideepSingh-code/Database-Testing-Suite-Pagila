BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'last_updated'),
    'last_updated trigger exists'
);

SELECT ok(
    EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'film_fulltext_trigger'),
    'fulltext trigger exists'
);

SELECT is(
    (
        SELECT public.inventory_in_stock(inventory_id)
        FROM rental WHERE return_date IS NULL LIMIT 1
    ),
    false,
    'inventory_in_stock still correct'
);

SELECT * FROM finish();
ROLLBACK;