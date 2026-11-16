import QtQuick
import QtQuick.Controls.Basic
import QtQml.Models
import linctrl

Menu {
    id: root
    property var operations: []
    signal chosen(var operation)

    width: 240
    padding: 4
    background: AppCard {}

    Instantiator {
        model: root.operations
        delegate: AppMenuItem {
            required property var modelData
            text: modelData.title
            enabled: modelData.enabled !== false
            onTriggered: root.chosen(modelData)
        }
        onObjectAdded: (index, item) => root.insertItem(index, item)
        onObjectRemoved: (index, item) => root.removeItem(item)
    }
}
