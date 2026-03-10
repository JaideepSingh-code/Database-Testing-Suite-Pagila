BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is((SELECT count(*)::bigint FROM actor), 200::bigint,
    'actor contains the exact expected 200 rows');

SELECT is((SELECT count(*)::bigint FROM country), 109::bigint,
    'country contains the exact expected 109 rows');

SELECT is((SELECT count(*)::bigint FROM city), 600::bigint,
    'city contains the exact expected 600 rows');

SELECT is((SELECT count(*)::bigint FROM address), 603::bigint,
    'address contains the exact expected 603 rows');

SELECT is((SELECT count(*)::bigint FROM category), 16::bigint,
    'category contains the exact expected 16 rows');

SELECT is((SELECT count(*)::bigint FROM store), 500::bigint,
    'store contains the exact expected 500 rows');

SELECT is((SELECT count(*)::bigint FROM customer), 599::bigint,
    'customer contains the exact expected 599 rows');

SELECT is((SELECT count(*)::bigint FROM language), 6::bigint,
    'language contains the exact expected 6 rows');

SELECT is((SELECT count(*)::bigint FROM film), 1000::bigint,
    'film contains the exact expected 1000 rows');

SELECT is((SELECT count(*)::bigint FROM film_actor), 5462::bigint,
    'film_actor contains the exact expected 5462 rows');

SELECT is((SELECT count(*)::bigint FROM film_category), 2367::bigint,
    'film_category contains the exact expected 2367 rows');

SELECT is((SELECT count(*)::bigint FROM inventory), 4581::bigint,
    'inventory contains the exact expected 4581 rows');

SELECT is((SELECT count(*)::bigint FROM staff), 1500::bigint,
    'staff contains the exact expected 1500 rows');

SELECT is((SELECT count(*)::bigint FROM rental), 16044::bigint,
    'rental contains the exact expected 16044 rows');

SELECT is((SELECT count(*)::bigint FROM payment), 16049::bigint,
    'payment parent exposes the exact expected 16049 rows across all partitions');

SELECT is((SELECT count(*)::bigint FROM payment_p2022_01), 723::bigint,
    'payment_p2022_01 contains the exact expected 723 rows');

SELECT is((SELECT count(*)::bigint FROM payment_p2022_02), 2401::bigint,
    'payment_p2022_02 contains the exact expected 2401 rows');

SELECT is((SELECT count(*)::bigint FROM payment_p2022_03), 2713::bigint,
    'payment_p2022_03 contains the exact expected 2713 rows');

SELECT is((SELECT count(*)::bigint FROM payment_p2022_04), 2547::bigint,
    'payment_p2022_04 contains the exact expected 2547 rows');

SELECT is((SELECT count(*)::bigint FROM payment_p2022_05), 2677::bigint,
    'payment_p2022_05 contains the exact expected 2677 rows');

SELECT is((SELECT count(*)::bigint FROM payment_p2022_06), 2654::bigint,
    'payment_p2022_06 contains the exact expected 2654 rows');

SELECT is((SELECT count(*)::bigint FROM payment_p2022_07), 2334::bigint,
    'payment_p2022_07 contains the exact expected 2334 rows');

SELECT is(
    (
        SELECT
            (SELECT count(*) FROM payment_p2022_01) +
            (SELECT count(*) FROM payment_p2022_02) +
            (SELECT count(*) FROM payment_p2022_03) +
            (SELECT count(*) FROM payment_p2022_04) +
            (SELECT count(*) FROM payment_p2022_05) +
            (SELECT count(*) FROM payment_p2022_06) +
            (SELECT count(*) FROM payment_p2022_07)
    )::bigint,
    (SELECT count(*)::bigint FROM payment),
    'sum of partition row counts equals payment parent row count'
);

SELECT * FROM finish();
ROLLBACK;