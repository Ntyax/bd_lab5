from my_project.utils.errors import NotFoundError, ValidationError


class BaseService:
    dao = None            
    dto = None            
    required = []         
    name = "Item"

    def _check_body(self, data):
        if not isinstance(data, dict) or not data:
            raise ValidationError("JSON body is required")

    def get_all(self):
        return [self.dto.from_row(r).to_dict() for r in self.dao.find_all()]

    def get_one(self, item_id):
        row = self.dao.find_by_id(item_id)
        if row is None:
            raise NotFoundError(f"{self.name} {item_id} not found")
        return self.dto.from_row(row).to_dict()

    def create(self, data):
        self._check_body(data)
        missing = [f for f in self.required if data.get(f) in (None, "")]
        if missing:
            raise ValidationError(f"Missing fields: {', '.join(missing)}")
        return self.get_one(self.dao.create(data))

    def update(self, item_id, data):
        self._check_body(data)
        self.get_one(item_id)                    
        self.dao.update(item_id, data)
        return self.get_one(item_id)

    def delete(self, item_id):
        self.get_one(item_id)
        self.dao.delete(item_id)

    def related(self, item_id, dao, column, dto):
        """Рядки іншої таблиці, що посилаються на цей запис (зв'язок M:1 / 1:M)."""
        self.get_one(item_id)
        return [dto.from_row(r).to_dict() for r in dao.find_by(column, item_id)]
