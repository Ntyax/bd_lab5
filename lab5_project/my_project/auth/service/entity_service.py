from my_project.auth.dao import entity_dao as d
from my_project.auth.domain import models as m
from my_project.auth.service.base_service import BaseService
from my_project.utils.serialize import row_to_plain


def _svc(name, dao, dto, required):
    return type(name, (BaseService,), dict(dao=dao(), dto=dto, required=required, name=name))()


type_service = _svc("EquipmentType", d.EquipmentTypeDAO, m.EquipmentType, ["type_name"])
manufacturer_service = _svc("Manufacturer", d.ManufacturerDAO, m.Manufacturer, ["manufacturer_name"])
processor_service = _svc("Processor", d.ProcessorDAO, m.Processor, ["cpu_name", "cpu_ghz", "cpu_cores"])
model_service = _svc("EquipmentModel", d.EquipmentModelDAO, m.EquipmentModel,
                     ["model_name", "type_id", "manufacturer_id"])
config_service = _svc("ComputerConfiguration", d.ComputerConfigurationDAO, m.ComputerConfiguration,
                      ["item_id", "cpu_id", "ram_gb", "storage_gb", "os"])
assignment_service = _svc("EquipmentAssignment", d.EquipmentAssignmentDAO, m.EquipmentAssignment,
                          ["item_id", "employee_id", "assigned_date"])
maintenance_service = _svc("MaintenanceRecord", d.MaintenanceRecordDAO, m.MaintenanceRecord,
                           ["item_id", "description"])


class OfficeService(BaseService):
    dao, dto, name = d.OfficeDAO(), m.Office, "Office"
    required = ["city", "address"]

    def departments_of(self, office_id):          
        return self.related(office_id, d.DepartmentDAO(), "office_id", m.Department)

    def workplaces_of(self, office_id):
        return self.related(office_id, d.WorkplaceDAO(), "office_id", m.Workplace)


class DepartmentService(BaseService):
    dao, dto, name = d.DepartmentDAO(), m.Department, "Department"
    required = ["department_name", "office_id"]

    def employees_of(self, department_id):        
        return self.related(department_id, d.EmployeeDAO(), "department_id", m.Employee)


class EmployeeService(BaseService):
    dao, dto, name = d.EmployeeDAO(), m.Employee, "Employee"
    required = ["first_name", "last_name", "email", "job_title", "department_id"]

    def equipment_of(self, employee_id):          
        self.get_one(employee_id)
        return [row_to_plain(r) for r in self.dao.find_equipment(employee_id)]

    def all_with_equipment(self):
        """Для кожного працівника — список усього його обладнання (M:M)."""
        result = {}
        for r in self.dao.find_all_with_equipment():
            item = result.setdefault(r["employee_id"], {
                "employee_id": r["employee_id"], "first_name": r["first_name"],
                "last_name": r["last_name"], "equipment": []})
            if r["item_id"] is not None:
                item["equipment"].append(row_to_plain({
                    "item_id": r["item_id"], "inventory_number": r["inventory_number"],
                    "assigned_date": r["assigned_date"], "return_date": r["return_date"]}))
        return list(result.values())


class WorkplaceService(BaseService):
    dao, dto, name = d.WorkplaceDAO(), m.Workplace, "Workplace"
    required = ["office_id", "room_number", "desk_identifier"]


class HardwareItemService(BaseService):
    dao, dto, name = d.HardwareItemDAO(), m.HardwareItem, "HardwareItem"
    required = ["serial_number", "inventory_number", "model_id", "purchase_date"]

    def employees_of(self, item_id):              # M:M
        self.get_one(item_id)
        return [row_to_plain(r) for r in self.dao.find_employees(item_id)]

    def maintenance_of(self, item_id):            # 1:M без FK (лаб. 5)
        return self.related(item_id, d.MaintenanceRecordDAO(), "item_id", m.MaintenanceRecord)


office_service = OfficeService()
department_service = DepartmentService()
employee_service = EmployeeService()
workplace_service = WorkplaceService()
item_service = HardwareItemService()


class LogService:
    def employee_deletes(self):
        return [row_to_plain(r) for r in d.LogDAO().employee_deletes()]

    def item_updates(self):
        return [row_to_plain(r) for r in d.LogDAO().item_updates()]
