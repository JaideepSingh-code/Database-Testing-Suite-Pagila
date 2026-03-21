BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (SELECT string_agg(btrim(name), ',' ORDER BY language_id) FROM language),
    'English,Italian,Japanese,Mandarin,French,German',
    'language contains the exact expected six language names in the expected ID order'
);

SELECT is(
    (SELECT string_agg(name, ',' ORDER BY category_id) FROM category),
    'Action,Animation,Children,Classics,Comedy,Documentary,Drama,Family,Foreign,Games,Horror,Music,New,Sci-Fi,Sports,Travel',
    'category contains the exact expected 16 category names in the expected ID order'
);

SELECT is((SELECT min(language_id)::int FROM language), 1,
    'language_id minimum is 1 as expected');

SELECT is((SELECT max(language_id)::int FROM language), 6,
    'language_id maximum is 6 as expected');

SELECT is((SELECT min(category_id)::int FROM category), 1,
    'category_id minimum is 1 as expected');

SELECT is((SELECT max(category_id)::int FROM category), 16,
    'category_id maximum is 16 as expected');

SELECT is((SELECT min(country_id)::int FROM country), 1,
    'country_id minimum is 1 as expected');

SELECT is((SELECT max(country_id)::int FROM country), 109,
    'country_id maximum is 109 as expected');

SELECT is((SELECT min(customer_id)::int FROM customer), 1,
    'customer_id minimum is 1 as expected');

SELECT is((SELECT max(customer_id)::int FROM customer), 599,
    'customer_id maximum is 599 as expected');

SELECT is((SELECT min(store_id)::int FROM store), 0,
    'store_id minimum is 0 in the provided dataset');

SELECT is((SELECT max(store_id)::int FROM store), 499,
    'store_id maximum is 499 in the provided dataset');

SELECT is((SELECT min(staff_id)::int FROM staff), 0,
    'staff_id minimum is 0 in the provided dataset');

SELECT is((SELECT max(staff_id)::int FROM staff), 1499,
    'staff_id maximum is 1499 in the provided dataset');

SELECT * FROM finish();
ROLLBACK;