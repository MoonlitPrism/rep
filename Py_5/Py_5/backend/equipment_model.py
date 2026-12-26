from PySide6.QtCore import QAbstractListModel, QModelIndex, Qt
from backend.equipment import Equipment

class EquipmentModel(QAbstractListModel):
    IdRole = Qt.UserRole + 1
    NameRole = Qt.UserRole + 2
    CategoryRole = Qt.UserRole + 3
    InventoryNumberRole = Qt.UserRole + 4
    LocationRole = Qt.UserRole + 5
    StatusRole = Qt.UserRole + 6
    ResponsibleRole = Qt.UserRole + 7
    PriceRole = Qt.UserRole + 8
    YearRole = Qt.UserRole + 9
    HoursRole = Qt.UserRole + 10
    ActiveRole = Qt.UserRole + 11
    ConditionRole = Qt.UserRole + 12

    def __init__(self, items=None, parent=None):
        super().__init__(parent)
        self._items = list(items or [])

    def roleNames(self):
        return {
            self.IdRole: b"equipmentId",
            self.NameRole: b"name",
            self.CategoryRole: b"category",
            self.InventoryNumberRole: b"inventory_number",
            self.LocationRole: b"location",
            self.StatusRole: b"status",
            self.ResponsibleRole: b"responsible",
            self.PriceRole: b"price",
            self.YearRole: b"year",
            self.HoursRole: b"hours",
            self.ActiveRole: b"active",
            self.ConditionRole: b"condition"
        }

    def items(self):
        return list(self._items)

    def rowCount(self, parent=QModelIndex()):
        if parent.isValid():
            return 0
        return len(self._items)

    def data(self, index, role=Qt.DisplayRole):
        if not index.isValid():
            return None

        if not index.isValid() or not (0 <= index.row() < len(self._items)):
            return None

        item = self._items[index.row()]

        if role == self.IdRole:
            return item.id
        elif role == self.NameRole:
            return item.name
        elif role == self.CategoryRole:
            return item.category
        elif role == self.InventoryNumberRole:
            return item.inventory_number
        elif role == self.LocationRole:
            return item.location
        elif role == self.StatusRole:
            return item.status
        elif role == self.ResponsibleRole:
            return item.responsible
        elif role == self.PriceRole:
            return item.price
        elif role == self.YearRole:
            return item.year
        elif role == self.HoursRole:
            return item.hours
        elif role == self.ActiveRole:
            return item.active
        elif role == self.ConditionRole:
            return item.condition

        return None

    def add(self, item: Equipment):
        row = len(self._items)
        self.beginInsertRows(QModelIndex(), row, row)
        self._items.append(item)
        self.endInsertRows()

    def remove_by_id(self, equipment_id: int) -> bool:
        row = self.index_of_id(equipment_id)
        if row < 0:
            return False
        self.beginRemoveRows(QModelIndex(), row, row)
        del self._items[row]
        self.endRemoveRows()
        return True

    def index_of_id(self, equipment_id: int) -> int:
        for row, item in enumerate(self._items):
            if item.id == equipment_id:
                return row
        return -1

    def update(self, updated: Equipment) -> bool:
        row = self.index_of_id(updated.id)
        if row < 0:
            return False
        self._items[row] = updated
        model_index = self.index(row, 0)
        self.dataChanged.emit(model_index, model_index, [])
        return True

    def get_by_id(self, item_id: int) -> Equipment | None:
        for item in self._items:
            if item.id == item_id:
                return item
        return None