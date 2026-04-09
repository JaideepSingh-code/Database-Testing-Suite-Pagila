BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

REFRESH MATERIALIZED VIEW public.rental_by_category;

CREATE TEMP TABLE pg_temp.mv_target_payment AS
SELECT
    p.customer_id,
    p.staff_id,
    p.rental_id,
    c.name AS category_name
FROM payment p
JOIN rental r         ON p.rental_id = r.rental_id
JOIN inventory i      ON r.inventory_id = i.inventory_id
JOIN film f           ON i.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c       ON fc.category_id = c.category_id
ORDER BY p.payment_date, p.payment_id
LIMIT 1;

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.mv_target_payment),
    'found a real payment/rental/category chain to drive materialized view refresh testing'
);

CREATE TEMP TABLE pg_temp.mv_before AS
SELECT category, total_sales
FROM public.rental_by_category
WHERE category = (SELECT category_name FROM pg_temp.mv_target_payment);

SELECT ok(
    EXISTS (SELECT 1 FROM pg_temp.mv_before),
    'target category exists in rental_by_category before injected change'
);

INSERT INTO public.payment (
    customer_id,
    staff_id,
    rental_id,
    amount,
    payment_date
)
SELECT
    customer_id,
    staff_id,
    rental_id,
    123.45,
    '2022-07-15 12:00:00+00'::timestamptz
FROM pg_temp.mv_target_payment;

SELECT is(
    (
        SELECT total_sales
        FROM public.rental_by_category
        WHERE category = (SELECT category_name FROM pg_temp.mv_target_payment)
    ),
    (
        SELECT total_sales
        FROM pg_temp.mv_before
    ),
    'rental_by_category remains stale before REFRESH after new payment insertion'
);

SELECT lives_ok(
    $$ REFRESH MATERIALIZED VIEW public.rental_by_category $$,
    'rental_by_category refresh succeeds after base-table change'
);

SELECT is(
    (
        SELECT total_sales
        FROM public.rental_by_category
        WHERE category = (SELECT category_name FROM pg_temp.mv_target_payment)
    ),
    (
        SELECT total_sales + 123.45
        FROM pg_temp.mv_before
    ),
    'rental_by_category reflects the new payment after REFRESH'
);

SELECT is(
    (
        SELECT total_sales
        FROM public.rental_by_category
        WHERE category = (SELECT category_name FROM pg_temp.mv_target_payment)
    ),
    (
        SELECT sum(p.amount)
        FROM payment p
        JOIN rental r         ON p.rental_id = r.rental_id
        JOIN inventory i      ON r.inventory_id = i.inventory_id
        JOIN film f           ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c       ON fc.category_id = c.category_id
        WHERE c.name = (SELECT category_name FROM pg_temp.mv_target_payment)
    ),
    'post-refresh rental_by_category value matches full manual recomputation after inserted payment'
);

SELECT * FROM finish();
ROLLBACK;