import os
from datetime import date
from functools import wraps
from urllib.parse import urlsplit

import psycopg2
from dotenv import load_dotenv
from flask import (
    Flask,
    abort,
    flash,
    redirect,
    render_template,
    request,
    session,
    url_for,
)
from psycopg2 import errors

import ai
import db

load_dotenv()

app = Flask(__name__)
app.secret_key = os.environ["SECRET_KEY"]
app.config["DATABASE_URL"] = os.environ["DATABASE_URL"]
app.teardown_appcontext(db.close_db)

NAV_LINKS = {
    "tenant": [
        ("Browse Units", "tenant_units"),
        ("My Leases", "tenant_leases"),
        ("Maintenance Requests", "tenant_requests"),
        ("My Reviews", "tenant_reviews"),
    ],
    "landlord": [],
}

DB_ERROR_MESSAGES = [
    (psycopg2.OperationalError, "Could not reach the database. Please try again."),
    (errors.UniqueViolation, "That record already exists."),
    (errors.ForeignKeyViolation, "That record is linked to other records."),
    (errors.NotNullViolation, "A required value is missing."),
    (errors.CheckViolation, "One of the values is not allowed."),
]


def login_required(role=None):
    def decorator(view):
        @wraps(view)
        def wrapped(*args, **kwargs):
            if "person_id" not in session:
                return redirect(url_for("login"))
            if role and session["role"] != role:
                abort(403)
            return view(*args, **kwargs)

        return wrapped

    return decorator


@app.context_processor
def inject_nav_links():
    return {"nav_links": NAV_LINKS.get(session.get("role"), [])}


@app.template_filter("money")
def money(value):
    return "-" if value is None else f"${value:,.2f}"


def to_int(value):
    try:
        return int(value)
    except (TypeError, ValueError):
        return None


def to_money(value):
    try:
        number = round(float(value), 2)
    except (TypeError, ValueError):
        return None
    return number if 0 < number <= 999999.99 else None


@app.route("/")
def index():
    if session.get("role") in NAV_LINKS:
        return redirect(url_for(session["role"]))
    return redirect(url_for("login"))


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "GET":
        if "person_id" in session:
            return redirect(url_for("index"))
        return render_template("login.html")

    email = request.form.get("email", "").strip().lower()
    person = db.query(
        "select person_id, name from person where lower(email) = %s",
        (email,),
        one=True,
    )
    role = None
    if person:
        params = (person["person_id"],)
        if db.query(
            "select person_id from landlord where person_id = %s", params, one=True
        ):
            role = "landlord"
        elif db.query(
            "select person_id from tenant where person_id = %s", params, one=True
        ):
            role = "tenant"
    if role is None:
        flash("No account found for that email.", "error")
        return render_template("login.html", email=email)

    session.clear()
    session["person_id"] = person["person_id"]
    session["name"] = person["name"]
    session["role"] = role
    return redirect(url_for("index"))


@app.route("/logout")
def logout():
    session.clear()
    flash("You have been logged out.", "success")
    return redirect(url_for("login"))


@app.route("/tenant")
@login_required("tenant")
def tenant():
    row = db.query(
        "select university from tenant where person_id = %s",
        (session["person_id"],),
        one=True,
    )
    return render_template("tenant.html", university=row and row["university"])


@app.route("/landlord")
@login_required("landlord")
def landlord():
    row = db.query(
        "select company_name from landlord where person_id = %s",
        (session["person_id"],),
        one=True,
    )
    return render_template("landlord.html", company_name=row and row["company_name"])


