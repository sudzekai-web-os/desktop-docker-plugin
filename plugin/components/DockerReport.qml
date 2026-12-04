import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl_desktop

ScrollView {
    id: root
    property var rows: []
    Layout.preferredHeight: Math.min(420, report.implicitHeight)
    contentWidth: availableWidth
    clip: true

    ColumnLayout {
        id: report
        width: root.availableWidth
        spacing: 9

        AppText { visible: root.rows.length === 0; text: "Нет данных" }
        Repeater {
            model: root.rows
            delegate: AppCard {
                id: card
                required property var modelData
                Layout.fillWidth: true
                contentItem: DockerField { label: card.modelData.label; value: card.modelData.value }
            }
        }
    }
}
