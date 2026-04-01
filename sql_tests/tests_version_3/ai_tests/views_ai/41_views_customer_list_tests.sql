BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    (
        SELECT array_agg(id ORDER BY id)
        FROM customer_list
    ),
    (
        SELECT array_agg(customer_id ORDER BY customer_id)
        FROM customer
    ),
    'customer_list.id matches customer.customer_id exactly'
);

SELECT is(
    (
        SELECT array_agg(id ORDER BY id)
        FROM customer_list
        WHERE notes = 'active'
    ),
    (
        SELECT array_agg(customer_id ORDER BY customer_id)
        FROM customer
        WHERE activebool
    ),
    'customer_list.notes = active exactly where customer.activebool is true'
);

SELECT is(
    (
        SELECT count(*)::int
        FROM customer_list
        WHERE notes NOT IN ('active', '')
    ),
    0,
    'customer_list.notes contains only active or empty string'
);

SELECT is(
    (
        SELECT name
        FROM customer_list
        WHERE id = 1
    ),
    (
        SELECT first_name || ' ' || last_name
        FROM customer
        WHERE customer_id = 1
    ),
    'customer_list.name matches concatenated customer first and last name for sample row'
);

SELECT is(
    (
        SELECT sid
        FROM customer_list
        WHERE id = 1
    ),
    (
        SELECT store_id
        FROM customer
        WHERE customer_id = 1
    ),
    'customer_list.sid matches customer.store_id for sample row'
);

SELECT is(
    (
        SELECT address
        FROM customer_list
        WHERE id = 1
    ),
    (
        SELECT a.address
        FROM customer cu
        JOIN address a ON cu.address_id = a.address_id
        WHERE cu.customer_id = 1
    ),
    'customer_list.address matches joined address for sample row'
);

SELECT * FROM finish();
ROLLBACK;