import sys
import json
import logging
from pathlib import Path
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QObject, Signal, Slot, Property, Qt, QSortFilterProxyModel

from backend.equipment_model import EquipmentModel
from backend.equipment_repository import JsonEquipmentRepository
from backend.equipment_service import EquipmentService, ValidationError, StorageError
from backend.equipment_filter_model import EquipmentFilterModel

logger = logging.getLogger(__name__)

class Backend(QObject):
    validationError = Signal(str, str)
    storageError = Signal(str)
    loadingChanged = Signal()
    hasErrorChanged = Signal()
    errorMessageChanged = Signal()
    saved = Signal(str) 
    errorOccurred = Signal(str)

    def __init__(self, service: EquipmentService, parent=None):
        super().__init__(parent)
        self._service = service
        self._loading = False
        self._has_error = False
        self._error_message = ""

    @Property(bool, notify=loadingChanged)
    def loading(self):
        return self._loading
        
    @Property(bool, notify=hasErrorChanged)
    def hasError(self):
        return self._has_error
        
    @Property(str, notify=errorMessageChanged)
    def errorMessage(self):
        return self._error_message

    def _set_loading(self, value: bool):
        if value == self._loading:
            return
        self._loading = value
        self.loadingChanged.emit()

    def _set_error(self, message: str):
        self._error_message = message
        self._has_error = True
        self.errorMessageChanged.emit()
        self.hasErrorChanged.emit()

    @Slot("QVariantMap")
    def createEquipment(self, data):
        try:
            self._service.create(dict(data))
        except ValidationError as error:
            self.validationError.emit(error.field, error.message)
        except StorageError as error:
            self.errorOccurred.emit(str(error))
        else:
            self.saved.emit("Оборудование добавлено")

    @Slot(int, "QVariantMap")
    def updateEquipment(self, equipment_id, data):
        try:
            self._service.update(equipment_id, dict(data))
        except ValidationError as error:
            self.validationError.emit(error.field, error.message)
        except StorageError as error:
            self.errorOccurred.emit(str(error))
        else:
            self.saved.emit("Изменения сохранены")

    @Slot(int)
    def deleteEquipment(self, equipment_id: int):
        try:
            self._service.delete(equipment_id)
        except ValidationError as e:
            self.errorOccurred.emit(e.message)
        except StorageError as e:
            self.errorOccurred.emit(str(e))
        else:
            self.saved.emit("Оборудование удалено")


if __name__ == "__main__":
    app = QGuiApplication(sys.argv)
    engine = QQmlApplicationEngine()
    base = Path(__file__).resolve().parent

    equipment_model = EquipmentModel()
    filter_model = EquipmentFilterModel()
    
    filter_model.setSourceModel(equipment_model)
    filter_model.setSortRole(EquipmentModel.PriceRole)
    filter_model.sort(0, Qt.AscendingOrder)

    repo = JsonEquipmentRepository(base / "data" / "equipment.json")
    service = EquipmentService(equipment_model, repo)
    backend = Backend(service)

    try:
        backend._set_loading(True)
        items = repo.load()
        for item in items:
            equipment_model.add(item)
        filter_model.beginFilterChange()
        filter_model.endFilterChange(QSortFilterProxyModel.Direction.Rows)
    except json.JSONDecodeError:
        logger.exception("Некорректный JSON")
        backend._set_error("Файл данных повреждён. Приложение не может загрузить каталог.")
    except Exception as e:
        backend._set_error(f"Критическая ошибка: {str(e)}")
    finally:
        backend._set_loading(False)

    engine.rootContext().setContextProperty("equipmentModel", filter_model)
    engine.rootContext().setContextProperty("RoleId", EquipmentModel.IdRole)
    engine.rootContext().setContextProperty("RoleName", EquipmentModel.NameRole)
    engine.rootContext().setContextProperty("RoleCategory", EquipmentModel.CategoryRole)
    engine.rootContext().setContextProperty("RoleStatus", EquipmentModel.StatusRole)
    engine.rootContext().setContextProperty("RoleLocation", EquipmentModel.LocationRole)
    engine.rootContext().setContextProperty("RoleResponsible", EquipmentModel.ResponsibleRole)
    engine.rootContext().setContextProperty("RoleHours", EquipmentModel.HoursRole)
    engine.rootContext().setContextProperty("RoleActive", EquipmentModel.ActiveRole)
    engine.rootContext().setContextProperty("RoleCondition", EquipmentModel.ConditionRole)
    engine.rootContext().setContextProperty("RolePrice", EquipmentModel.PriceRole)
    engine.rootContext().setContextProperty("backend", backend)
    
    engine.load(str(base / "qml" / "main.qml"))
    if not engine.rootObjects():
        sys.exit(-1)
    sys.exit(app.exec())