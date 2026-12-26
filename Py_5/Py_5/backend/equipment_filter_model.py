from PySide6.QtCore import QSortFilterProxyModel, Qt, Slot, QModelIndex
from backend.equipment_model import EquipmentModel

class EquipmentFilterModel(QSortFilterProxyModel):
    def __init__(self, parent=None):
        super().__init__(parent)
        self._search_text = ""
        self._status = "Все"
        self._category = "Все"

    @Slot(str)
    def setSearchText(self, text: str):
        normalized = text.strip()
        if normalized == self._search_text:
            return
        self._search_text = normalized
        self.invalidateFilter()

    def _matches_text(self, name: str, inventory: str) -> bool:
        text = self._search_text.casefold()
        return text in name.casefold() or text in inventory.casefold()

    def _matches_status(self, item_status: str) -> bool:
        return self._status == "Все" or item_status == self._status

    def _matches_category(self, item_category: str) -> bool:
        return self._category == "Все" or item_category == self._category

    def filterAcceptsRow(self, source_row, source_parent):

        model = self.sourceModel()
        if not model:
            return True
            
        index = model.index(source_row, 0, source_parent)

        name = model.data(index, EquipmentModel.NameRole) or ""
        inventory = model.data(index, EquipmentModel.InventoryNumberRole) or ""
        status = model.data(index, EquipmentModel.StatusRole) or ""
        category = model.data(index, EquipmentModel.CategoryRole) or ""

        return (
            self._matches_text(name, inventory) and
            self._matches_status(status) and
            self._matches_category(category)
        )