import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import "../src"

ApplicationWindow  {
    id: main
    visible: true
    title: "DatePicker Demo"
    font.pixelSize: 15
    locale: Qt.locale("en_AU")
    topPadding: 20
    leftPadding: 20

    Material.theme: Material.Dark
    Material.accent: Material.Purple

    Rectangle {
        anchors.fill: parent

        DatePicker {
            id: datePicker
            width: 40 * 7
            height: 35 * 6
            locale: main.locale
        }
    }
}