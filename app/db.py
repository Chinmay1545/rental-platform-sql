import psycopg2
from flask import current_app, g
from psycopg2.extras import RealDictCursor
from psycopg2.sql import SQL, Identifier


def get_db():
    if "db" not in g:
        g.db = psycopg2.connect(
            current_app.config["DATABASE_URL"], cursor_factory=RealDictCursor
        )
    return g.db


def close_db(exc=None):
    db = g.pop("db", None)
    if db is not None:
        db.close()


def query(sql, params=None, one=False):
    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute(sql, params)
            if one:
                row = cur.fetchone()
                return dict(row) if row else None
            return [dict(row) for row in cur.fetchall()]
    except psycopg2.Error:
        db.rollback()
        raise


def execute(sql, params=None):
    db = get_db()
    try:
        with db.cursor() as cur:
            cur.execute(sql, params)
        db.commit()
    except psycopg2.Error:
        db.rollback()
        raise


def next_id(table, column):
    sql = SQL("select coalesce(max({}), 0) + 1 as next_id from {}").format(
        Identifier(column), Identifier(table)
    )
    return query(sql, one=True)["next_id"]
