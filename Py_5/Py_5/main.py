import sys
import json
import logging
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QObject, Signal, Slot, Property, Qt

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


if __name__ == "__main__":
    app = QGuiApplication(sys.argv)
    engine = QQmlApplicationEngine()

    equipment_model = EquipmentModel()
    filter_model = EquipmentFilterModel()
    
    filter_model.setSourceModel(equipment_model)
    filter_model.setSortRole(EquipmentModel.PriceRole)
    filter_model.sort(0, Qt.AscendingOrder)

    repo = JsonEquipmentRepository("data/equipment.json")
    service = EquipmentService(equipment_model, repo)
    backend = Backend(service)

    try:
        backend._set_loading(True)
        items = repo.load()
        for item in items:
            equipment_model.add(item)
    except json.JSONDecodeError:
        logger.exception("Некорректный JSON")
        backend._set_error("Файл данных повреждён. Приложение не может загрузить каталог.")
    except Exception as e:
        backend._set_error(f"Критическая ошибка: {str(e)}")
    finally:
        backend._set_loading(False)

    engine.rootContext().setContextProperty("equipmentModel", filter_model)
    engine.rootContext().setContextProperty("backend", backend)
    
    engine.load("qml/main.qml")
    if not engine.rootObjects():
        sys.exit(-1)
    sys.exit(app.exec())