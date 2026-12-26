import json
import os
from dataclasses import asdict
from backend.equipment import Equipment
from pathlib import Path

def equipment_from_dict(data: dict) -> Equipment:
    return Equipment(
        id=int(data["id"]),
        name=str(data["name"]),
        category=str(data["category"]),
        inventory_number=str(data["inventory_number"]),
        year=int(data.get("year", 0)),
        status=str(data["status"]),
        location=str(data["location"]),
        responsible=str(data["responsible"]),
        hours=int(data.get("hours", 0)),
        active=bool(data.get("active", False)),
        condition=int(data.get("condition", 0)),
        price=float(data.get("price", 0.0)),
    )

class EquipmentRepository:
    def __init__(self, filepath: str):
        self.filepath = filepath

    def load(self) -> list[Equipment]:
        raise NotImplementedError

    def save(self, items: list[Equipment]) -> None:
        raise NotImplementedError

class JsonEquipmentRepository(EquipmentRepository):
    def __init__(self, path: str | Path):
        self._path = Path(path)

    def load(self) -> list[Equipment]:
        if not self._path.exists():
            return []
        with self._path.open("r", encoding="utf-8") as file:
            raw_items = json.load(file)
        return [equipment_from_dict(data) for data in raw_items]

    def save(self, items: list[Equipment]) -> None:
        self._path.parent.mkdir(parents=True, exist_ok=True)
        data = [asdict(item) for item in items]
        with self._path.open("w", encoding="utf-8") as file:
            json.dump(data, file, ensure_ascii=False, indent=2)