import sys
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QObject, Signal, Slot
import json
import logging
from backend.equipment import Equipment
from dataclasses import replace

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
        
        self.ensure_inventory_number_unique(
            data["inventory_number"]
        )
        
        item = Equipment(
            id=self._next_id(),
            **data
        )
        self.model.add(item)

        try:
            self.repository.save(self.model.items())
            
        except PermissionError:

            raise StorageError(
                "Нет прав на запись файла данных"
            )
        except OSError as error:

            raise StorageError(
                "Не удалось сохранить данные"
            ) from error
            
        return item

    def update(self, equipment_id: int, data: dict):
        current = self.model.get_by_id(equipment_id)
        if current is None:
            raise ValidationError("id", "Запись не найдена")

        updated = replace(current, **data)
        
        self.ensure_inventory_number_unique(updated.inventory_number, exclude_id=equipment_id)
        
        self.model.update(updated)
        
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

