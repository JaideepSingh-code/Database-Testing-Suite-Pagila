BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::bigint
        FROM city c
        LEFT JOIN country co ON co.country_id = c.country_id
        WHERE co.country_id IS NULL
    ),
    0::bigint,
    'every city row points to an existing country row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM address a
        LEFT JOIN city c ON c.city_id = a.city_id
        WHERE c.city_id IS NULL
    ),
    0::bigint,
    'every address row points to an existing city row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM customer cu
        LEFT JOIN store s ON s.store_id = cu.store_id
        WHERE s.store_id IS NULL
    ),
    0::bigint,
    'every customer row points to an existing store row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM customer cu
        LEFT JOIN address a ON a.address_id = cu.address_id
        WHERE a.address_id IS NULL
    ),
    0::bigint,
    'every customer row points to an existing address row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM staff st
        LEFT JOIN address a ON a.address_id = st.address_id
        WHERE a.address_id IS NULL
    ),
    0::bigint,
    'every staff row points to an existing address row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM staff st
        LEFT JOIN store s ON s.store_id = st.store_id
        WHERE s.store_id IS NULL
    ),
    0::bigint,
    'every staff row points to an existing store row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM store s
        LEFT JOIN address a ON a.address_id = s.address_id
        WHERE a.address_id IS NULL
    ),
    0::bigint,
    'every store row points to an existing address row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film f
        LEFT JOIN language l ON l.language_id = f.language_id
        WHERE l.language_id IS NULL
    ),
    0::bigint,
    'every film row points to an existing language row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film f
        LEFT JOIN language l ON l.language_id = f.original_language_id
        WHERE f.original_language_id IS NOT NULL
          AND l.language_id IS NULL
    ),
    0::bigint,
    'every non-null film.original_language_id points to an existing language row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film_actor fa
        LEFT JOIN film f ON f.film_id = fa.film_id
        WHERE f.film_id IS NULL
    ),
    0::bigint,
    'every film_actor row points to an existing film row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film_actor fa
        LEFT JOIN actor a ON a.actor_id = fa.actor_id
        WHERE a.actor_id IS NULL
    ),
    0::bigint,
    'every film_actor row points to an existing actor row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film_category fc
        LEFT JOIN film f ON f.film_id = fc.film_id
        WHERE f.film_id IS NULL
    ),
    0::bigint,
    'every film_category row points to an existing film row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film_category fc
        LEFT JOIN category c ON c.category_id = fc.category_id
        WHERE c.category_id IS NULL
    ),
    0::bigint,
    'every film_category row points to an existing category row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM inventory i
        LEFT JOIN film f ON f.film_id = i.film_id
        WHERE f.film_id IS NULL
    ),
    0::bigint,
    'every inventory row points to an existing film row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM inventory i
        LEFT JOIN store s ON s.store_id = i.store_id
        WHERE s.store_id IS NULL
    ),
    0::bigint,
    'every inventory row points to an existing store row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM rental r
        LEFT JOIN inventory i ON i.inventory_id = r.inventory_id
        WHERE i.inventory_id IS NULL
    ),
    0::bigint,
    'every rental row points to an existing inventory row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM rental r
        LEFT JOIN customer c ON c.customer_id = r.customer_id
        WHERE c.customer_id IS NULL
    ),
    0::bigint,
    'every rental row points to an existing customer row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM rental r
        LEFT JOIN staff s ON s.staff_id = r.staff_id
        WHERE s.staff_id IS NULL
    ),
    0::bigint,
    'every rental row points to an existing staff row'
);

SELECT * FROM finish();
ROLLBACK;