# CSE 412 Student Rental Platform

A PostgreSQL database for a student rental platform, built for CSE 412. It models
people (tenants and landlords), properties and units, leases, maintenance requests,
and reviews.

## Folder layout

- `sql/` — SQL scripts, in the order they are meant to be run
  - `1-DDL/01_schema.sql` — table definitions and constraints
  - `2-Data Population/02_load_data.sql` — loads the CSVs in `data/`
  - `2-Data Population/03_insert_examples.sql` — example inserts
  - `3-SQL Queries and CRUD/04_crud_queries.sql` — CRUD queries
  - `3-SQL Queries and CRUD/05_constraint_tests.sql` — constraint tests
- `data/` — one CSV per table, plus `generate_data.py`, the script that generated them
- `Schema Diagram.png` — the schema diagram (`Schema Diagram.json` is its source export)

## Setup

Create the database, then run the schema and load scripts from the repo root:

```sh
createdb rental_platform
psql -d rental_platform -f "sql/1-DDL/01_schema.sql"
psql -d rental_platform -f "sql/2-Data Population/02_load_data.sql"
```

The load script must be run from the repo root: it uses psql's `\copy` with paths
relative to the current directory (for example `data/person.csv`).