@app.route("/tenant/units")
@login_required("tenant")
def tenant_units():
    city = request.args.get("city", "")
    max_rent = request.args.get("max_rent", "").strip()
    min_bedrooms = request.args.get("min_bedrooms", "").strip()
    conditions = ["property.property_id = unit.property_id", "status = 'available'"]
    params = []
    if city:
        conditions.append("city = %s")
        params.append(city)
    if max_rent:
        if to_money(max_rent) is None:
            flash("Max rent must be a number greater than 0.", "error")
        else:
            conditions.append("rent <= %s")
            params.append(to_money(max_rent))
    if min_bedrooms:
        if to_int(min_bedrooms) is None or to_int(min_bedrooms) < 0:
            flash("Min bedrooms must be a whole number, 0 or more.", "error")
        else:
            conditions.append("bedrooms >= %s")
            params.append(to_int(min_bedrooms))
    units = db.query(
        "select property.property_id, address, city, unit_no, bedrooms, bathrooms, sqft, "
        "rent, predicted_rent, rent <= predicted_rent as good_deal "
        "from property, unit where " + " and ".join(conditions) + " "
        "order by city, address, unit_no",
        params,
    )
    cities = db.query("select distinct city from property order by city")
    return render_template(
        "tenant_units.html",
        units=units,
        cities=cities,
        city=city,
        max_rent=max_rent,
        min_bedrooms=min_bedrooms,
    )


@app.route("/tenant/properties/<int:property_id>")
@login_required("tenant")
def tenant_property(property_id):
    prop = db.query(
        "select * from property where property_id = %s", (property_id,), one=True
    )
    if prop is None:
        flash("That property does not exist.", "error")
        return redirect(url_for("tenant_units"))
    units = db.query(
        "select unit_no, bedrooms, bathrooms, sqft, rent, predicted_rent, status "
        "from unit where property_id = %s order by unit_no",
        (property_id,),
    )
    reviews = db.query(
        "select name, rating, comment, review_date "
        "from review, person "
        "where review.tenant_id = person.person_id "
        "and property_id = %s "
        "order by review_date desc",
        (property_id,),
    )
    stats = db.query(
        "select avg(rating) as avg_rating, count(*) as review_count "
        "from review where property_id = %s",
        (property_id,),
        one=True,
    )
    return render_template(
        "property.html", prop=prop, units=units, reviews=reviews, stats=stats
    )


@app.route("/tenant/leases")
@login_required("tenant")
def tenant_leases():
    tenant_id = session["person_id"]
    leases = db.query(
        "select lease.lease_id, address, city, lease.unit_no, start_date, end_date, "
        "monthly_rent, deposit, lease.status "
        "from signs, lease, property "
        "where signs.tenant_id = %s "
        "and signs.lease_id = lease.lease_id "
        "and lease.property_id = property.property_id "
        "order by start_date desc",
        (tenant_id,),
    )
    rows = db.query(
        "select other.lease_id, name "
        "from signs mine, signs other, person "
        "where mine.tenant_id = %s "
        "and mine.lease_id = other.lease_id "
        "and other.tenant_id <> %s "
        "and other.tenant_id = person.person_id "
        "order by name",
        (tenant_id, tenant_id),
    )
    roommates = {}
    for row in rows:
        roommates.setdefault(row["lease_id"], []).append(row["name"])
    return render_template("leases.html", leases=leases, roommates=roommates)


def active_units(tenant_id):
    return db.query(
        "select lease.property_id, lease.unit_no, address "
        "from signs, lease, property "
        "where signs.tenant_id = %s "
        "and signs.lease_id = lease.lease_id "
        "and lease.property_id = property.property_id "
        "and lease.status = 'active' "
        "order by address, lease.unit_no",
        (tenant_id,),
    )


