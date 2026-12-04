pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl_desktop
import "../api"
import "../DockerOperations.js" as Api

ColumnLayout {
    id: root
    property var webClient: null
    required property string resource
    required property var identify
    required property var unpack
    required property var describe
    required property var actions
    property var createAction: null
    property var extraAction: null
    property var toolbarActions: []
    property string createLabel: ""
    property var rowLabel: item => item.Name || identify(item)
    property var rowDescription: item => item.Driver || ""
    property var inspectionPath: item => "/docker/" + Api.resource(resource, identify(item))
    property var entries: []
    property int shownCount: 40
    readonly property bool administrator: webClient?.server?.session.role === "Administrator"
    readonly property var filtered: entries.filter(item => (rowLabel(item) + " " + rowDescription(item)).toLowerCase().includes(search.text.trim().toLowerCase()))
    signal createRequested()
    spacing: 10
    DockerClient { id: request; webClient: root.webClient }
    function load() {
        request.send("GET", "/docker/" + resource, null, data => { root.entries = root.unpack(data); root.shownCount = 40; });
    }
    function available(operations) { return operations.filter(operation => root.administrator || operation.readOnly); }
    function inspect(item) {
        dialog.openOperation({ title: root.rowLabel(item), readOnly: true,
            request: () => ({method: "GET", path: root.inspectionPath(item), body: null}), report: root.describe });
    }
    Component.onCompleted: load()
    AppTextInput {
        id: search
        Layout.fillWidth: true
        placeholderText: "Поиск…"
        onTextChanged: { root.shownCount = 40; list.positionViewAtBeginning(); }
    }
    Flow {
        Layout.fillWidth: true
        Layout.preferredHeight: childrenRect.height
        spacing: 8
        AppButton { text: "Обновить"; elementStyle: Styles.currentTheme.button.secondary; enabled: !request.busy; onClicked: root.load() }
        AppButton {
            text: root.createAction?.title || root.createLabel
            visible: root.administrator && (!!root.createAction || root.createLabel.length > 0)
            elementStyle: Styles.currentTheme.button.secondary
            onClicked: { if (root.createAction) dialog.openOperation(root.createAction); else root.createRequested(); }
        }
        AppButton { text: root.extraAction?.title || ""; visible: root.administrator && !!root.extraAction; elementStyle: Styles.currentTheme.button.secondary; onClicked: dialog.openOperation(root.extraAction) }
        AppButton {
            id: toolbar
            text: "Действия"
            visible: root.available(root.toolbarActions).length > 0
            elementStyle: Styles.currentTheme.button.secondary
            onClicked: toolbarMenu.popup(toolbar)
        }
    }
    DockerActionMenu { id: toolbarMenu; operations: root.available(root.toolbarActions); onChosen: operation => dialog.openOperation(operation) }
    AppText { Layout.fillWidth: true; visible: text.length > 0; text: request.error; textFormat: Text.PlainText; wrapMode: Text.Wrap }
    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 10
        model: root.filtered.slice(0, root.shownCount)
        function revealMore() { if (atYEnd && root.shownCount < root.filtered.length) root.shownCount += 40; }
        onAtYEndChanged: revealMore()
        onContentHeightChanged: Qt.callLater(revealMore)
        delegate: AppCard {
            id: card
            required property var modelData
            width: list.width
            contentItem: ColumnLayout {
                AppSubHeading { Layout.fillWidth: true; text: root.rowLabel(card.modelData); textFormat: Text.PlainText; wrapMode: Text.Wrap }
                AppText { Layout.fillWidth: true; text: root.rowDescription(card.modelData); visible: text.length > 0; textFormat: Text.PlainText; wrapMode: Text.Wrap; elementStyle: Styles.currentTheme.text.muted }
                RowLayout {
                    AppButton { text: "Подробнее"; elementStyle: Styles.currentTheme.button.secondary; onClicked: root.inspect(card.modelData) }
                    AppButton {
                        id: actionButton
                        text: "Действия"
                        visible: root.available(root.actions(root.identify(card.modelData), card.modelData)).length > 0
                        elementStyle: Styles.currentTheme.button.secondary
                        onClicked: { menu.operations = root.available(root.actions(root.identify(card.modelData), card.modelData)); menu.popup(actionButton); }
                    }
                }
            }
        }
        ScrollBar.vertical: ScrollBar {}
        AppText { anchors.centerIn: parent; visible: list.count === 0; text: request.busy ? "Загрузка…" : "Нет записей" }
    }
    DockerActionMenu { id: menu; onChosen: operation => dialog.openOperation(operation) }
    DockerActionDialog { id: dialog; transientParent: root.Window.window; webClient: root.webClient; onCompleted: root.load() }
}
