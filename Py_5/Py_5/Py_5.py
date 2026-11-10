import sys
import os
from PySide6.QtCore import Qt, QDate
from PySide6.QtWidgets import (
    QApplication, QMainWindow, QWidget, QLabel, QLineEdit, QComboBox,
    QSpinBox, QCheckBox, QSlider, QPushButton, QMessageBox,
    QVBoxLayout, QHBoxLayout, QFormLayout, QGroupBox, QGridLayout,
    QDateEdit, QTextEdit
)
from PyQt5.QtCore import QObject, QThread, pyqtSignal
from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuickControls2 import QQuickStyle


class Bridge(QObject):
    def __init__(self):
        super().__init__()
        self._counter = 0

    @Slot(str, result=str)
    def processText(self, text):
        self._counter += 1
        print(f"QML sent: {text}")
        return f"Python received '{text}' ({self._counter} times)"

if __name__ == '__main__':
    app = QGuiApplication(sys.argv)
    QQuickStyle.setStyle("Material")
    
    engine = QQmlApplicationEngine()

    bridge_obj = Bridge()

    engine.rootContext().setContextProperty("bridge", bridge_obj)

    current_dir = os.path.dirname(os.path.abspath(__file__))
    qml_file_path = os.path.join(current_dir, "qml", "main.qml")
    
    engine.load(QUrl.fromLocalFile(qml_file_path))

    if not engine.rootObjects():
        sys.exit(-1)
        
    sys.exit(app.exec())