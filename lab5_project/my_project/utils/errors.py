class NotFoundError(Exception):
    """Запису не знайдено -> HTTP 404."""


class ValidationError(Exception):
    """Клієнт надіслав некоректні дані -> HTTP 400."""
