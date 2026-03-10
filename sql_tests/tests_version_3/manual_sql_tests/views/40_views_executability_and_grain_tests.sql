BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT lives_ok(
    $$ SELECT count(*) FROM actor_info $$,
    'actor_info executes successfully'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM customer_list $$,
    'customer_list executes successfully'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM film_list $$,
    'film_list executes successfully'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM nicer_but_slower_film_list $$,
    'nicer_but_slower_film_list executes successfully'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM sales_by_film_category $$,
    'sales_by_film_category executes successfully'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM sales_by_store $$,
    'sales_by_store executes successfully'
);

SELECT lives_ok(
    $$ SELECT count(*) FROM staff_list $$,
    'staff_list executes successfully'
);

SELECT is(
    (SELECT count(*)::int FROM actor_info),
    (SELECT count(*)::int FROM actor),
    'actor_info has one row per actor'
);

SELECT is(
    (SELECT count(*)::int FROM customer_list),
    (SELECT count(*)::int FROM customer),
    'customer_list has one row per customer'
);

SELECT ok(
    (SELECT count(*) > 0 FROM film_list),
    'film_list returns rows'
);

SELECT ok(
    (SELECT count(*) > 0 FROM nicer_but_slower_film_list),
    'nicer_but_slower_film_list returns rows'
);

SELECT is(
    (SELECT count(*)::int FROM nicer_but_slower_film_list),
    (SELECT count(*)::int FROM film_list),
    'nicer_but_slower_film_list has the same row count as film_list'
);

SELECT is(
    (SELECT count(*)::int FROM sales_by_film_category),
    (
        SELECT count(DISTINCT c.name)::int
        FROM payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN film f ON i.film_id = f.film_id
        JOIN film_category fc ON f.film_id = fc.film_id
        JOIN category c ON fc.category_id = c.category_id
    ),
    'sales_by_film_category has one row per category with sales'
);

SELECT is(
    (SELECT count(*)::int FROM sales_by_store),
    (
        SELECT count(DISTINCT i.store_id)::int
        FROM payment p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
    ),
    'sales_by_store has one row per store with sales'
);

SELECT is(
    (SELECT count(*)::int FROM staff_list),
    (SELECT count(*)::int FROM staff),
    'staff_list has one row per staff row'
);

SELECT * FROM finish();
ROLLBACK;