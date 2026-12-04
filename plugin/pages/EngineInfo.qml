import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl_desktop
import "../components"
import "../api"
import "../DockerPresentation.js" as Display
import "../DockerActions.js" as Actions

ColumnLayout {
    id: root
    property var webClient: null
    property var info: null

    DockerClient { id: request; webClient: root.webClient }
    Component.onCompleted: request.engineInfo(data => root.info = data)

    RowLayout {
        AppButton {
            elementStyle: Styles.currentTheme.button.secondary
            text: "Обновить сведения о Docker"
            enabled: !request.busy
            onClicked: request.engineInfo(data => root.info = data)
        }
        AppButton {
            elementStyle: Styles.currentTheme.button.secondary
            id: monitorButton
            text: "Мониторинг Docker"
            enabled: !request.busy
            onClicked: monitoring.popup(monitorButton)
            DockerActionMenu {
                id: monitoring
                operations: Actions.monitoring()
                onChosen: operation => dialog.openOperation(operation)
            }
        }
    }
    DockerActionDialog { id: dialog; webClient: root.webClient; transientParent: root.Window.window }
    AppText { visible: text !== ""; text: request.error; color: Styles.currentTheme.primaryColor }
    AppText { visible: root.info === null && request.busy; text: "Загрузка сведений…" }

    ScrollView {
        id: scroll
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.info !== null
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 12

            AppCard {
                Layout.fillWidth: true
                implicitHeight: hostFields.implicitHeight + 24

                contentItem: ColumnLayout {
                    id: hostFields

                    AppSubHeading { text: "Движок и система" }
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

                contentItem: GridLayout {
                    id: counts
                    columns: 2

                    AppSubHeading { Layout.columnSpan: 2; text: "Контейнеры и образы" }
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
