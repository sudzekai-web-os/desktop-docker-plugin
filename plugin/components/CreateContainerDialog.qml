import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl
import "../api"
import "../DockerPresentation.js" as Display

AppDialog {
    id: root
    preferredWidth: 530
    title: "Создание контейнера"

    property string serverError: ""
    property var imageChoices: []
    signal submitted(var body)

    DockerClient { id: catalog }

    function start() {
        containerName.clear()
        commandArguments.reset()
        imageChoices = []
        open()
        loadImages()
    }

    function loadImages() {
        catalog.listImages(data => {
            root.imageChoices = Display.imageChoices(data)
            image.currentIndex = -1
        })
    }

    contentItem: ColumnLayout {
        spacing: 8

        AppText { text: "Образ на сервере"; font.bold: true }
        AppText {
            Layout.fillWidth: true
            color: Theme.palette.muted
            text: "Список показывает образы, которые уже есть в Docker на выбранном сервере."
        }
        RowLayout {
            Layout.fillWidth: true
            AppComboBox {
                id: image
                Layout.fillWidth: true
                model: root.imageChoices
                textRole: "label"
                valueRole: "reference"
                enabled: !root.busy && !catalog.busy && count > 0
                displayText: catalog.busy ? "Загрузка образов…"
                    : count === 0 ? "На сервере нет доступных образов"
                    : currentIndex < 0 ? "Выберите образ" : currentText
            }
            AppIconButton {
                glyph: Qt.resolvedUrl("../icons/arrow-clockwise.svg")
                caption: "Обновить список образов"
                enabled: !root.busy && !catalog.busy
                onClicked: root.loadImages()
            }
        }

        AppField {
            id: containerName
            Layout.fillWidth: true
            enabled: !root.busy
            placeholderText: "Имя контейнера (необязательно)"
        }

        CommandArguments {
            id: commandArguments
            Layout.fillWidth: true
            enabled: !root.busy
        }

        AppText {
            Layout.fillWidth: true
            visible: text !== ""
            text: root.serverError || catalog.error
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
        }
        RowLayout {
            Layout.alignment: Qt.AlignRight
            DefaultButton { text: "Отмена"; enabled: !root.busy; onClicked: root.close() }
            DefaultButton {
                text: "Создать"
                primary: true
                enabled: !root.busy && !catalog.busy && image.currentIndex >= 0
                onClicked: {
                    const body = { image: image.currentValue }
                    if (containerName.text.trim())
                        body.name = containerName.text.trim()
                    const tokens = commandArguments.tokens()
                    if (tokens.length)
                        body.cmd = tokens
                    root.submitted(body)
                }
            }
        }
    }
}
