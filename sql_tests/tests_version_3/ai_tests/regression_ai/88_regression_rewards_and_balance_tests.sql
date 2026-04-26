BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT throws_ok(
    $$ SELECT * FROM public.rewards_report(0, 10.00) $$,
    NULL,
    'Minimum monthly purchases parameter must be > 0',
    'rejects invalid purchase count'
);

SELECT throws_ok(
    $$ SELECT * FROM public.rewards_report(1, 0.00) $$,
    NULL,
    'Minimum monthly dollar amount purchased parameter must be > $0.00',
    'rejects invalid dollar threshold'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM public.rewards_report(1, 20.00) $$,
    'rewards_report executes'
);

SELECT * FROM finish();
ROLLBACK;