import os

import pymysql
import yaml
from flask import Flask, jsonify

from my_project.auth.route import register_routes
from my_project.utils.errors import NotFoundError, ValidationError


def create_app(config_path=None):
    """Фабрика застосунку: читає app.yml, реєструє маршрути та обробники помилок."""
    app = Flask(__name__)

    if config_path is None:
        config_path = os.path.join(os.path.dirname(__file__), "..", "config", "app.yml")
    with open(config_path, encoding="utf-8") as f:
        app.config["DB"] = yaml.safe_load(f)["db"]

    register_routes(app)

    @app.errorhandler(NotFoundError)
    def handle_not_found(e):
        return jsonify(error=str(e)), 404

    @app.errorhandler(ValidationError)
    def handle_validation(e):
        return jsonify(error=str(e)), 400

    @app.errorhandler(pymysql.MySQLError)
    def handle_mysql(e):
        message = e.args[1] if len(e.args) > 1 else str(e)
        return jsonify(error=message), 400

    return app
