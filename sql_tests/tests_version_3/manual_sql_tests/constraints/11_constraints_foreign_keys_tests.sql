BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.constraint_def(p_schema text, p_table text, p_conname text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pg_get_constraintdef(c.oid)
    FROM pg_constraint c
    JOIN pg_class r      ON r.oid = c.conrelid
    JOIN pg_namespace n  ON n.oid = r.relnamespace
    WHERE n.nspname = p_schema
      AND r.relname = p_table
      AND c.conname = p_conname;
$$;

CREATE OR REPLACE FUNCTION pg_temp.count_constraints(p_schema text, p_table text, p_contype "char")
RETURNS integer
LANGUAGE sql
AS $$
    SELECT count(*)::int
    FROM pg_constraint c
    JOIN pg_class r      ON r.oid = c.conrelid
    JOIN pg_namespace n  ON n.oid = r.relnamespace
    WHERE n.nspname = p_schema
      AND r.relname = p_table
      AND c.contype = p_contype;
$$;

SELECT is(pg_temp.count_constraints('public', 'address', 'f'), 1, 'address has exactly one foreign key');
SELECT is(
    pg_temp.constraint_def('public', 'address', 'address_city_id_fkey'),
    'FOREIGN KEY (city_id) REFERENCES city(city_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'address.city_id foreign key points to city(city_id) with expected actions'
);

SELECT is(pg_temp.count_constraints('public', 'city', 'f'), 1, 'city has exactly one foreign key');
SELECT is(
    pg_temp.constraint_def('public', 'city', 'city_country_id_fkey'),
    'FOREIGN KEY (country_id) REFERENCES country(country_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'city.country_id foreign key points to country(country_id) with expected actions'
);

SELECT is(pg_temp.count_constraints('public', 'customer', 'f'), 2, 'customer has exactly two foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'customer', 'customer_address_id_fkey'),
    'FOREIGN KEY (address_id) REFERENCES address(address_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'customer.address_id foreign key points to address(address_id) with expected actions'
);
SELECT is(
    pg_temp.constraint_def('public', 'customer', 'customer_store_id_fkey'),
    'FOREIGN KEY (store_id) REFERENCES store(store_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'customer.store_id foreign key points to store(store_id) with expected actions'
);

SELECT is(pg_temp.count_constraints('public', 'film_actor', 'f'), 2, 'film_actor has exactly two foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'film_actor', 'film_actor_actor_id_fkey'),
    'FOREIGN KEY (actor_id) REFERENCES actor(actor_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'film_actor.actor_id foreign key points to actor(actor_id) with expected actions'
);
SELECT is(
    pg_temp.constraint_def('public', 'film_actor', 'film_actor_film_id_fkey'),
    'FOREIGN KEY (film_id) REFERENCES film(film_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'film_actor.film_id foreign key points to film(film_id) with expected actions'
);

SELECT is(pg_temp.count_constraints('public', 'film_category', 'f'), 2, 'film_category has exactly two foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'film_category', 'film_category_category_id_fkey'),
    'FOREIGN KEY (category_id) REFERENCES category(category_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'film_category.category_id foreign key points to category(category_id) with expected actions'
);
SELECT is(
    pg_temp.constraint_def('public', 'film_category', 'film_category_film_id_fkey'),
    'FOREIGN KEY (film_id) REFERENCES film(film_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'film_category.film_id foreign key points to film(film_id) with expected actions'
);

SELECT is(pg_temp.count_constraints('public', 'film', 'f'), 2, 'film has exactly two foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'film', 'film_language_id_fkey'),
    'FOREIGN KEY (language_id) REFERENCES language(language_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'film.language_id foreign key points to language(language_id) with expected actions'
);
SELECT is(
    pg_temp.constraint_def('public', 'film', 'film_original_language_id_fkey'),
    'FOREIGN KEY (original_language_id) REFERENCES language(language_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'film.original_language_id foreign key points to language(language_id) with expected actions'
);

SELECT is(pg_temp.count_constraints('public', 'inventory', 'f'), 2, 'inventory has exactly two foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'inventory', 'inventory_film_id_fkey'),
    'FOREIGN KEY (film_id) REFERENCES film(film_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'inventory.film_id foreign key points to film(film_id) with expected actions'
);
SELECT is(
    pg_temp.constraint_def('public', 'inventory', 'inventory_store_id_fkey'),
    'FOREIGN KEY (store_id) REFERENCES store(store_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'inventory.store_id foreign key points to store(store_id) with expected actions'
);

SELECT is(pg_temp.count_constraints('public', 'rental', 'f'), 3, 'rental has exactly three foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'rental', 'rental_customer_id_fkey'),
    'FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'rental.customer_id foreign key points to customer(customer_id) with expected actions'
);
SELECT is(
    pg_temp.constraint_def('public', 'rental', 'rental_inventory_id_fkey'),
    'FOREIGN KEY (inventory_id) REFERENCES inventory(inventory_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'rental.inventory_id foreign key points to inventory(inventory_id) with expected actions'
);
SELECT is(
    pg_temp.constraint_def('public', 'rental', 'rental_staff_id_fkey'),
    'FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'rental.staff_id foreign key points to staff(staff_id) with expected actions'
);

SELECT is(pg_temp.count_constraints('public', 'staff', 'f'), 2, 'staff has exactly two foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'staff', 'staff_address_id_fkey'),
    'FOREIGN KEY (address_id) REFERENCES address(address_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'staff.address_id foreign key points to address(address_id) with expected actions'
);
SELECT is(
    pg_temp.constraint_def('public', 'staff', 'staff_store_id_fkey'),
    'FOREIGN KEY (store_id) REFERENCES store(store_id)',
    'staff.store_id foreign key points to store(store_id) with default action clauses as defined'
);

SELECT is(pg_temp.count_constraints('public', 'store', 'f'), 1, 'store has exactly one foreign key');
SELECT is(
    pg_temp.constraint_def('public', 'store', 'store_address_id_fkey'),
    'FOREIGN KEY (address_id) REFERENCES address(address_id) ON UPDATE CASCADE ON DELETE RESTRICT',
    'store.address_id foreign key points to address(address_id) with expected actions'
);

SELECT * FROM finish();
ROLLBACK;