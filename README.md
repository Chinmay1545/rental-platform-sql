# CSE 412 Student Rental Platform

A PostgreSQL database and Flask web app for student rentals. Tenants search units, view
leases, submit maintenance requests and write reviews. Landlords manage properties and units
and handle maintenance requests.

## Setup

Run everything from the repo root:

```sh
createdb rental_platform
psql -d rental_platform -f "sql/1-DDL/01_schema.sql"
psql -d rental_platform -f "sql/2-Data Population/02_load_data.sql"
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
cd app && flask run --port 5001
```

Open http://127.0.0.1:5001.

- The load script uses paths relative to the repo root, so run `psql` from there.
- If your PostgreSQL needs a username or password, edit `DATABASE_URL` in `.env`, for example
  `postgresql://user:password@localhost/rental_platform`.
- `SECRET_KEY` in `.env` can be any random string.
- Optional: set `ANTHROPIC_API_KEY` in `.env` to turn on the AI features, which use the Claude API.
  Without a key the app still works and uses built-in keyword rules and a rent formula instead.
- Port 5001 is used because macOS uses port 5000 for AirPlay.
- To start over with fresh data, run `dropdb rental_platform` and repeat the first three commands.

## Folder layout

- `sql/1-DDL/` - the schema
- `sql/2-Data Population/` - the load script and example inserts
- `sql/3-SQL Queries and CRUD/` - example queries and constraint tests
- `data/` - one CSV per table, and `generate_data.py`, which created them
  (needs `pip install faker` and rewrites the CSVs in place)
- `app/` - the Flask app: `app.py` (routes), `db.py` (database helpers), `ai.py`
  (AI functions), `templates/` and `static/`
- `Schema Diagram.png` - the schema diagram

## Features

Tenants

| Feature | CRUD |
|---|---|
| Browse and search available units by city, max rent and min bedrooms | Query |
| Property page with units, reviews, average rating and review count | Query |
| My leases, with roommates | Query |
| Submit a maintenance request for a unit on an active lease | Insert |
| View my maintenance requests | Query |
| Write a review for a property I have leased | Insert |
| Delete my review | Delete |

Landlords

| Feature | CRUD |
|---|---|
| My properties and their units | Query |
| Add a property | Insert |
| Add a unit to my property | Insert |
| Edit a unit's rent and status | Update |
| Delete a unit that has no leases or requests | Delete |
| Maintenance dashboard, sorted by status and urgency | Query |
| Update a request's status | Update |
| Resolve a request with a date and cost | Update |

AI (`app/ai.py`)

- `classify_request` sends a new maintenance request to the Claude API, which returns a
  category, an urgency and a one-line reason.
- `predict_rent` looks up comparable units in the database, sends them to the Claude API, and
  gets back a fair rent for a new unit with a one-line explanation.
- Without an API key, or if a call fails, both fall back to keyword rules and a formula based
  on bedrooms and city, so the app always works.

## Test accounts

Login is by email only.

| Role | Email | Good for |
|---|---|---|
| Tenant | `amanda@example.com` | Active lease with roommates. Submit a request, write and delete a review. |
| Tenant | `ricky@example.com` | Active lease in William's building. Submit a request, write a review. |
| Tenant | `thomas@example.com` | Past leases only. Write a first review. |
| Tenant | `jared@example.com` | Past leases, two reviews. Delete a review. |
| Tenant | `elizabeth@example.com` | No leases. Shows the empty pages. |
| Landlord | `william@example.com` | Open requests at different urgencies. Update and resolve requests. Ricky's landlord. |
| Landlord | `charles@example.com` | Amanda's landlord. Unit 204 can be deleted. |
| Landlord | `danny@example.com` | 3 properties and 14 units. Add a property, add and edit units. |
| Landlord | `karl@example.com` | 1 property, 1 request in progress. |
