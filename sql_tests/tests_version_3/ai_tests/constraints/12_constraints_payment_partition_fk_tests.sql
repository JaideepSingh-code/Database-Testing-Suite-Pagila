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

SELECT is(pg_temp.count_constraints('public', 'payment', 'f'), 0,
    'payment parent has no direct foreign key constraints on the partitioned parent itself');

SELECT is(pg_temp.count_constraints('public', 'payment_p2022_01', 'f'), 3,
    'payment_p2022_01 has exactly three foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_01', 'payment_p2022_01_customer_id_fkey'),
    'FOREIGN KEY (customer_id) REFERENCES customer(customer_id)',
    'payment_p2022_01.customer_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_01', 'payment_p2022_01_rental_id_fkey'),
    'FOREIGN KEY (rental_id) REFERENCES rental(rental_id)',
    'payment_p2022_01.rental_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_01', 'payment_p2022_01_staff_id_fkey'),
    'FOREIGN KEY (staff_id) REFERENCES staff(staff_id)',
    'payment_p2022_01.staff_id foreign key is defined as expected'
);

SELECT is(pg_temp.count_constraints('public', 'payment_p2022_02', 'f'), 3,
    'payment_p2022_02 has exactly three foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_02', 'payment_p2022_02_customer_id_fkey'),
    'FOREIGN KEY (customer_id) REFERENCES customer(customer_id)',
    'payment_p2022_02.customer_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_02', 'payment_p2022_02_rental_id_fkey'),
    'FOREIGN KEY (rental_id) REFERENCES rental(rental_id)',
    'payment_p2022_02.rental_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_02', 'payment_p2022_02_staff_id_fkey'),
    'FOREIGN KEY (staff_id) REFERENCES staff(staff_id)',
    'payment_p2022_02.staff_id foreign key is defined as expected'
);

SELECT is(pg_temp.count_constraints('public', 'payment_p2022_03', 'f'), 3,
    'payment_p2022_03 has exactly three foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_03', 'payment_p2022_03_customer_id_fkey'),
    'FOREIGN KEY (customer_id) REFERENCES customer(customer_id)',
    'payment_p2022_03.customer_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_03', 'payment_p2022_03_rental_id_fkey'),
    'FOREIGN KEY (rental_id) REFERENCES rental(rental_id)',
    'payment_p2022_03.rental_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_03', 'payment_p2022_03_staff_id_fkey'),
    'FOREIGN KEY (staff_id) REFERENCES staff(staff_id)',
    'payment_p2022_03.staff_id foreign key is defined as expected'
);

SELECT is(pg_temp.count_constraints('public', 'payment_p2022_04', 'f'), 3,
    'payment_p2022_04 has exactly three foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_04', 'payment_p2022_04_customer_id_fkey'),
    'FOREIGN KEY (customer_id) REFERENCES customer(customer_id)',
    'payment_p2022_04.customer_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_04', 'payment_p2022_04_rental_id_fkey'),
    'FOREIGN KEY (rental_id) REFERENCES rental(rental_id)',
    'payment_p2022_04.rental_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_04', 'payment_p2022_04_staff_id_fkey'),
    'FOREIGN KEY (staff_id) REFERENCES staff(staff_id)',
    'payment_p2022_04.staff_id foreign key is defined as expected'
);

SELECT is(pg_temp.count_constraints('public', 'payment_p2022_05', 'f'), 3,
    'payment_p2022_05 has exactly three foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_05', 'payment_p2022_05_customer_id_fkey'),
    'FOREIGN KEY (customer_id) REFERENCES customer(customer_id)',
    'payment_p2022_05.customer_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_05', 'payment_p2022_05_rental_id_fkey'),
    'FOREIGN KEY (rental_id) REFERENCES rental(rental_id)',
    'payment_p2022_05.rental_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_05', 'payment_p2022_05_staff_id_fkey'),
    'FOREIGN KEY (staff_id) REFERENCES staff(staff_id)',
    'payment_p2022_05.staff_id foreign key is defined as expected'
);

SELECT is(pg_temp.count_constraints('public', 'payment_p2022_06', 'f'), 3,
    'payment_p2022_06 has exactly three foreign keys');
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_06', 'payment_p2022_06_customer_id_fkey'),
    'FOREIGN KEY (customer_id) REFERENCES customer(customer_id)',
    'payment_p2022_06.customer_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_06', 'payment_p2022_06_rental_id_fkey'),
    'FOREIGN KEY (rental_id) REFERENCES rental(rental_id)',
    'payment_p2022_06.rental_id foreign key is defined as expected'
);
SELECT is(
    pg_temp.constraint_def('public', 'payment_p2022_06', 'payment_p2022_06_staff_id_fkey'),
    'FOREIGN KEY (staff_id) REFERENCES staff(staff_id)',
    'payment_p2022_06.staff_id foreign key is defined as expected'
);

SELECT is(pg_temp.count_constraints('public', 'payment_p2022_07', 'f'), 0,
    'payment_p2022_07 has no local foreign keys in the provided schema');

SELECT * FROM finish();
ROLLBACK;