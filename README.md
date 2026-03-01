# Database Testing Suite - Pagila

Comprehensive SQL test suite for the Pagila sample database (PostgreSQL). Includes schema validation, data integrity checks, CRUD operations, trigger behavior, view correctness, partitioning verification, and regression tests.

## Database

Uses the Pagila database — a PostgreSQL port of the MySQL Sakila sample database representing a DVD rental store.

## Test Categories

### Manual Tests
- Schema validation
- Constraint verification (primary keys, foreign keys)
- Trigger definitions and behavior
- View existence, definitions, and executability
- Data integrity baselines and referential checks
- CRUD insert operations
- Materialized view existence and indexes
- Partitioning parent structure

### AI-Generated Tests
- Schema column signatures and defaults
- Constraint domains, partitions, uniqueness
- Data reference content, quality, payments, relationships
- Function behavior (group_concat, inventory, film_stock, rewards, balance)
- Trigger counts, last_updated, fulltext
- View data correctness (customer_list, staff_list, actor_info, film_list, sales)
- Materialized view refresh, reconciliation, ordering, staleness
- Partitioning bounds, coverage, routing, integrity
- CRUD insert/update/delete success and failure
- Negative and edge case tests
- Business rule consistency tests
- Regression tests
- Reporting and cross-consistency tests

## Running Tests

```sql
\c pagila
\i sql_tests/tests_version_3/manual_sql_tests/schema/01_schema_objects_tests.sql
```

## Tech Stack

- **Database:** PostgreSQL
- **Test Framework:** Pure SQL with DO blocks and RAISE NOTICE assertions
- **Sample Database:** Pagila (DVD rental store)
