from flask import jsonify, request

from my_project.auth.service import entity_service as s


def crud(service):
    def get_all():
        return jsonify(service.get_all())

    def get_one(item_id):
        return jsonify(service.get_one(item_id))

    def create():
        return jsonify(service.create(request.get_json(silent=True))), 201

    def update(item_id):
        return jsonify(service.update(item_id, request.get_json(silent=True)))

    def delete(item_id):
        service.delete(item_id)
        return "", 204

    return get_all, get_one, create, update, delete


CRUD_SERVICES = {
    "offices": s.office_service,
    "equipment-types": s.type_service,
    "manufacturers": s.manufacturer_service,
    "processors": s.processor_service,
    "departments": s.department_service,
    "employees": s.employee_service,
    "workplaces": s.workplace_service,
    "equipment-models": s.model_service,
    "hardware-items": s.item_service,
    "computer-configurations": s.config_service,
    "equipment-assignments": s.assignment_service,
    "maintenance-records": s.maintenance_service,
}


def departments_of_office(item_id):
    return jsonify(s.office_service.departments_of(item_id))


def workplaces_of_office(item_id):
    return jsonify(s.office_service.workplaces_of(item_id))


def employees_of_department(item_id):
    return jsonify(s.department_service.employees_of(item_id))


def equipment_of_employee(item_id):
    return jsonify(s.employee_service.equipment_of(item_id))


def employees_with_equipment():
    return jsonify(s.employee_service.all_with_equipment())


def employees_of_item(item_id):
    return jsonify(s.item_service.employees_of(item_id))


def maintenance_of_item(item_id):
    return jsonify(s.item_service.maintenance_of(item_id))


def employee_delete_log():
    return jsonify(s.LogService().employee_deletes())


def item_update_log():
    return jsonify(s.LogService().item_updates())
