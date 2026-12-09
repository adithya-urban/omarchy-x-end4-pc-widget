import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

WidgetCard {
  id: root
  required property var service

  readonly property var items: (service && service.settings && service.settings.todoItems) ? service.settings.todoItems : []
  width: Style.space(280)
  height: col.implicitHeight + padding * 2

  Column {
    id: col
    width: parent.width - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.sm

    PlainText {
      text: "Todo"
      font.pixelSize: Style.font.subtitle
      font.bold: true
      color: Commons.Color.accent
    }

    Row {
      width: parent.width
      spacing: Style.spacing.xs

      TextField {
        id: newTodoInput
        width: parent.width - Style.space(52)
        placeholderText: "Add task..."
        onAccepted: {
          service.addTodo(text)
          text = ""
        }
      }

      Button {
        width: Style.space(46)
        height: newTodoInput.implicitHeight
        text: "Add"
        onClicked: {
          service.addTodo(newTodoInput.text)
          newTodoInput.text = ""
        }
      }
    }

    Repeater {
      model: root.items
      delegate: Row {
        required property var modelData
        required property int index
        width: col.width
        spacing: Style.spacing.xs

        Button {
          width: Style.space(24)
          height: Style.space(24)
          text: modelData.done ? "\u{F0134}" : "\u{F0130}"
          active: !!modelData.done
          onClicked: service.toggleTodo(index)
        }

        PlainText {
          width: col.width - Style.space(56)
          height: Style.space(24)
          verticalAlignment: Text.AlignVCenter
          text: String(modelData.text || "")
          font.strikeout: !!modelData.done
          color: modelData.done ? Commons.Color.muted : Commons.Color.foreground
        }

        Button {
          width: Style.space(24)
          height: Style.space(24)
          text: "\u{F0156}"
          onClicked: service.removeTodo(index)
        }
      }
    }
  }
}