@app.route("/tenant/requests", methods=["GET", "POST"])
@login_required("tenant")
def tenant_requests():
    tenant_id = session["person_id"]
    units = active_units(tenant_id)
    if request.method == "POST":
        property_id, _, unit_no = request.form.get("unit", "").partition("|")
        description = request.form.get("description", "").strip()
        allowed = [(str(u["property_id"]), u["unit_no"]) for u in units]
        if (property_id, unit_no) not in allowed:
            flash("You can only submit requests for a unit on your active lease.", "error")
        elif not description or len(description) > 200:
            flash("Description is required and must be 200 characters or less.", "error")
        else:
            category, urgency = ai.classify_request(description)
            db.execute(
                "insert into maintenance_request "
                "values (%s, %s, %s, %s, %s, 'open', %s, null, null, %s, %s)",
                (
                    db.next_id("maintenance_request", "request_id"),
                    tenant_id,
                    int(property_id),
                    unit_no,
                    description,
                    date.today(),
                    category,
                    urgency,
                ),
            )
            flash(f"Request submitted. Tagged as {category}, {urgency} urgency.", "success")
        return redirect(url_for("tenant_requests"))
    requests_list = db.query(
        "select description, address, maintenance_request.unit_no, "
        "maintenance_request.status, submitted_date, resolved_date, ai_category, ai_urgency "
        "from maintenance_request, property "
        "where maintenance_request.property_id = property.property_id "
        "and tenant_id = %s "
        "order by submitted_date desc, request_id desc",
        (tenant_id,),
    )
    return render_template("tenant_requests.html", units=units, requests=requests_list)


@app.route("/tenant/reviews", methods=["GET", "POST"])
@login_required("tenant")
def tenant_reviews():
    tenant_id = session["person_id"]
    leased = db.query(
        "select distinct property.property_id, address, city "
        "from signs, lease, property "
        "where signs.tenant_id = %s "
        "and signs.lease_id = lease.lease_id "
        "and lease.property_id = property.property_id "
        "order by address",
        (tenant_id,),
    )
    reviews = db.query(
        "select review.property_id, address, city, rating, comment, review_date "
        "from review, property "
        "where review.property_id = property.property_id "
        "and tenant_id = %s "
        "order by review_date desc",
        (tenant_id,),
    )
    reviewed = [r["property_id"] for r in reviews]
    if request.method == "POST":
        property_id = to_int(request.form.get("property_id"))
        rating = to_int(request.form.get("rating"))
        comment = request.form.get("comment", "").strip()
        if property_id not in [p["property_id"] for p in leased]:
            flash("You can only review a property you have leased.", "error")
        elif property_id in reviewed:
            flash("You have already reviewed this property.", "error")
        elif rating is None or not 1 <= rating <= 5:
            flash("Rating must be between 1 and 5.", "error")
        elif len(comment) > 200:
            flash("Comment must be 200 characters or less.", "error")
        else:
            db.execute(
                "insert into review values (%s, %s, %s, %s, %s)",
                (tenant_id, property_id, rating, comment or None, date.today()),
            )
            flash("Review posted.", "success")
        return redirect(url_for("tenant_reviews"))
    can_review = [p for p in leased if p["property_id"] not in reviewed]
    return render_template("reviews.html", reviews=reviews, can_review=can_review)


@app.route("/tenant/reviews/<int:property_id>/delete", methods=["POST"])
@login_required("tenant")
def delete_review(property_id):
    params = (session["person_id"], property_id)
    if db.query(
        "select rating from review where tenant_id = %s and property_id = %s",
        params,
        one=True,
    ):
        db.execute("delete from review where tenant_id = %s and property_id = %s", params)
        flash("Review deleted.", "success")
    else:
        flash("That review does not exist.", "error")
    return redirect(url_for("tenant_reviews"))


@app.errorhandler(403)
def forbidden(error):
    return (
        render_template(
            "error.html",
            title="Access denied",
            message="You do not have permission to view this page.",
        ),
        403,
    )


@app.errorhandler(psycopg2.Error)
def database_error(error):
    message = "A database error occurred. Please try again."
    for error_type, text in DB_ERROR_MESSAGES:
        if isinstance(error, error_type):
            message = text
            break
    flash(message, "error")

    back = urlsplit(request.referrer or "")
    if back.netloc == request.host and (
        request.method == "POST" or back.path != request.path
    ):
        return redirect(request.referrer)
    return (
        render_template(
            "error.html",
            title="Something went wrong",
            message="The page could not be loaded.",
        ),
        500,
    )
