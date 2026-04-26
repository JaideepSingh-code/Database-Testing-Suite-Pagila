BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.constraint_count(p_schema text, p_rel text, p_contype "char")
RETURNS integer
LANGUAGE sql
AS $$
    SELECT count(*)::int
    FROM pg_constraint c
    JOIN pg_class r ON r.oid = c.conrelid
    JOIN pg_namespace n ON n.oid = r.relnamespace
    WHERE n.nspname = p_schema
      AND r.relname = p_rel
      AND c.contype = p_contype;
$$;

SELECT is(
    pg_temp.constraint_count('public', 'payment_p2022_07', 'f'),
    0,
    'REGRESSION: payment_p2022_07 still has no FK constraints'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_07 p
        LEFT JOIN customer c ON c.customer_id = p.customer_id
        WHERE c.customer_id IS NULL
    ),
    0,
    'no orphan customer references in partition'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_07 p
        LEFT JOIN staff s ON s.staff_id = p.staff_id
        WHERE s.staff_id IS NULL
    ),
    0,
    'no orphan staff references in partition'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_07 p
        LEFT JOIN rental r ON r.rental_id = p.rental_id
        WHERE r.rental_id IS NULL
    ),
    0,
    'no orphan rental references in partition'
);

INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date)
SELECT customer_id, staff_id, rental_id, 70.07, '2022-07-21 12:00:00+00'
FROM payment ORDER BY payment_date LIMIT 1;

SELECT is(
    (
        SELECT count(*)::int
        FROM payment_p2022_07
        WHERE amount = 70.07
    ),
    1,
    'routing still works for partition'
);

SELECT * FROM finish();
ROLLBACK;