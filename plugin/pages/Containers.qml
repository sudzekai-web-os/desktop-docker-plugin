import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl
import "../components"
import "../api"
import "../DockerPresentation.js" as Display

ColumnLayout {
    id: root
    property var containers: []
    property var selected: null
    property var details: null

    DockerClient { id: request }

    function label(container) {
        const names = container.Names || []
        return (names.length ? names[0].replace(/^\//, "") : container.Id.slice(0, 12))
            + " · " + container.Image + " · " + Display.status(container.State)
    }

    function load() {
        request.listContainers(data => {
            root.containers = data || []
            const container = root.containers.find(item => item.Id === root.selected?.Id)
            if (container) {
                root.inspect(container)
            } else {
                root.selected = null
                root.details = null
            }
        })
    }

    function inspect(container) {
        if (selected?.Id !== container.Id || selected?.State !== container.State)
            details = null

        selected = container
        request.inspectContainer(container.Id, data => root.details = data)
    }

    Component.onCompleted: load()

    RowLayout {
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/arrow-clockwise.svg")
            caption: "Обновить контейнеры"
            enabled: !request.busy
            onClicked: root.load()
        }
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/plus-lg.svg")
            caption: "Создать контейнер"
            primary: true
            enabled: !request.busy
            onClicked: {
                request.error = ""
                editor.start()
            }
        }
    }
    AppText { visible: text !== ""; text: request.error; color: Theme.palette.accent }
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
                model: root.containers
                delegate: DefaultButton {
                    required property var modelData
                    width: ListView.view.width
                    text: root.label(modelData)
                    selected: root.selected !== null && root.selected.Id === modelData.Id
                    enabled: !request.busy
                    onClicked: root.inspect(modelData)
                }
                ScrollBar.vertical: ScrollBar {}
            }
            AppText { anchors.centerIn: parent; visible: root.containers.length === 0; text: "Нет контейнеров" }
        }
        ContainerDetails {
            SplitView.minimumWidth: split.minimumPanelWidth
            SplitView.maximumWidth: split.maximumPanelWidth
            SplitView.preferredWidth: Math.max(split.minimumPanelWidth, Math.floor(split.width * 0.42))
            container: root.selected
            details: root.details
            busy: request.busy
            onStartRequested: request.startContainer(root.selected.Id, root.load)
            onStopRequested: request.stopContainer(root.selected.Id, root.load)
            onDeleteRequested: confirmation.open()
            onOperationRequested: operation => actions.openOperation(operation)
        }
    }
    DockerActionDialog { id: actions; onCompleted: root.load() }
    CreateContainerDialog {
        id: editor
        busy: request.busy
        serverError: request.error
        onSubmitted: body => request.createContainer(body, () => {
            editor.close()
            root.load()
        })
    }
    AppDialog {
        id: confirmation
        title: "Удаление контейнера"
        acceptText: "Удалить"
        cancelText: "Отмена"
        description: "Удалить выбранный контейнер?"
        onAccepted: if (root.selected !== null) request.deleteContainer(root.selected.Id, root.load)
    }
}
