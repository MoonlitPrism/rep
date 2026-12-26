from dataclasses import replace
from backend.equipment import Equipment

class ValidationError(Exception):
    def __init__(self, field: str, message: str):
        super().__init__(message)
        self.field = field
        self.message = message

def validate_equipment(data: dict) -> dict[str, str]:
    errors = {}

    if not str(data.get("name", "")).strip():
        errors["name"] = "Введите название"

    if not str(data.get("inventory_number", "")).strip():
        errors["inventory_number"] = "Введите инвентарный номер"

    try:
        year = int(data.get("year", 0))
    except (TypeError, ValueError):
        errors["year"] = "Год выпуска должен быть числом"
    else:
        if not (1950 <= year <= 2100):
            errors["year"] = "Год выпуска должен быть в диапазоне 1950–2100"

    try:
        hours = int(data.get("hours", 0))
    except (TypeError, ValueError):
        errors["hours"] = "Наработка должна быть числом"
    else:
        if hours < 0:
            errors["hours"] = "Наработка не может быть отрицательной"

    try:
        condition = int(data.get("condition", 0))
    except (TypeError, ValueError):
        errors["condition"] = "Оценка состояния должна быть числом"
    else:
        if not (0 <= condition <= 100):
            errors["condition"] = "Оценка состояния должна быть от 0 до 100"

    try:
        price = float(data.get("price", 0))
    except (TypeError, ValueError):
        errors["price"] = "Стоимость должна быть числом"
    else:
        if price < 0:
            errors["price"] = "Стоимость не может быть отрицательной"

    return errors

class StorageError(Exception):
    def __init__(self, message: str):
        super().__init__(message)
        self.message = message

class EquipmentService:
    def __init__(self, model, repository):
        self.model = model
        self.repository = repository

    def ensure_inventory_number_unique(self, number, exclude_id=None):
        for item in self.model.items():
            if item.inventory_number != number:
                continue
            if exclude_id is not None and item.id == exclude_id:
                continue
            raise ValidationError(
                "inventory_number",
                "Такой инвентарный номер уже существует"
            )

    def create(self, data: dict) -> Equipment:
        errors = validate_equipment(data)
        if errors:
            field, message = next(iter(errors.items()))
            raise ValidationError(field, message)

        self.ensure_inventory_number_unique(data["inventory_number"])

        payload = {k: v for k, v in data.items() if k != "id"}
        item = Equipment(id=self._next_id(), **payload)
        self.model.add(item)

        try:
            self.repository.save(self.model.items())
        except PermissionError:
            raise StorageError("Нет прав на запись файла данных")
        except OSError as error:
            raise StorageError("Не удалось сохранить данные") from error

        return item

    def update(self, equipment_id: int, data: dict):
        current = self.model.get_by_id(equipment_id)
        if current is None:
            raise ValidationError("id", "Запись не найдена")

        errors = validate_equipment(data)
        if errors:
            field, message = next(iter(errors.items()))
            raise ValidationError(field, message)

        payload = {k: v for k, v in data.items() if k != "id"}
        updated = replace(current, **payload)
        self.ensure_inventory_number_unique(updated.inventory_number, exclude_id=equipment_id)
        self.model.update(updated)
        try:
            self.repository.save(self.model.items())
        except PermissionError:
            raise StorageError("Нет прав на запись файла данных")
        except OSError as error:
            raise StorageError("Не удалось сохранить данные") from error

    def delete(self, equipment_id: int):
        if not self.model.remove_by_id(equipment_id):
            raise ValidationError("id", "Запись не найдена")
        try:
            self.repository.save(self.model.items())
        except PermissionError:
            raise StorageError("Нет прав на запись файла данных")
        except OSError as error:
            raise StorageError("Не удалось сохранить данные") from error

    def _next_id(self) -> int:
        if not self.model.items():
            return 1
        return max(item.id for item in self.model.items()) + 1