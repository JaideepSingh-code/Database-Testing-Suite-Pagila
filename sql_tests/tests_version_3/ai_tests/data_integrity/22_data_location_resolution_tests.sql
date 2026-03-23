BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::bigint
        FROM customer cu
        JOIN address a ON a.address_id = cu.address_id
        LEFT JOIN city ci ON ci.city_id = a.city_id
        LEFT JOIN country co ON co.country_id = ci.country_id
        WHERE ci.city_id IS NULL OR co.country_id IS NULL
    ),
    0::bigint,
    'every customer resolves cleanly through address -> city -> country'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM staff st
        JOIN address a ON a.address_id = st.address_id
        LEFT JOIN city ci ON ci.city_id = a.city_id
        LEFT JOIN country co ON co.country_id = ci.country_id
        WHERE ci.city_id IS NULL OR co.country_id IS NULL
    ),
    0::bigint,
    'every staff row resolves cleanly through address -> city -> country'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM store s
        JOIN address a ON a.address_id = s.address_id
        LEFT JOIN city ci ON ci.city_id = a.city_id
        LEFT JOIN country co ON co.country_id = ci.country_id
        WHERE ci.city_id IS NULL OR co.country_id IS NULL
    ),
    0::bigint,
    'every store row resolves cleanly through address -> city -> country'
);

SELECT * FROM finish();
ROLLBACK;