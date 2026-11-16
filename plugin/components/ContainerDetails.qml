import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl
import "../DockerPresentation.js" as Display
import "../DockerActions.js" as Actions

AppCard {
    id: root

    property var container: null
    property var details: null
    property bool busy: false
    readonly property var config: details?.Config || ({})
    readonly property var engineState: details?.State || ({})
    readonly property string status: engineState.Status || container?.State || ""
    readonly property bool running: status === "running"
    readonly property bool active: running || status === "paused" || status === "restarting"
    readonly property var ports: Display.ports(details?.NetworkSettings?.Ports)

    signal startRequested()
    signal stopRequested()
    signal deleteRequested()
    signal operationRequested(var operation)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            AppText {
                Layout.fillWidth: true
                font.bold: true
                textFormat: Text.PlainText
                elide: Text.ElideRight
                text: root.container
                    ? String(root.details?.Name || root.container.Names?.[0] || Display.shortId(root.container.Id)).replace(/^\//, "")
                    : "Выберите контейнер"
            }

            RowLayout {
                visible: root.container !== null

                AppIconButton {
                    glyph: Qt.resolvedUrl("../icons/play-fill.svg")
                    caption: "Запустить контейнер"
                    enabled: !root.busy && !root.active
                    onClicked: root.startRequested()
                }
                AppIconButton {
                    glyph: Qt.resolvedUrl("../icons/stop-fill.svg")
                    caption: "Остановить контейнер"
                    enabled: !root.busy && root.running
                    onClicked: root.stopRequested()
                }
                AppIconButton {
                    glyph: Qt.resolvedUrl("../icons/trash.svg")
                    caption: "Удалить контейнер"
                    enabled: !root.busy && !root.active
                    onClicked: root.deleteRequested()
                }
                AppIconButton {
                    glyph: Qt.resolvedUrl("../icons/three-dots.svg")
                    caption: "Действия с контейнером"
                    enabled: !root.busy
                    onClicked: menu.open()
                    DockerActionMenu {
                        id: menu
                        operations: root.container ? Actions.container(root.container.Id,
                            String(root.details?.Name || root.container.Names?.[0] || "").replace(/^\//, ""), root.status) : []
                        onChosen: operation => root.operationRequested(operation)
                    }
                }
            }
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            ColumnLayout {
                width: parent.width
                spacing: 9

                AppText { visible: root.container !== null && root.details === null && root.busy; text: "Загрузка сведений…" }

                DockerField { visible: root.details !== null; label: "Состояние"; value: Display.status(root.engineState.Status) }
                DockerField { visible: root.details !== null; label: "Образ"; value: root.config.Image }
                DockerField { visible: root.details !== null; label: "Идентификатор"; value: root.details?.Id }
                DockerField { visible: root.details !== null; label: "Создан"; value: Display.date(root.details?.Created) }
                DockerField {
                    visible: root.details !== null
                    label: "Команда"
                    value: Array.from(root.config.Cmd || []).join(" ") || "По умолчанию для образа"
                }
                DockerField {
                    visible: root.ports.length > 0
                    label: "Порты"
                    value: root.ports.join("\n")
                }
                Repeater {
                    model: Array.from(root.details?.Mounts || [])
                    delegate: DockerField {
                        required property var modelData
                        label: modelData.RW ? "Путь для чтения и записи" : "Путь только для чтения"
                        value: (modelData.Source || modelData.Name || "—") + " → " + modelData.Destination
                    }
                }
            }
        }
    }
}
