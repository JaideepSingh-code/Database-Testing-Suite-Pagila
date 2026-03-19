BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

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

CREATE OR REPLACE FUNCTION pg_temp.has_unique_index(p_schema text, p_table text, p_index text)
RETURNS boolean
LANGUAGE sql
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM pg_class i
        JOIN pg_index x      ON x.indexrelid = i.oid
        JOIN pg_class t      ON t.oid = x.indrelid
        JOIN pg_namespace n  ON n.oid = t.relnamespace
        WHERE n.nspname = p_schema
          AND t.relname = p_table
          AND i.relname = p_index
          AND x.indisunique
    );
$$;

CREATE OR REPLACE FUNCTION pg_temp.index_def(p_schema text, p_index text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pg_get_indexdef(i.oid)
    FROM pg_class i
    JOIN pg_namespace n ON n.oid = i.relnamespace
    WHERE n.nspname = p_schema
      AND i.relname = p_index;
$$;

SELECT is(pg_temp.count_constraints('public', 'rental', 'u'), 0,
    'rental has no table-level UNIQUE constraint object; uniqueness is enforced by unique index instead');
SELECT ok(
    pg_temp.has_unique_index('public', 'rental', 'idx_unq_rental_rental_date_inventory_id_customer_id'),
    'rental business uniqueness is enforced by idx_unq_rental_rental_date_inventory_id_customer_id'
);
SELECT ok(
    COALESCE(pg_temp.index_def('public', 'idx_unq_rental_rental_date_inventory_id_customer_id'), '') LIKE '%UNIQUE INDEX idx_unq_rental_rental_date_inventory_id_customer_id ON public.rental USING btree (rental_date, inventory_id, customer_id)%',
    'rental unique index covers (rental_date, inventory_id, customer_id)'
);

SELECT is(pg_temp.count_constraints('public', 'store', 'u'), 0,
    'store has no table-level UNIQUE constraint object for manager_staff_id; uniqueness is enforced by unique index instead');
SELECT ok(
    pg_temp.has_unique_index('public', 'store', 'idx_unq_manager_staff_id'),
    'store manager uniqueness is enforced by idx_unq_manager_staff_id'
);
SELECT ok(
    COALESCE(pg_temp.index_def('public', 'idx_unq_manager_staff_id'), '') LIKE '%UNIQUE INDEX idx_unq_manager_staff_id ON public.store USING btree (manager_staff_id)%',
    'store unique index covers manager_staff_id'
);

SELECT ok(
    pg_temp.has_unique_index('public', 'rental_by_category', 'rental_category'),
    'materialized view rental_by_category has a unique index on category'
);
SELECT ok(
    COALESCE(pg_temp.index_def('public', 'rental_category'), '') LIKE '%UNIQUE INDEX rental_category ON public.rental_by_category USING btree (category)%',
    'materialized view unique index covers category'
);

SELECT * FROM finish();
ROLLBACK;