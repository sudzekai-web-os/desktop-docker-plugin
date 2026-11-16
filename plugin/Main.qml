import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl
import "pages"

ColumnLayout {
    id: root
    readonly property var pages: [containers, images, networks, volumes, engine]
    anchors.fill: parent
    anchors.margins: 24
    spacing: 12
    property int tab: 0

    SectionHeading { Layout.fillWidth: true; title: "Docker" }
    AppText {
        visible: !AccountSession.administrator
        text: "Для управления Docker войдите как администратор."
    }
    RowLayout {
        visible: AccountSession.administrator
        Repeater {
            model: ["Контейнеры", "Образы", "Сети", "Тома", "Docker Engine"]
            DefaultButton {
                required property int index
                required property string modelData
                text: modelData
                primary: root.tab === index
                onClicked: root.tab = index
            }
        }
    }
    Loader {
        Layout.fillWidth: true
        Layout.fillHeight: true
        active: AccountSession.administrator
        sourceComponent: root.pages[root.tab]
    }
    Component { id: containers; Containers {} }
    Component { id: images; Images {} }
    Component { id: networks; Networks {} }
    Component { id: volumes; Volumes {} }
    Component { id: engine; EngineInfo {} }
}
