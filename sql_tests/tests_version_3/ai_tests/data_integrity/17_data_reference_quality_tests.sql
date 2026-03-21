BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (SELECT count(*)::bigint FROM language WHERE btrim(name) = ''),
    0::bigint,
    'language has no blank names'
);

SELECT is(
    (SELECT count(*)::bigint FROM category WHERE btrim(name) = ''),
    0::bigint,
    'category has no blank names'
);

SELECT is(
    (SELECT count(*)::bigint FROM country WHERE btrim(country) = ''),
    0::bigint,
    'country has no blank country names'
);

SELECT is(
    (SELECT count(*)::bigint FROM city WHERE btrim(city) = ''),
    0::bigint,
    'city has no blank city names'
);

SELECT is(
    (SELECT count(*)::bigint FROM actor WHERE btrim(first_name) = '' OR btrim(last_name) = ''),
    0::bigint,
    'actor has no blank first_name/last_name values'
);

SELECT is(
    (SELECT count(*)::bigint FROM category),
    (SELECT count(DISTINCT name)::bigint FROM category),
    'category names are unique in the loaded data'
);

SELECT is(
    (SELECT count(*)::bigint FROM language),
    (SELECT count(DISTINCT btrim(name))::bigint FROM language),
    'language names are unique in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT country_id) = count(*) FROM country),
    'country has no duplicate country_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT city_id) = count(*) FROM city),
    'city has no duplicate city_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT address_id) = count(*) FROM address),
    'address has no duplicate address_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT actor_id) = count(*) FROM actor),
    'actor has no duplicate actor_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT category_id) = count(*) FROM category),
    'category has no duplicate category_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT language_id) = count(*) FROM language),
    'language has no duplicate language_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT film_id) = count(*) FROM film),
    'film has no duplicate film_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT inventory_id) = count(*) FROM inventory),
    'inventory has no duplicate inventory_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT rental_id) = count(*) FROM rental),
    'rental has no duplicate rental_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT customer_id) = count(*) FROM customer),
    'customer has no duplicate customer_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT staff_id) = count(*) FROM staff),
    'staff has no duplicate staff_id values in the loaded data'
);

SELECT ok(
    (SELECT count(DISTINCT store_id) = count(*) FROM store),
    'store has no duplicate store_id values in the loaded data'
);

SELECT * FROM finish();
ROLLBACK;