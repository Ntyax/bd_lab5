from flask import Blueprint

from my_project.auth.controller import entity_controller as ec
from my_project.auth.controller import procedure_controller as pc

api = Blueprint("api", __name__, url_prefix="/api")

for path, service in ec.CRUD_SERVICES.items():
    get_all, get_one, create, update, delete = ec.crud(service)
    api.add_url_rule(f"/{path}", f"{path}_all", get_all, methods=["GET"])
    api.add_url_rule(f"/{path}", f"{path}_create", create, methods=["POST"])
    api.add_url_rule(f"/{path}/<int:item_id>", f"{path}_one", get_one, methods=["GET"])
    api.add_url_rule(f"/{path}/<int:item_id>", f"{path}_update", update, methods=["PUT"])
    api.add_url_rule(f"/{path}/<int:item_id>", f"{path}_delete", delete, methods=["DELETE"])

api.add_url_rule("/offices/<int:item_id>/departments", "office_departments", ec.departments_of_office)      
api.add_url_rule("/offices/<int:item_id>/workplaces", "office_workplaces", ec.workplaces_of_office)         
api.add_url_rule("/departments/<int:item_id>/employees", "dept_employees", ec.employees_of_department)      
api.add_url_rule("/employees/equipment", "employees_equipment", ec.employees_with_equipment)                
api.add_url_rule("/employees/<int:item_id>/equipment", "employee_equipment", ec.equipment_of_employee)      
api.add_url_rule("/hardware-items/<int:item_id>/employees", "item_employees", ec.employees_of_item)         
api.add_url_rule("/hardware-items/<int:item_id>/maintenance", "item_maintenance", ec.maintenance_of_item)   
api.add_url_rule("/logs/employee-deletes", "log_emp_del", ec.employee_delete_log)
api.add_url_rule("/logs/item-updates", "log_item_upd", ec.item_update_log)

api.add_url_rule("/procedures/insert-employee", "p_insert_employee", pc.insert_employee, methods=["POST"])
api.add_url_rule("/procedures/assign-equipment", "p_assign", pc.assign_equipment, methods=["POST"])
api.add_url_rule("/procedures/insert-nonames", "p_nonames", pc.insert_nonames, methods=["POST"])
api.add_url_rule("/procedures/ram-stat", "p_stat", pc.ram_stat, methods=["GET"])
api.add_url_rule("/procedures/split-offices-random", "p_split", pc.split_offices_random, methods=["POST"])


def register_routes(app):
    app.register_blueprint(api)
