import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl_desktop
import "../api"
import "../DockerPresentation.js" as Display

AppDialog {
    id: root
    property var webClient: null
    width: 530
    title: "Создание контейнера"

    property bool unrestricted: true
    property string serverError: ""
    property var imageChoices: []
    signal submitted(var body)

    DockerClient { id: catalog; webClient: root.webClient }

    onVisibleChanged: if (!visible) catalog.cancel()

    function start() {
        containerName.clear()
        imageReference.clear()
        commandArguments.reset()
        imageChoices = []
        open()
        loadImages()
    }

    function loadImages() {
        if (!unrestricted)
            return
        catalog.listImages(data => {
            root.imageChoices = Display.imageChoices(data)
            image.currentIndex = -1
        })
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        AppText { text: "Образ на сервере"; font.bold: true }
        AppText {
            Layout.fillWidth: true
            elementStyle: Styles.currentTheme.text.muted
            wrapMode: Text.Wrap
            text: root.unrestricted ? "Список показывает образы, которые уже есть в Docker на выбранном сервере."
                : "Укажите локальный образ и имя контейнера из доступного вашей роли списка."
        }
        RowLayout {
            visible: root.unrestricted
            Layout.fillWidth: true
            AppComboBox {
                id: image
                Layout.fillWidth: true
                model: root.imageChoices.map(choice => choice.label)
                enabled: !root.busy && !catalog.busy && count > 0
                displayText: catalog.busy ? "Загрузка образов…"
                    : count === 0 ? "На сервере нет доступных образов"
                    : currentIndex < 0 ? "Выберите образ" : currentText
            }
            AppButton {
            elementStyle: Styles.currentTheme.button.secondary
                text: "Обновить список образов"
                enabled: !root.busy && !catalog.busy
                onClicked: root.loadImages()
            }
        }

        AppTextInput {
            id: imageReference
            visible: !root.unrestricted
            Layout.fillWidth: true
            enabled: !root.busy
            placeholderText: "Имя или ID локального образа"
        }

        AppTextInput {
            id: containerName
            Layout.fillWidth: true
            enabled: !root.busy
            placeholderText: root.unrestricted ? "Имя контейнера (необязательно)" : "Разрешённое имя контейнера"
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
    }
    bottomAreaContent: RowLayout {
        Layout.alignment: Qt.AlignRight
        AppButton { text: "Отмена"; enabled: !root.busy; onClicked: root.close() }
        AppButton {
            text: "Создать"
            elementStyle: Styles.currentTheme.button.primary
            enabled: !root.busy && !catalog.busy && (root.unrestricted ? image.currentIndex >= 0 : imageReference.text.trim() !== "" && containerName.text.trim() !== "")
            onClicked: {
                const body = { image: root.unrestricted ? root.imageChoices[image.currentIndex].reference : imageReference.text.trim() }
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
