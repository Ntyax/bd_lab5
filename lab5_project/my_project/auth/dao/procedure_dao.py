from my_project.utils import db


class ProcedureDAO:
    def insert_employee(self, first_name, last_name, email, job_title, department_id):   # 2a
        return db.call_procedure("sp_insert_employee",
                                 (first_name, last_name, email, job_title, department_id))

    def assign_equipment(self, last_name, first_name, inventory_number, assigned_date):  # 2b
        return db.call_procedure("sp_assign_equipment",
                                 (last_name, first_name, inventory_number, assigned_date))

    def insert_nonames(self):                                                            # 2c
        return db.call_procedure("sp_insert_nonames")

    def ram_stat(self, func):                                                            # 2d
        return db.call_procedure("sp_ram_stat", (func,))

    def split_offices_random(self):                                                      # 2e
        return db.call_procedure("sp_split_offices_random")
