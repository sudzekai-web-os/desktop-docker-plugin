import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl
import "../api"

AppDialog {
    id: root

    readonly property bool working: request.busy
    property var operation: null
    property var reportRows: null
    signal completed()

    preferredWidth: 620
    busy: request.busy

    DockerClient { id: request }

    Timer {
        interval: 3000
        repeat: true
        running: root.opened && root.operation?.live === true
        onTriggered: if (!request.busy) root.submit()
    }

    function openOperation(action) {
        if (request.busy)
            return

        operation = action
        title = action.title
        reportRows = null
        request.error = ""
        values.model = action.fields || []
        open()

        if (!action.confirm && values.count === 0)
            submit()
    }

    function submit() {
        const input = []
        for (let index = 0; index < values.count; index++) {
            const value = values.itemAt(index).value
            if (!value.trim() && !values.itemAt(index).modelData.optional) {
                request.error = "Заполните все поля."
                return
            }
            input.push(value)
        }

        try {
            const command = operation.request(input)
            request.send(command.method, command.path, command.body || {}, data => {
                if (operation.report)
                    reportRows = operation.report(data)
                else
                    close()
                if (operation.refresh)
                    completed()
            })
        } catch (error) {
            request.error = error.message
        }
    }

    contentItem: ColumnLayout {
        spacing: 8

        AppText {
            Layout.fillWidth: true
            visible: root.reportRows === null && !!root.operation?.confirm
            text: root.operation?.confirm || ""
            textFormat: Text.PlainText
        }

        Repeater {
            id: values

            delegate: ColumnLayout {
                id: field
                required property var modelData
                readonly property string value: modelData.choices ? choice.currentText : modelData.multiline ? longValue.text : shortValue.text

                Layout.fillWidth: true
                visible: root.reportRows === null

                AppText { text: field.modelData.label }
                AppComboBox {
                    id: choice
                    Layout.fillWidth: true
                    visible: !!field.modelData.choices
                    model: field.modelData.choices || []
                    enabled: !request.busy
                }
                AppField {
                    id: shortValue
                    Layout.fillWidth: true
                    visible: !field.modelData.choices && !field.modelData.multiline
                    text: field.modelData.value || ""
                    enabled: !request.busy
                }
                ScrollView {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 150
                    contentWidth: availableWidth
                    visible: !!field.modelData.multiline

                    TextArea {
                        id: longValue
                        text: field.modelData.value || ""
                        enabled: !request.busy
                        color: Theme.palette.ink
                        wrapMode: TextEdit.Wrap
                        background: AppCard {}
                    }
                }
            }
        }

        DockerReport {
            Layout.fillWidth: true
            visible: root.reportRows !== null
            rows: root.reportRows || []
        }

        AppText {
            Layout.fillWidth: true
            visible: request.error !== "" || request.busy
            text: request.busy ? "Выполняется запрос…" : request.error
            textFormat: Text.PlainText
            color: request.busy ? Theme.palette.muted : Theme.palette.accent
        }

        RowLayout {
            Layout.alignment: Qt.AlignRight

            DefaultButton {
                text: root.reportRows !== null || (!root.operation?.confirm && values.count === 0) ? "Закрыть" : "Отмена"
                enabled: !request.busy
                onClicked: root.close()
            }
            DefaultButton {
                text: root.operation?.button || "Выполнить"
                primary: true
                visible: root.reportRows === null && (!!root.operation?.confirm || values.count > 0)
                enabled: !request.busy
                onClicked: root.submit()
            }
        }
    }
}
