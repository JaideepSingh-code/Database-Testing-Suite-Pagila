BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE TEMP TABLE pg_temp.film_store_pairs AS
SELECT DISTINCT film_id, store_id
FROM inventory
LIMIT 25;

SELECT is(
    (
        SELECT count(*)::int
        FROM (
            SELECT fsp.film_id, fsp.store_id,
                   (
                       SELECT count(*) FROM film_in_stock(fsp.film_id, fsp.store_id)
                   ) +
                   (
                       SELECT count(*) FROM film_not_in_stock(fsp.film_id, fsp.store_id)
                   ) AS total,
                   (
                       SELECT count(*) FROM inventory i
                       WHERE i.film_id = fsp.film_id AND i.store_id = fsp.store_id
                   ) AS actual
            FROM pg_temp.film_store_pairs fsp
        ) s
        WHERE total <> actual
    ),
    0,
    'film_in_stock + film_not_in_stock covers all inventory'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM (
            SELECT fsp.film_id, fsp.store_id,
                   (
                       SELECT count(*)
                       FROM (
                           SELECT * FROM film_in_stock(fsp.film_id, fsp.store_id)
                           INTERSECT
                           SELECT * FROM film_not_in_stock(fsp.film_id, fsp.store_id)
                       ) x
                   ) AS overlap
            FROM pg_temp.film_store_pairs fsp
        ) s
        WHERE overlap <> 0
    ),
    0,
    'no overlap between in_stock and not_in_stock'
);

SELECT * FROM finish();
ROLLBACK;