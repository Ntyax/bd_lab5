from datetime import date, datetime
from decimal import Decimal


def to_plain(value):
    """Перетворює типи MySQL, які JSON не вміє, на прості: Decimal->float, дата->рядок."""
    if isinstance(value, Decimal):
        return float(value)
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    return value


def row_to_plain(row):
    return {k: to_plain(v) for k, v in row.items()}
