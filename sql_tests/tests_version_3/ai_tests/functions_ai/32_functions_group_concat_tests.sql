BEGIN;

SELECT no_plan();

SET search_path TO public, pg_catalog;

SELECT is(
    public._group_concat('A', 'B'),
    'A, B',
    '_group_concat concatenates two non-null values with comma-space'
);

SELECT is(
    public._group_concat(NULL, 'B'),
    'B',
    '_group_concat returns second value when first is null'
);

SELECT is(
    public._group_concat('A', NULL),
    'A',
    '_group_concat returns first value when second is null'
);

SELECT is(
    public._group_concat(NULL, NULL),
    NULL,
    '_group_concat returns null when both inputs are null'
);

CREATE TEMP TABLE pg_temp.gc_test(val text);

INSERT INTO pg_temp.gc_test(val)
VALUES ('Alpha'), ('Beta'), ('Gamma');

SELECT is(
    (SELECT public.group_concat(val) FROM (SELECT val FROM pg_temp.gc_test ORDER BY val) s),
    'Alpha, Beta, Gamma',
    'group_concat aggregates ordered values as expected'
);

CREATE TEMP TABLE pg_temp.gc_test_nulls(val text);

INSERT INTO pg_temp.gc_test_nulls(val)
VALUES (NULL), ('Only'), (NULL);

SELECT is(
    (SELECT public.group_concat(val) FROM (SELECT val FROM pg_temp.gc_test_nulls) s),
    'Only',
    'group_concat ignores nulls through the transition logic'
);

SELECT * FROM finish();
ROLLBACK;