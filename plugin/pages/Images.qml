import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl
import "../components"
import "../api"
import "../DockerPresentation.js" as Display
import "../DockerActions.js" as Actions

ColumnLayout {
    id: root
    property var images: []
    property var selected: null

    DockerClient { id: request }

    function load() {
        request.listImages(data => {
            const id = root.selected?.Id
            root.images = Array.from(data || [])
            root.selected = root.images.find(item => item.Id === id) || null
        })
    }
    Component.onCompleted: load()

    RowLayout {
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/arrow-clockwise.svg")
            caption: "Обновить образы"
            enabled: !request.busy
            onClicked: root.load()
        }
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/plus-lg.svg")
            caption: "Добавить образ"
            primary: true
            enabled: !request.busy
            onClicked: toolbar.open()
            DockerActionMenu {
                id: toolbar
                operations: Actions.imageToolbar()
                onChosen: operation => dialog.openOperation(operation)
            }
        }
    }
    DockerActionDialog { id: dialog; onCompleted: root.load() }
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
                spacing: 4
                model: root.images
                delegate: DefaultButton {
                    id: row
                    required property var modelData
                    width: ListView.view.width
                    text: Display.imageName(modelData)
                    selected: root.selected?.Id === modelData.Id
                    onClicked: root.selected = modelData

                    contentItem: RowLayout {
                        AppText {
                            Layout.fillWidth: true
                            text: row.text
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                        }
                        AppText {
                            text: Display.bytes(row.modelData.Size)
                            color: Theme.palette.muted
                        }
                    }
                }
                ScrollBar.vertical: ScrollBar {}
            }
            AppText {
                anchors.centerIn: parent
                visible: !root.images.length
                text: request.busy ? "Загрузка образов…" : "На сервере нет образов"
            }
        }

        AppCard {
            SplitView.minimumWidth: split.minimumPanelWidth
            SplitView.maximumWidth: split.maximumPanelWidth
            SplitView.preferredWidth: Math.max(split.minimumPanelWidth, Math.floor(split.width * 0.42))
            visible: root.selected !== null

            ScrollView {
                anchors.fill: parent
                anchors.margins: 12
                contentWidth: availableWidth
                clip: true

                ColumnLayout {
                    width: parent.width
                    RowLayout {
                        Layout.fillWidth: true
                        AppText { Layout.fillWidth: true; text: "Сведения об образе"; font.bold: true }
                        AppIconButton {
                            glyph: Qt.resolvedUrl("../icons/three-dots.svg")
                            caption: "Действия с образом"
                            onClicked: imageMenu.open()
                            DockerActionMenu {
                                id: imageMenu
                                operations: root.selected ? Actions.image(root.selected) : []
                                onChosen: operation => dialog.openOperation(operation)
                            }
                        }
                    }
                    DockerField { label: "Теги"; value: root.selected ? Display.imageName(root.selected) : "" }
                    DockerField { label: "Идентификатор"; value: root.selected?.Id }
                    DockerField { label: "Размер"; value: Display.bytes(root.selected?.Size) }
                    DockerField { label: "Создан"; value: Display.date(root.selected?.Created) }
                    DockerField {
                        visible: !!root.selected?.RepoDigests?.length
                        label: "Дайджесты"
                        value: Array.from(root.selected?.RepoDigests || []).join("\n")
                    }
                }
            }
        }
    }
}
