from dataclasses import dataclass, asdict
from datetime import date, datetime
from decimal import Decimal
from typing import Optional

from my_project.utils.serialize import to_plain


class _Base:
    @classmethod
    def from_row(cls, row):
        return cls(**{name: row.get(name) for name in cls.__dataclass_fields__})

    def to_dict(self):
        return {k: to_plain(v) for k, v in asdict(self).items()}


@dataclass
class Office(_Base):
    office_id: int
    city: str
    address: str


@dataclass
class EquipmentType(_Base):
    type_id: int
    type_name: str


@dataclass
class Manufacturer(_Base):
    manufacturer_id: int
    manufacturer_name: str


@dataclass
class Processor(_Base):
    cpu_id: int
    cpu_name: str
    cpu_ghz: Decimal
    cpu_cores: int


@dataclass
class Department(_Base):
    department_id: int
    department_name: str
    office_id: int


@dataclass
class Employee(_Base):
    employee_id: int
    first_name: str
    last_name: str
    email: str
    job_title: str
    department_id: int


@dataclass
class Workplace(_Base):
    workplace_id: int
    office_id: int
    room_number: str
    desk_identifier: str


@dataclass
class EquipmentModel(_Base):
    model_id: int
    model_name: str
    type_id: int
    manufacturer_id: int


@dataclass
class HardwareItem(_Base):
    item_id: int
    serial_number: str
    inventory_number: str
    model_id: int
    status: str
    purchase_date: date


@dataclass
class ComputerConfiguration(_Base):
    config_id: int
    item_id: int
    cpu_id: int
    ram_gb: int
    storage_gb: int
    os: str


@dataclass
class EquipmentAssignment(_Base):
    assignment_id: int
    item_id: int
    employee_id: int
    workplace_id: Optional[int]
    assigned_date: date
    return_date: Optional[date]


@dataclass
class MaintenanceRecord(_Base):          
    record_id: int
    item_id: int
    description: str
    cost: Decimal
    record_date: datetime
