pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import linctrl_desktop
import "pages"

ColumnLayout {
    id: root
    property var serverRoot: null
    readonly property var webClient: serverRoot?.webClient ?? null
    readonly property var server: webClient?.server ?? null
    readonly property string token: webClient?.jwt ?? ""
    readonly property string address: server?.address ?? ""
    property bool ready: false
    property bool unrestricted: false
    property int tab: 0
    readonly property var pages: [containers, images, networks, volumes, engine]
    spacing: 12
    AppRequest { id: access; webClient: root.webClient }
    function reset() {
        ready = false;
        unrestricted = false;
        tab = 0;
        access.cancel();
        Qt.callLater(function() {
            if (!root.token) return;
            access.send("GET", "/docker/access", null, data => {
                root.unrestricted = !!data?.unrestricted;
                root.ready = true;
            });
        });
    }
    onServerChanged: reset()
    onTokenChanged: reset()
    onAddressChanged: reset()
    Component.onCompleted: reset()
    AppHeading { Layout.fillWidth: true; text: "Docker" }
    AppText { Layout.fillWidth: true; visible: !root.ready; text: access.error || (access.busy ? "Проверка доступа…" : "Войдите на сервер для просмотра Docker."); wrapMode: Text.Wrap; textFormat: Text.PlainText }
    AppButton { visible: access.error.length > 0; text: "Повторить"; elementStyle: Styles.currentTheme.button.secondary; onClicked: root.reset() }
    Flow {
        visible: root.ready
        Layout.fillWidth: true
        Layout.preferredHeight: childrenRect.height
        spacing: 8
        Repeater {
            model: root.unrestricted ? ["Контейнеры", "Образы", "Сети", "Тома", "Docker Engine"] : ["Контейнеры"]
            delegate: AppButton {
                required property int index
                required property string modelData
                text: modelData
                elementStyle: root.tab === index ? Styles.currentTheme.button.primary : Styles.currentTheme.button.secondary
                onClicked: root.tab = index
            }
        }
    }
    Loader { Layout.fillWidth: true; Layout.fillHeight: true; active: root.ready; sourceComponent: root.pages[root.tab] }
    Component { id: containers; Containers { webClient: root.webClient; unrestricted: root.unrestricted } }
    Component { id: images; Images { webClient: root.webClient } }
    Component { id: networks; Networks { webClient: root.webClient } }
    Component { id: volumes; Volumes { webClient: root.webClient } }
    Component { id: engine; EngineInfo { webClient: root.webClient } }
}
