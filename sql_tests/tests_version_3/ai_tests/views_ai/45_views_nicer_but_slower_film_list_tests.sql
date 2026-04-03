BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.nicer_sample AS
SELECT fid, category
FROM film_list
ORDER BY fid, category
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.nicer_sample),
    'sample film/category row exists for comparing nicer_but_slower_film_list to film_list'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM nicer_but_slower_film_list
    ),
    (
        SELECT count(*)::int
        FROM film_list
    ),
    'nicer_but_slower_film_list has the same row count as film_list'
);

SELECT is(
    (
        SELECT array_agg((fid::text || '|' || category) ORDER BY fid, category)
        FROM nicer_but_slower_film_list
    ),
    (
        SELECT array_agg((fid::text || '|' || category) ORDER BY fid, category)
        FROM film_list
    ),
    'nicer_but_slower_film_list contains the same film/category pairs as film_list'
);

SELECT is(
    (
        SELECT title
        FROM nicer_but_slower_film_list
        WHERE fid = (SELECT fid FROM pg_temp.nicer_sample)
          AND category = (SELECT category FROM pg_temp.nicer_sample)
        LIMIT 1
    ),
    (
        SELECT title
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.nicer_sample)
          AND category = (SELECT category FROM pg_temp.nicer_sample)
        LIMIT 1
    ),
    'nicer_but_slower_film_list.title matches film_list.title for sampled film/category row'
);

SELECT is(
    (
        SELECT category
        FROM nicer_but_slower_film_list
        WHERE fid = (SELECT fid FROM pg_temp.nicer_sample)
          AND category = (SELECT category FROM pg_temp.nicer_sample)
        LIMIT 1
    ),
    (
        SELECT category
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.nicer_sample)
          AND category = (SELECT category FROM pg_temp.nicer_sample)
        LIMIT 1
    ),
    'nicer_but_slower_film_list.category matches film_list.category for sampled row'
);

SELECT is(
    (
        SELECT price
        FROM nicer_but_slower_film_list
        WHERE fid = (SELECT fid FROM pg_temp.nicer_sample)
          AND category = (SELECT category FROM pg_temp.nicer_sample)
        LIMIT 1
    ),
    (
        SELECT price
        FROM film_list
        WHERE fid = (SELECT fid FROM pg_temp.nicer_sample)
          AND category = (SELECT category FROM pg_temp.nicer_sample)
        LIMIT 1
    ),
    'nicer_but_slower_film_list.price matches film_list.price for sampled row'
);

SELECT ok(
    (
        SELECT actors IS NOT NULL
        FROM nicer_but_slower_film_list
        WHERE fid = (SELECT fid FROM pg_temp.nicer_sample)
          AND category = (SELECT category FROM pg_temp.nicer_sample)
        LIMIT 1
    ),
    'nicer_but_slower_film_list.actors is populated for sampled row'
);

SELECT ok(
    (
        SELECT actors <> ''
        FROM nicer_but_slower_film_list
        WHERE fid = (SELECT fid FROM pg_temp.nicer_sample)
          AND category = (SELECT category FROM pg_temp.nicer_sample)
        LIMIT 1
    ),
    'nicer_but_slower_film_list.actors is not blank for sampled row'
);

SELECT * FROM finish();
ROLLBACK;