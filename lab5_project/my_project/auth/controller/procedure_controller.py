from flask import jsonify, request

from my_project.auth.service.procedure_service import ProcedureService

service = ProcedureService()


def insert_employee():                                 # 2a
    return jsonify(service.insert_employee(request.get_json(silent=True))), 201


def assign_equipment():                                # 2b
    return jsonify(service.assign_equipment(request.get_json(silent=True))), 201


def insert_nonames():                                  # 2c
    return jsonify(service.insert_nonames()), 201


def ram_stat():                                        # 2d
    return jsonify(service.ram_stat(request.args.get("func")))


def split_offices_random():                            # 2e
    return jsonify(service.split_offices_random()), 201
