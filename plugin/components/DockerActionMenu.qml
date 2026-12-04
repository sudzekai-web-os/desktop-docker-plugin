pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import linctrl_desktop

AppPopup {
    id: root
    property var operations: []
    signal chosen(var operation)
    width: 290
    focus: true
    borderWidth: 1
    borderColor: Styles.currentTheme.borderColor
    contentItem: ColumnLayout {
        spacing: 4
        Repeater {
            model: root.operations
            delegate: AppButton {
                required property var modelData
                Layout.fillWidth: true
                text: modelData.title
                enabled: modelData.enabled !== false
                onClicked: { root.close(); root.chosen(modelData); }
            }
        }
    }
}
