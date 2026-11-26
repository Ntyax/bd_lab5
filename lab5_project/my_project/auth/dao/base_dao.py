from my_project.utils import db


class BaseDAO:
    table = None          # назва таблиці
    pk = None             # первинний ключ
    columns = []          # стовпці без первинного ключа

    def find_all(self):
        return db.fetch_all(f"SELECT * FROM {self.table}")

    def find_by_id(self, item_id):
        return db.fetch_one(f"SELECT * FROM {self.table} WHERE {self.pk} = %s", (item_id,))

    def find_by(self, column, value):
        """Усі рядки, де column = value (column — лише зі списку відомих стовпців)."""
        if column not in self.columns:
            raise ValueError(f"unknown column {column}")
        return db.fetch_all(f"SELECT * FROM {self.table} WHERE {column} = %s", (value,))

    def create(self, data):
        cols = [c for c in self.columns if c in data]
        sql = (f"INSERT INTO {self.table} ({', '.join(cols)}) "
               f"VALUES ({', '.join(['%s'] * len(cols))})")
        new_id, _ = db.execute(sql, [data[c] for c in cols])
        return new_id

    def update(self, item_id, data):
        cols = [c for c in self.columns if c in data]
        if not cols:
            return 0
        sql = (f"UPDATE {self.table} SET {', '.join(c + ' = %s' for c in cols)} "
               f"WHERE {self.pk} = %s")
        _, rows = db.execute(sql, [data[c] for c in cols] + [item_id])
        return rows

    def delete(self, item_id):
        _, rows = db.execute(f"DELETE FROM {self.table} WHERE {self.pk} = %s", (item_id,))
        return rows
