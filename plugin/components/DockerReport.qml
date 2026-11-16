import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl

ScrollView {
    id: root
    property var rows: []
    Layout.preferredHeight: Math.min(420, report.implicitHeight)
    contentWidth: availableWidth
    clip: true

    ColumnLayout {
        id: report
        width: parent.width
        spacing: 9

        AppText { visible: root.rows.length === 0; text: "Нет данных" }
        Repeater {
            model: root.rows
            delegate: DockerField {
                required property var modelData
                label: modelData.label
                value: modelData.value
            }
        }
    }
}
