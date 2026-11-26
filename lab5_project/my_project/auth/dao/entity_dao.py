from my_project.auth.dao.base_dao import BaseDAO
from my_project.utils import db


class OfficeDAO(BaseDAO):
    table, pk, columns = "offices", "office_id", ["city", "address"]


class EquipmentTypeDAO(BaseDAO):
    table, pk, columns = "equipment_types", "type_id", ["type_name"]


class ManufacturerDAO(BaseDAO):
    table, pk, columns = "manufacturers", "manufacturer_id", ["manufacturer_name"]


class ProcessorDAO(BaseDAO):
    table, pk, columns = "processors", "cpu_id", ["cpu_name", "cpu_ghz", "cpu_cores"]


class DepartmentDAO(BaseDAO):
    table, pk, columns = "departments", "department_id", ["department_name", "office_id"]


class EmployeeDAO(BaseDAO):
    table, pk = "employees", "employee_id"
    columns = ["first_name", "last_name", "email", "job_title", "department_id"]

    def find_equipment(self, employee_id):
        return db.fetch_all(
            "SELECT h.*, a.assignment_id, a.assigned_date, a.return_date "
            "FROM hardware_items h "
            "JOIN equipment_assignments a ON a.item_id = h.item_id "
            "WHERE a.employee_id = %s", (employee_id,))

    def find_all_with_equipment(self):
        return db.fetch_all(
            "SELECT e.employee_id, e.first_name, e.last_name, "
            "       h.item_id, h.inventory_number, a.assigned_date, a.return_date "
            "FROM employees e "
            "LEFT JOIN equipment_assignments a ON a.employee_id = e.employee_id "
            "LEFT JOIN hardware_items h ON h.item_id = a.item_id "
            "ORDER BY e.employee_id, h.item_id")


class WorkplaceDAO(BaseDAO):
    table, pk = "workplaces", "workplace_id"
    columns = ["office_id", "room_number", "desk_identifier"]


class EquipmentModelDAO(BaseDAO):
    table, pk = "equipment_models", "model_id"
    columns = ["model_name", "type_id", "manufacturer_id"]


class HardwareItemDAO(BaseDAO):
    table, pk = "hardware_items", "item_id"
    columns = ["serial_number", "inventory_number", "model_id", "status", "purchase_date"]

    def find_employees(self, item_id):
        return db.fetch_all(
            "SELECT e.*, a.assignment_id, a.assigned_date, a.return_date "
            "FROM employees e "
            "JOIN equipment_assignments a ON a.employee_id = e.employee_id "
            "WHERE a.item_id = %s", (item_id,))


class ComputerConfigurationDAO(BaseDAO):
    table, pk = "computer_configurations", "config_id"
    columns = ["item_id", "cpu_id", "ram_gb", "storage_gb", "os"]


class EquipmentAssignmentDAO(BaseDAO):
    table, pk = "equipment_assignments", "assignment_id"
    columns = ["item_id", "employee_id", "workplace_id", "assigned_date", "return_date"]


class MaintenanceRecordDAO(BaseDAO):            
    table, pk = "maintenance_records", "record_id"
    columns = ["item_id", "description", "cost"]


class LogDAO:
    def employee_deletes(self):
        return db.fetch_all("SELECT * FROM employees_delete_log ORDER BY log_id DESC")

    def item_updates(self):
        return db.fetch_all("SELECT * FROM hardware_items_update_log ORDER BY log_id DESC")
