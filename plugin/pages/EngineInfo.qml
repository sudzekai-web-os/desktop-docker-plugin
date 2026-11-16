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
    property var info: null

    DockerClient { id: request }
    Component.onCompleted: request.engineInfo(data => root.info = data)

    RowLayout {
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/arrow-clockwise.svg")
            caption: "Обновить сведения о Docker"
            enabled: !request.busy
            onClicked: request.engineInfo(data => root.info = data)
        }
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/three-dots.svg")
            caption: "Мониторинг Docker"
            enabled: !request.busy
            onClicked: monitoring.open()
            DockerActionMenu {
                id: monitoring
                operations: Actions.monitoring()
                onChosen: operation => dialog.openOperation(operation)
            }
        }
    }
    DockerActionDialog { id: dialog }
    AppText { visible: text !== ""; text: request.error; color: Theme.palette.accent }
    AppText { visible: root.info === null && request.busy; text: "Загрузка сведений…" }

    ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.info !== null
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            width: parent.width
            spacing: 12

            AppCard {
                Layout.fillWidth: true
                implicitHeight: hostFields.implicitHeight + 24

                ColumnLayout {
                    id: hostFields
                    anchors.fill: parent
                    anchors.margins: 12

                    AppText { text: "Движок и система"; font.bold: true }
                    DockerField { label: "Сервер"; value: root.info?.Name }
                    DockerField { label: "Версия Docker"; value: root.info?.ServerVersion }
                    DockerField { label: "Операционная система"; value: root.info?.OperatingSystem || root.info?.OSType }
                    DockerField { label: "Архитектура"; value: root.info?.Architecture }
                    DockerField { label: "Логических процессоров"; value: root.info?.NCPU }
                    DockerField { label: "Оперативная память"; value: Display.bytes(root.info?.MemTotal) }
                    DockerField { label: "Драйвер хранилища"; value: root.info?.Driver }
                }
            }
            AppCard {
                Layout.fillWidth: true
                implicitHeight: counts.implicitHeight + 24

                GridLayout {
                    id: counts
                    columns: 2
                    anchors.fill: parent
                    anchors.margins: 12

                    AppText { Layout.columnSpan: 2; text: "Контейнеры и образы"; font.bold: true }
                    DockerField { label: "Контейнеров"; value: root.info?.Containers }
                    DockerField { label: "Образов"; value: root.info?.Images }
                    DockerField { label: "Запущено"; value: root.info?.ContainersRunning }
                    DockerField { label: "Остановлено"; value: root.info?.ContainersStopped }
                    DockerField { label: "Приостановлено"; value: root.info?.ContainersPaused }
                }
            }
        }
    }
}
