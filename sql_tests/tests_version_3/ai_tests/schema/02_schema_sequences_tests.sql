BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT ok(to_regclass('public.actor_actor_id_seq') IS NOT NULL, 'Sequence actor_actor_id_seq exists');
SELECT ok(to_regclass('public.address_address_id_seq') IS NOT NULL, 'Sequence address_address_id_seq exists');
SELECT ok(to_regclass('public.category_category_id_seq') IS NOT NULL, 'Sequence category_category_id_seq exists');
SELECT ok(to_regclass('public.city_city_id_seq') IS NOT NULL, 'Sequence city_city_id_seq exists');
SELECT ok(to_regclass('public.country_country_id_seq') IS NOT NULL, 'Sequence country_country_id_seq exists');
SELECT ok(to_regclass('public.customer_customer_id_seq') IS NOT NULL, 'Sequence customer_customer_id_seq exists');
SELECT ok(to_regclass('public.film_film_id_seq') IS NOT NULL, 'Sequence film_film_id_seq exists');
SELECT ok(to_regclass('public.inventory_inventory_id_seq') IS NOT NULL, 'Sequence inventory_inventory_id_seq exists');
SELECT ok(to_regclass('public.language_language_id_seq') IS NOT NULL, 'Sequence language_language_id_seq exists');
SELECT ok(to_regclass('public.payment_payment_id_seq') IS NOT NULL, 'Sequence payment_payment_id_seq exists');
SELECT ok(to_regclass('public.rental_rental_id_seq') IS NOT NULL, 'Sequence rental_rental_id_seq exists');
SELECT ok(to_regclass('public.staff_staff_id_seq') IS NOT NULL, 'Sequence staff_staff_id_seq exists');
SELECT ok(to_regclass('public.store_store_id_seq') IS NOT NULL, 'Sequence store_store_id_seq exists');

SELECT * FROM finish();
ROLLBACK;