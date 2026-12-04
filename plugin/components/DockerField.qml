import QtQuick
import QtQuick.Layouts
import linctrl_desktop

ColumnLayout {
    id: root
    property string label: ""
    property var value

    Layout.fillWidth: true
    spacing: 2

    AppText { text: root.label; elementStyle: Styles.currentTheme.text.muted }
    AppText {
        Layout.fillWidth: true
        textFormat: Text.PlainText
        text: root.value ?? "—"
        wrapMode: Text.Wrap
    }
}
