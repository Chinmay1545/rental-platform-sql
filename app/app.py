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
    "landlord": [
        ("My Properties", "landlord_properties"),
        ("Maintenance Dashboard", "landlord_requests"),
    ],
}

PROPERTY_TYPES = ["apartment", "house", "townhouse", "condo"]
UNIT_STATUSES = ["available", "occupied", "maintenance"]
NAV_PARENT = {
    "tenant_property": "tenant_units",
    "new_property": "landlord_properties",
    "new_unit": "landlord_properties",
    "edit_unit": "landlord_properties",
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
    return {
        "nav_links": NAV_LINKS.get(session.get("role"), []),
        "active": NAV_PARENT.get(request.endpoint, request.endpoint),
    }


@app.template_filter("money")
def money(value):
    return "-" if value is None else f"${value:,.2f}"


def to_int(value):
    try:
        return int(value)
    except (TypeError, ValueError):
        return None


def to_positive(value, high=999999.99, places=2):
    try:
        number = round(float(value), places)
    except (TypeError, ValueError):
        return None
    return number if 0 < number <= high else None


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
        if to_positive(max_rent) is None:
            flash("Max rent must be a number greater than 0.", "error")
        else:
            conditions.append("rent <= %s")
            params.append(to_positive(max_rent))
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
        "select lease.lease_id, lease.property_id, address, city, lease.unit_no, start_date, end_date, "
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
            category, urgency, reason = ai.classify_request(description)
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
            message = f"Request submitted. Tagged as {category}, {urgency} urgency."
            flash(f"{message} {reason}" if reason else message, "success")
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
    return render_template(
        "tenant_requests.html", units=units, requests=requests_list, form=request.form
    )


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
        "and lease.status in ('active', 'ended') "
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
    return render_template(
        "reviews.html", reviews=reviews, can_review=can_review, form=request.form
    )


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


def own_property(property_id):
    prop = db.query(
        "select property_id, address, city from property "
        "where property_id = %s and landlord_id = %s",
        (property_id, session["person_id"]),
        one=True,
    )
    if prop is None:
        abort(403)
    return prop


@app.route("/landlord/properties")
@login_required("landlord")
def landlord_properties():
    properties = db.query(
        "select * from property where landlord_id = %s order by property_id",
        (session["person_id"],),
    )
    rows = db.query(
        "select unit.* from unit, property "
        "where unit.property_id = property.property_id "
        "and landlord_id = %s "
        "order by unit_no",
        (session["person_id"],),
    )
    units = {}
    for row in rows:
        units.setdefault(row["property_id"], []).append(row)
    return render_template("landlord_properties.html", properties=properties, units=units)


@app.route("/landlord/properties/new", methods=["GET", "POST"])
@login_required("landlord")
def new_property():
    form = request.form
    if request.method == "POST":
        address = form.get("address", "").strip()
        city = form.get("city", "").strip().title()
        state = form.get("state", "").strip().upper()
        zip_code = form.get("zip", "").strip()
        year_built = form.get("year_built", "").strip()
        if not address or len(address) > 150:
            flash("Address is required and must be 150 characters or less.", "error")
        elif not city or len(city) > 50:
            flash("City is required and must be 50 characters or less.", "error")
        elif len(state) != 2 or not state.isalpha():
            flash("State must be 2 letters.", "error")
        elif len(zip_code) != 5 or not zip_code.isdigit():
            flash("Zip must be 5 digits.", "error")
        elif form.get("type") not in PROPERTY_TYPES:
            flash("Choose a property type.", "error")
        elif year_built and not 1800 < (to_int(year_built) or 0) <= date.today().year:
            flash(f"Year built must be between 1801 and {date.today().year}.", "error")
        else:
            db.execute(
                "insert into property values (%s, %s, %s, %s, %s, %s, %s, %s)",
                (
                    db.next_id("property", "property_id"),
                    session["person_id"],
                    address,
                    city,
                    state,
                    zip_code,
                    form["type"],
                    to_int(year_built),
                ),
            )
            flash("Property added.", "success")
            return redirect(url_for("landlord_properties"))
    return render_template("property_form.html", form=form, types=PROPERTY_TYPES)


@app.route("/landlord/properties/<int:property_id>/units/new", methods=["GET", "POST"])
@login_required("landlord")
def new_unit(property_id):
    prop = own_property(property_id)
    form = request.form
    if request.method == "POST":
        unit_no = form.get("unit_no", "").strip()
        bedrooms = to_int(form.get("bedrooms"))
        bathrooms = to_positive(form.get("bathrooms"), 99.9, 1)
        sqft = form.get("sqft", "").strip()
        rent = to_positive(form.get("rent"))
        if not 0 < len(unit_no) <= 10 or not unit_no.replace("-", "").isalnum():
            flash("Unit number must be 1 to 10 letters, numbers or hyphens.", "error")
        elif bedrooms is None or not 0 <= bedrooms <= 20:
            flash("Bedrooms must be a whole number from 0 to 20.", "error")
        elif bathrooms is None:
            flash("Bathrooms must be a number greater than 0 and at most 99.9.", "error")
        elif sqft and not 0 < (to_int(sqft) or 0) <= 100000:
            flash("Square feet must be a whole number from 1 to 100,000.", "error")
        elif rent is None:
            flash("Rent must be a number greater than 0 and at most 999,999.99.", "error")
        elif form.get("status") not in UNIT_STATUSES:
            flash("Choose a unit status.", "error")
        elif db.query(
            "select unit_no from unit where property_id = %s and unit_no = %s",
            (property_id, unit_no),
            one=True,
        ):
            flash(f"Unit {unit_no} already exists in this property.", "error")
        else:
            units = "select city, bedrooms, bathrooms, sqft, rent from property, unit where property.property_id = unit.property_id"
            comparables = db.query(units + " and city = %s", (prop["city"],)) or db.query(units)
            predicted, reason = ai.predict_rent(prop["city"], bedrooms, bathrooms, to_int(sqft), comparables)
            db.execute(
                "insert into unit values (%s, %s, %s, %s, %s, %s, %s, %s)",
                (property_id, unit_no, bedrooms, bathrooms, to_int(sqft), rent, form["status"], predicted),
            )
            message = f"Unit {unit_no} added. Predicted rent is ${predicted:,.2f}."
            flash(f"{message} {reason}" if reason else message, "success")
            return redirect(url_for("landlord_properties"))
    return render_template("unit_form.html", form=form, prop=prop, statuses=UNIT_STATUSES)


@app.route(
    "/landlord/properties/<int:property_id>/units/<unit_no>/edit", methods=["GET", "POST"]
)
@login_required("landlord")
def edit_unit(property_id, unit_no):
    prop = own_property(property_id)
    unit = db.query(
        "select * from unit where property_id = %s and unit_no = %s",
        (property_id, unit_no),
        one=True,
    )
    if unit is None:
        flash("That unit does not exist.", "error")
        return redirect(url_for("landlord_properties"))
    if request.method == "POST":
        rent = to_positive(request.form.get("rent"))
        status = request.form.get("status")
        if rent is None:
            flash("Rent must be a number greater than 0 and at most 999,999.99.", "error")
        elif status not in UNIT_STATUSES:
            flash("Choose a unit status.", "error")
        elif status == "available" and db.query(
            "select lease_id from lease "
            "where property_id = %s and unit_no = %s and status = 'active'",
            (property_id, unit_no),
            one=True,
        ):
            flash(f"Unit {unit_no} has an active lease and cannot be marked available.", "error")
        else:
            db.execute(
                "update unit set rent = %s, status = %s "
                "where property_id = %s and unit_no = %s",
                (rent, status, property_id, unit_no),
            )
            flash(f"Unit {unit_no} updated.", "success")
            return redirect(url_for("landlord_properties"))
    return render_template("unit_edit.html", prop=prop, unit=unit, statuses=UNIT_STATUSES)


@app.route(
    "/landlord/properties/<int:property_id>/units/<unit_no>/delete", methods=["POST"]
)
@login_required("landlord")
def delete_unit(property_id, unit_no):
    own_property(property_id)
    params = (property_id, unit_no)
    if not db.query(
        "select unit_no from unit where property_id = %s and unit_no = %s", params, one=True
    ):
        flash("That unit does not exist.", "error")
        return redirect(url_for("landlord_properties"))
    history = db.query(
        "select count(*) as n from lease where property_id = %s and unit_no = %s",
        params,
        one=True,
    )["n"] + db.query(
        "select count(*) as n from maintenance_request where property_id = %s and unit_no = %s",
        params,
        one=True,
    )["n"]
    if history:
        flash("This unit has leases or maintenance requests and cannot be deleted.", "error")
    else:
        db.execute("delete from unit where property_id = %s and unit_no = %s", params)
        flash(f"Unit {unit_no} deleted.", "success")
    return redirect(url_for("landlord_properties"))


@app.route("/landlord/requests")
@login_required("landlord")
def landlord_requests():
    requests_list = db.query(
        "select request_id, address, maintenance_request.unit_no, name, description, "
        "maintenance_request.status, submitted_date, resolved_date, cost, ai_category, ai_urgency "
        "from maintenance_request, property, person "
        "where maintenance_request.property_id = property.property_id "
        "and maintenance_request.tenant_id = person.person_id "
        "and landlord_id = %s "
        "order by case maintenance_request.status when 'open' then 1 when 'in_progress' then 2 else 3 end, "
        "case ai_urgency when 'emergency' then 1 when 'high' then 2 when 'medium' then 3 else 4 end, "
        "submitted_date desc",
        (session["person_id"],),
    )
    return render_template("landlord_requests.html", requests=requests_list, today=date.today())


def own_open_request(request_id):
    row = db.query(
        "select submitted_date, maintenance_request.status "
        "from maintenance_request, property "
        "where maintenance_request.property_id = property.property_id "
        "and request_id = %s "
        "and landlord_id = %s",
        (request_id, session["person_id"]),
        one=True,
    )
    if row is None:
        abort(403)
    if row["status"] == "resolved":
        flash("That request is already resolved.", "error")
        return None
    return row


@app.route("/landlord/requests/<int:request_id>/status", methods=["POST"])
@login_required("landlord")
def update_request_status(request_id):
    status = request.form.get("status")
    if not own_open_request(request_id):
        return redirect(url_for("landlord_requests"))
    if status not in ["open", "in_progress"]:
        flash("Status must be open or in progress.", "error")
    else:
        db.execute(
            "update maintenance_request set status = %s where request_id = %s",
            (status, request_id),
        )
        flash(f"Request {request_id} marked {status.replace('_', ' ')}.", "success")
    return redirect(url_for("landlord_requests"))


@app.route("/landlord/requests/<int:request_id>/resolve", methods=["POST"])
@login_required("landlord")
def resolve_request(request_id):
    row = own_open_request(request_id)
    if not row:
        return redirect(url_for("landlord_requests"))
    cost = request.form.get("cost", "").strip()
    try:
        resolved_date = date.fromisoformat(request.form.get("resolved_date", ""))
    except ValueError:
        resolved_date = None
    if resolved_date is None:
        flash("Enter a valid resolved date.", "error")
    elif resolved_date < row["submitted_date"]:
        flash(f"Resolved date must be on or after {row['submitted_date']}.", "error")
    elif resolved_date > date.today():
        flash("Resolved date cannot be in the future.", "error")
    elif cost and to_positive(cost) is None:
        flash("Cost must be greater than 0 and at most 999,999.99, or left empty.", "error")
    else:
        db.execute(
            "update maintenance_request "
            "set status = 'resolved', resolved_date = %s, cost = %s "
            "where request_id = %s",
            (resolved_date, to_positive(cost), request_id),
        )
        flash(f"Request {request_id} resolved.", "success")
    return redirect(url_for("landlord_requests"))


def error_page(title, message, code):
    return render_template("error.html", title=title, message=message), code


@app.errorhandler(403)
def forbidden(error):
    return error_page("Access denied", "You do not have permission to view this page.", 403)


@app.errorhandler(404)
def not_found(error):
    return error_page("Page not found", "That page does not exist.", 404)


@app.errorhandler(405)
def not_allowed(error):
    return error_page("Page not found", "That page cannot be opened directly.", 405)


@app.errorhandler(500)
def server_error(error):
    return error_page("Something went wrong", "Please go back and try again.", 500)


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
    return error_page("Something went wrong", "The page could not be loaded.", 500)
