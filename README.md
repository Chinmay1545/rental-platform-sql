# CSE 412 Student Rental Platform

A PostgreSQL database for a student rental platform, built for CSE 412, with a Flask
web app on top of it. The database models people (tenants and landlords), properties
and units, leases, maintenance requests, and reviews.

## Folder layout

- `sql/` - SQL scripts, in the order they are meant to be run
  - `1-DDL/01_schema.sql` - table definitions and constraints
  - `2-Data Population/02_load_data.sql` - loads the CSVs in `data/`
  - `2-Data Population/03_insert_examples.sql` - example inserts
  - `3-SQL Queries and CRUD/04_crud_queries.sql` - CRUD queries
  - `3-SQL Queries and CRUD/05_constraint_tests.sql` - constraint tests
- `data/` - one CSV per table, plus `generate_data.py`, the script that generated them
- `app/` - the Flask web app (`app.py`, `db.py`, `templates/`, `static/`)
- `Schema Diagram.png` - the schema diagram (`Schema Diagram.json` is its source export)

## Setup

Create the database, then run the schema and load scripts from the repo root:

```sh
createdb rental_platform
psql -d rental_platform -f "sql/1-DDL/01_schema.sql"
psql -d rental_platform -f "sql/2-Data Population/02_load_data.sql"
```

The load script must be run from the repo root: it uses psql's `\copy` with paths
relative to the current directory (for example `data/person.csv`).

## Running the app

Set up the database first (see Setup), then from the repo root:

```sh
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
cd app && flask run --port 5001
```

Then open http://127.0.0.1:5001.

- Edit `.env` if your database needs a different `DATABASE_URL` (for example a username
  and password), and set `SECRET_KEY` to any random string.
- Port 5001 is used because macOS reserves port 5000 for AirPlay Receiver.

## Test accounts

Login is by email only, there are no passwords.

| Role | Name | Email | Details |
|---|---|---|---|
| Tenant | Thomas Coleman | `thomas.coleman54@example.com` | Arizona State University |
| Tenant | Jared Johnson | `jared.johnson2@example.com` | Grand Canyon University |
| Landlord | Karl Page | `karl.page37@example.com` | Brown Property Management |
| Landlord | Danny Lee | `danny.lee39@example.com` | No company name |
