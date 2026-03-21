BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment p
        LEFT JOIN customer c ON c.customer_id = p.customer_id
        WHERE c.customer_id IS NULL
    ),
    0::bigint,
    'every payment row points to an existing customer row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment p
        LEFT JOIN staff s ON s.staff_id = p.staff_id
        WHERE s.staff_id IS NULL
    ),
    0::bigint,
    'every payment row points to an existing staff row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0::bigint,
    'every payment row points to an existing rental row'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment_p2022_01 p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0::bigint,
    'payment_p2022_01 has no orphan rental references'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment_p2022_02 p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0::bigint,
    'payment_p2022_02 has no orphan rental references'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment_p2022_03 p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0::bigint,
    'payment_p2022_03 has no orphan rental references'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment_p2022_04 p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0::bigint,
    'payment_p2022_04 has no orphan rental references'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment_p2022_05 p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0::bigint,
    'payment_p2022_05 has no orphan rental references'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment_p2022_06 p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0::bigint,
    'payment_p2022_06 has no orphan rental references'
);

SELECT is(
    (
        SELECT count(*)::bigint
        FROM payment_p2022_07 p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0::bigint,
    'payment_p2022_07 has no orphan rental references'
);

SELECT * FROM finish();
ROLLBACK;