"""Тести без справжньої MySQL: підміняємо функції доступу до БД (utils.db).
Запуск:  pytest"""
import sys
import types

try:
    import pymysql  
except ImportError:
    fake = types.ModuleType("pymysql")

    class MySQLError(Exception):
        pass

    fake.MySQLError = MySQLError
    fake.connect = lambda **kw: None
    cursors = types.ModuleType("pymysql.cursors")
    cursors.DictCursor = object
    fake.cursors = cursors
    sys.modules["pymysql"] = fake
    sys.modules["pymysql.cursors"] = cursors
    import pymysql  

import pytest

from my_project import create_app
from my_project.utils import db


@pytest.fixture()
def client():
    app = create_app()
    app.testing = True
    return app.test_client()


def test_get_offices(client, monkeypatch):
    monkeypatch.setattr(db, "fetch_all", lambda sql, p=None: [{"office_id": 1, "city": "Київ", "address": "x"}])
    r = client.get("/api/offices")
    assert r.status_code == 200 and r.get_json()[0]["city"] == "Київ"


def test_not_found(client, monkeypatch):
    monkeypatch.setattr(db, "fetch_one", lambda sql, p=None: None)
    assert client.get("/api/offices/99").status_code == 404


def test_create_validation(client):
    r = client.post("/api/employees", json={"first_name": "X"})
    assert r.status_code == 400 and "last_name" in r.get_json()["error"]


def test_dates_and_decimals_are_json(client, monkeypatch):
    from datetime import date
    from decimal import Decimal
    row = {"item_id": 1, "serial_number": "s", "inventory_number": "INV-1", "model_id": 1,
           "status": "In Use", "purchase_date": date(2024, 1, 15)}
    monkeypatch.setattr(db, "fetch_one", lambda sql, p=None: row)
    assert client.get("/api/hardware-items/1").get_json()["purchase_date"] == "2024-01-15"
    monkeypatch.setattr(db, "fetch_one", lambda sql, p=None: {
        "cpu_id": 1, "cpu_name": "x", "cpu_ghz": Decimal("3.2"), "cpu_cores": 4})
    assert client.get("/api/processors/1").get_json()["cpu_ghz"] == 3.2


def test_employees_with_equipment_grouping(client, monkeypatch):
    rows = [
        {"employee_id": 1, "first_name": "A", "last_name": "B", "item_id": 1,
         "inventory_number": "INV-1", "assigned_date": None, "return_date": None},
        {"employee_id": 1, "first_name": "A", "last_name": "B", "item_id": 2,
         "inventory_number": "INV-2", "assigned_date": None, "return_date": None},
        {"employee_id": 2, "first_name": "C", "last_name": "D", "item_id": None,
         "inventory_number": None, "assigned_date": None, "return_date": None},
    ]
    monkeypatch.setattr(db, "fetch_all", lambda sql, p=None: rows)
    data = client.get("/api/employees/equipment").get_json()
    assert len(data[0]["equipment"]) == 2 and data[1]["equipment"] == []


def test_procedure_assign_equipment(client, monkeypatch):
    calls = []

    def fake_call(name, args=()):
        calls.append((name, args))
        return [{"assignment_id": 15, "employee_id": 10, "item_id": 3}]

    monkeypatch.setattr(db, "call_procedure", fake_call)
    r = client.post("/api/procedures/assign-equipment",
                    json={"last_name": "Мороз", "first_name": "Тетяна", "inventory_number": "INV-0003"})
    assert r.status_code == 201 and r.get_json()["assignment_id"] == 15
    assert calls == [("sp_assign_equipment", ("Мороз", "Тетяна", "INV-0003", None))]


def test_procedure_stat(client, monkeypatch):
    from decimal import Decimal
    monkeypatch.setattr(db, "call_procedure",
                        lambda n, a=(): [{"func": "AVG", "result": Decimal("19.20")}])
    assert client.get("/api/procedures/ram-stat?func=AVG").get_json()["result"] == 19.2
    assert client.get("/api/procedures/ram-stat?func=XXX").status_code == 400


def test_trigger_error_becomes_400(client, monkeypatch):
    def boom(sql, params=None):
        raise pymysql.MySQLError(1644, "maintenance_records.item_id: such hardware item does not exist")

    monkeypatch.setattr(db, "execute", boom)
    r = client.post("/api/maintenance-records", json={"item_id": 999, "description": "x"})
    assert r.status_code == 400 and "does not exist" in r.get_json()["error"]
