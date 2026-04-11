BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap;
SELECT no_plan();

SET search_path TO public, pg_catalog;

CREATE OR REPLACE FUNCTION pg_temp.partition_bound_def(p_schema text, p_rel text)
RETURNS text
LANGUAGE sql
AS $$
    SELECT pg_get_expr(c.relpartbound, c.oid, true)
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = p_schema
      AND c.relname = p_rel;
$$;

SELECT ok(
    pg_temp.partition_bound_def('public', 'payment_p2022_01')
    LIKE $$FOR VALUES FROM ('2021-12-31 19:00:00-05') TO ('2022-01-31 19:00:00-05')$$,
    'payment_p2022_01 has the expected January range bound'
);

SELECT ok(
    pg_temp.partition_bound_def('public', 'payment_p2022_02')
    LIKE $$FOR VALUES FROM ('2022-01-31 19:00:00-05') TO ('2022-02-28 19:00:00-05')$$,
    'payment_p2022_02 has the expected February range bound'
);

SELECT ok(
    pg_temp.partition_bound_def('public', 'payment_p2022_03')
    LIKE $$FOR VALUES FROM ('2022-02-28 19:00:00-05') TO ('2022-03-31 20:00:00-04')$$,
    'payment_p2022_03 has the expected March range bound'
);

SELECT ok(
    pg_temp.partition_bound_def('public', 'payment_p2022_04')
    LIKE $$FOR VALUES FROM ('2022-03-31 20:00:00-04') TO ('2022-04-30 20:00:00-04')$$,
    'payment_p2022_04 has the expected April range bound'
);

SELECT ok(
    pg_temp.partition_bound_def('public', 'payment_p2022_05')
    LIKE $$FOR VALUES FROM ('2022-04-30 20:00:00-04') TO ('2022-05-31 20:00:00-04')$$,
    'payment_p2022_05 has the expected May range bound'
);

SELECT ok(
    pg_temp.partition_bound_def('public', 'payment_p2022_06')
    LIKE $$FOR VALUES FROM ('2022-05-31 20:00:00-04') TO ('2022-06-30 20:00:00-04')$$,
    'payment_p2022_06 has the expected June range bound'
);

SELECT ok(
    pg_temp.partition_bound_def('public', 'payment_p2022_07')
    LIKE $$FOR VALUES FROM ('2022-06-30 20:00:00-04') TO ('2022-07-31 20:00:00-04')$$,
    'payment_p2022_07 has the expected July range bound'
);

SELECT * FROM finish();
ROLLBACK;