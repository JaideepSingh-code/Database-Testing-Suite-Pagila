BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT ok(
    (
        SELECT count(*) = count(DISTINCT (actor_id, film_id))
        FROM film_actor
    ),
    'film_actor contains no duplicate (actor_id, film_id) pairs in loaded data'
);

SELECT ok(
    (
        SELECT count(*) = count(DISTINCT (film_id, category_id))
        FROM film_category
    ),
    'film_category contains no duplicate (film_id, category_id) pairs in loaded data'
);

SELECT ok(
    (
        SELECT count(*) = count(DISTINCT (rental_date, inventory_id, customer_id))
        FROM rental
    ),
    'rental contains no duplicate business-unique (rental_date, inventory_id, customer_id) rows'
);

SELECT * FROM finish();
ROLLBACK;