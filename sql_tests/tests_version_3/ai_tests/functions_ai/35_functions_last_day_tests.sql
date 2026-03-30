BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    public.last_day('2022-01-15 10:00:00+00'::timestamptz),
    DATE '2022-01-31',
    'last_day returns 2022-01-31 for a January timestamp'
);

SELECT is(
    public.last_day('2024-02-11 12:00:00+00'::timestamptz),
    DATE '2024-02-29',
    'last_day handles leap-year February correctly'
);

SELECT is(
    public.last_day('2023-02-11 12:00:00+00'::timestamptz),
    DATE '2023-02-28',
    'last_day handles non-leap-year February correctly'
);

SELECT is(
    public.last_day('2025-12-15 12:00:00+00'::timestamptz),
    DATE '2025-12-31',
    'last_day handles December year-end correctly for an unambiguous mid-month timestamp'
);

SELECT is(
    public.last_day(NULL::timestamptz),
    NULL,
    'last_day returns null for null input because it is STRICT'
);

SELECT * FROM finish();
ROLLBACK;