import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl

ColumnLayout {
    id: root

    function reset() {
        command.clear()
        argumentsModel.clear()
    }

    function tokens() {
        const values = command.text.trim() ? [command.text.trim()] : []
        for (let index = 0; index < argumentsModel.count; index++) {
            const argument = argumentsModel.get(index)
            if (argument.argumentName.trim())
                values.push(argument.argumentName.trim())
            if (argument.argumentValue !== "")
                values.push(argument.argumentValue)
        }
        return values
    }

    ListModel { id: argumentsModel }

    AppField {
        id: command
        Layout.fillWidth: true
        placeholderText: "Команда (необязательно), например sleep"
    }
    RowLayout {
        Layout.fillWidth: true
        AppText { Layout.fillWidth: true; text: "Аргументы команды"; font.bold: true }
        AppIconButton {
            glyph: Qt.resolvedUrl("../icons/plus-lg.svg")
            caption: "Добавить аргумент"
            onClicked: argumentsModel.append({ argumentName: "", argumentValue: "" })
        }
    }
    AppText {
        Layout.fillWidth: true
        color: Theme.palette.muted
        text: "Для флага укажите название, например --timeout. Для позиционного аргумента заполните только значение."
    }
    ScrollView {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(150, argumentsRows.implicitHeight)
        visible: argumentsModel.count > 0
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            id: argumentsRows
            width: parent.width

            Repeater {
                model: argumentsModel
                delegate: RowLayout {
                    id: argumentRow
                    required property int index
                    required property string argumentName
                    required property string argumentValue

                    AppField {
                        Layout.fillWidth: true
                        text: argumentRow.argumentName
                        placeholderText: "Название"
                        onTextEdited: argumentsModel.setProperty(argumentRow.index, "argumentName", text)
                    }
                    AppField {
                        Layout.fillWidth: true
                        text: argumentRow.argumentValue
                        placeholderText: "Значение"
                        onTextEdited: argumentsModel.setProperty(argumentRow.index, "argumentValue", text)
                    }
                    AppIconButton {
                        glyph: Qt.resolvedUrl("../icons/x-lg.svg")
                        caption: "Удалить аргумент"
                        onClicked: argumentsModel.remove(argumentRow.index)
                    }
                }
            }
        }
    }
}
