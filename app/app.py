import os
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

import db

load_dotenv()

app = Flask(__name__)
app.secret_key = os.environ["SECRET_KEY"]
app.config["DATABASE_URL"] = os.environ["DATABASE_URL"]
app.teardown_appcontext(db.close_db)

UPCOMING_LINKS = {
    "tenant": ["Browse Units", "My Leases", "Maintenance Requests", "My Reviews"],
    "landlord": ["My Properties", "Maintenance Dashboard"],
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
def inject_upcoming_links():
    return {"upcoming_links": UPCOMING_LINKS.get(session.get("role"), [])}


@app.route("/")
def index():
    if session.get("role") in UPCOMING_LINKS:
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
