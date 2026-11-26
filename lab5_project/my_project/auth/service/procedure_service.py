from my_project.auth.dao.procedure_dao import ProcedureDAO
from my_project.utils.errors import ValidationError
from my_project.utils.serialize import row_to_plain


def _require(data, *fields):
    if not isinstance(data, dict):
        raise ValidationError("JSON body is required")
    missing = [f for f in fields if data.get(f) in (None, "")]
    if missing:
        raise ValidationError(f"Missing fields: {', '.join(missing)}")


class ProcedureService:
    dao = ProcedureDAO()

    def insert_employee(self, data):                                   # 2a
        _require(data, "first_name", "last_name", "email", "job_title", "department_id")
        rows = self.dao.insert_employee(data["first_name"], data["last_name"], data["email"],
                                        data["job_title"], data["department_id"])
        return row_to_plain(rows[0])

    def assign_equipment(self, data):                                  # 2b
        _require(data, "last_name", "first_name", "inventory_number")
        rows = self.dao.assign_equipment(data["last_name"], data["first_name"],
                                         data["inventory_number"], data.get("assigned_date"))
        return row_to_plain(rows[0])

    def insert_nonames(self):                                          # 2c
        return row_to_plain(self.dao.insert_nonames()[0])

    def ram_stat(self, func):                                          # 2d
        if func is None or func.upper() not in ("MAX", "MIN", "SUM", "AVG"):
            raise ValidationError("func must be one of: MAX, MIN, SUM, AVG")
        return row_to_plain(self.dao.ram_stat(func)[0])

    def split_offices_random(self):                                    # 2e
        return row_to_plain(self.dao.split_offices_random()[0])
