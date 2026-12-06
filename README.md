# CSE 412 Student Rental Platform

## Setup

From the repo root:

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

## Features

- Tenants: browse units, property page with reviews, my leases, maintenance requests, my reviews
- Landlords: my properties (add property, add, edit and delete units), maintenance dashboard
- AI (`app/ai.py`): `classify_request` tags requests with a category and urgency,
  `predict_rent` sets the predicted rent for new units

## Test accounts

Login is by email only.

| Role | Email |
|---|---|
| Tenant | `amanda.brown48@example.com` |
| Tenant | `thomas.coleman54@example.com` |
| Tenant | `jared.johnson2@example.com` |
| Tenant | `elizabeth.aguilar58@example.com` |
| Landlord | `karl.page37@example.com` |
| Landlord | `danny.lee39@example.com` |
| Landlord | `william.santos84@example.com` |
| Landlord | `charles.wolfe1@example.com` |
