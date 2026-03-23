BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::bigint
        FROM store s
        LEFT JOIN staff st ON st.staff_id = s.manager_staff_id
        WHERE st.staff_id IS NULL
    ),
    0::bigint,
    'every store.manager_staff_id matches an existing staff row in the loaded data'
);

SELECT ok(
    (
        SELECT count(DISTINCT manager_staff_id) = count(*)
        FROM store
    ),
    'store.manager_staff_id values are unique in the loaded data'
);

SELECT ok(
    (
        SELECT count(*) > 0
        FROM payment p
        JOIN rental r ON r.rental_id = p.rental_id
        WHERE p.customer_id <> r.customer_id
    ),
    'loaded dataset includes some payments whose customer_id differs from the linked rental row'
);

SELECT ok(
    (
        SELECT count(*) > 0
        FROM payment p
        JOIN rental r ON r.rental_id = p.rental_id
        WHERE p.staff_id <> r.staff_id
    ),
    'loaded dataset includes some payments whose staff_id differs from the linked rental row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM rental
        WHERE return_date IS NOT NULL
          AND return_date < rental_date
    ),
    0::bigint,
    'no rental row has a return_date earlier than rental_date'
);

SELECT ok(
    (
        SELECT count(*) > 0
        FROM payment
        WHERE amount <= 0
    ),
    'loaded dataset includes some non-positive payment amounts'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film
        WHERE rental_rate <= 0
    ),
    0::bigint,
    'all films have a strictly positive rental_rate in the loaded data'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM film
        WHERE replacement_cost <= 0
    ),
    0::bigint,
    'all films have a strictly positive replacement_cost in the loaded data'
);

SELECT is(
    (SELECT count(*)::bigint FROM film WHERE original_language_id IS NOT NULL),
    0::bigint,
    'loaded dataset contains no films with non-null original_language_id values'
);

SELECT ok(
    (SELECT count(*) > 0 FROM rental WHERE return_date IS NULL),
    'the loaded dataset includes open rentals with NULL return_date values'
);

SELECT ok(
    (SELECT count(*) > 0 FROM film WHERE description IS NOT NULL),
    'the loaded dataset includes films with non-null descriptions'
);

SELECT ok(
    (SELECT count(*) > 0 FROM film WHERE special_features IS NOT NULL),
    'the loaded dataset includes films with non-null special_features arrays'
);

SELECT * FROM finish();
ROLLBACK;