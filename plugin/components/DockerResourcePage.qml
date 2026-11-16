import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl
import "../api"
import "../DockerOperations.js" as Api

ColumnLayout {
    id: root
    required property string resource
    required property var identify
    required property var unpack
    required property var describe
    required property var actions
    required property var createAction
    property var extraAction: null
    property var entries: []
    property string selected: ""
    property var details: null

    DockerClient { id: request }

    function load() {
        request.send("GET", "/docker/" + resource, {}, data => {
            entries = unpack(data)
            if (entries.some(item => identify(item) === selected))
                inspect(selected)
            else {
                selected = ""
                details = null
            }
        })
    }

    function inspect(id) {
        selected = id
        details = null
        request.send("GET", "/docker/" + Api.resource(resource, id), {}, data => details = data)
    }

    Component.onCompleted: load()

    RowLayout {
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/arrow-clockwise.svg")
            caption: "Обновить список"
            enabled: !request.busy
            onClicked: root.load()
        }
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/plus-lg.svg")
            caption: root.createAction.title
            primary: true
            enabled: !request.busy
            onClicked: dialog.openOperation(root.createAction)
        }
        DefaultButton {
            visible: root.extraAction !== null
            text: root.extraAction?.title || ""
            enabled: !request.busy
            onClicked: dialog.openOperation(root.extraAction)
        }
    }

    AppText {
        Layout.fillWidth: true
        visible: request.error !== ""
        text: request.error
        textFormat: Text.PlainText
        color: Theme.palette.accent
    }

    ResizableSplit {
        id: split
        Layout.fillWidth: true
        Layout.fillHeight: true

        AppCard {
            SplitView.fillWidth: true
            ListView {
                anchors.fill: parent
                anchors.margins: 8
                clip: true
                spacing: 4
                model: root.entries
                delegate: DefaultButton {
                    required property var modelData
                    width: ListView.view.width
                    text: modelData.Name
                    selected: root.identify(modelData) === root.selected
                    enabled: !request.busy
                    onClicked: root.inspect(root.identify(modelData))
                }
                ScrollBar.vertical: ScrollBar {}
            }
            AppText {
                anchors.centerIn: parent
                visible: root.entries.length === 0
                text: request.busy ? "Загрузка…" : "Нет записей"
            }
        }

        AppCard {
            SplitView.minimumWidth: split.minimumPanelWidth
            SplitView.maximumWidth: split.maximumPanelWidth
            SplitView.preferredWidth: Math.max(split.minimumPanelWidth, Math.floor(split.width * 0.42))

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                RowLayout {
                    Layout.fillWidth: true
                    AppText {
                        Layout.fillWidth: true
                        font.bold: true
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        text: root.details?.Name || "Выберите запись"
                    }
                    AppIconButton {
                        glyph: Qt.resolvedUrl("../icons/three-dots.svg")
                        caption: "Действия"
                        visible: root.details !== null
                        enabled: !request.busy
                        onClicked: menu.open()
                        DockerActionMenu {
                            id: menu
                            operations: root.selected ? root.actions(root.selected) : []
                            onChosen: operation => dialog.openOperation(operation)
                        }
                    }
                }
                DockerReport {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: root.details !== null
                    rows: root.details ? root.describe(root.details) : []
                }
                Item { Layout.fillHeight: true; visible: root.details === null }
            }
        }
    }

    DockerActionDialog { id: dialog; onCompleted: root.load() }
}
