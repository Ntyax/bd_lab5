from contextlib import closing

import pymysql
from flask import current_app
from pymysql.cursors import DictCursor


def get_connection():
    cfg = current_app.config["DB"]
    return pymysql.connect(
        host=cfg["host"],
        port=cfg.get("port", 3306),
        user=cfg["user"],
        password=cfg["password"],
        database=cfg["database"],
        charset="utf8mb4",
        cursorclass=DictCursor,   
        autocommit=True,
    )


def fetch_all(sql, params=None):
    with closing(get_connection()) as conn, conn.cursor() as cur:
        cur.execute(sql, params or ())
        return cur.fetchall()


def fetch_one(sql, params=None):
    with closing(get_connection()) as conn, conn.cursor() as cur:
        cur.execute(sql, params or ())
        return cur.fetchone()


def execute(sql, params=None):
    with closing(get_connection()) as conn, conn.cursor() as cur:
        cur.execute(sql, params or ())
        return cur.lastrowid, cur.rowcount


def call_procedure(name, args=()):
    with closing(get_connection()) as conn, conn.cursor() as cur:
        cur.callproc(name, args)
        return cur.fetchall()
