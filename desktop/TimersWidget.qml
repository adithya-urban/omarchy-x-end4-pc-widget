import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

WidgetCard {
  id: root
  required property var service

  width: Style.space(260)
  height: col.implicitHeight + padding * 2

  function formatSec(total) {
    var m = Math.floor(total / 60)
    var s = total % 60
    return String(m).padStart(2, "0") + ":" + String(s).padStart(2, "0")
  }

  Column {
    id: col
    width: parent.width - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.sm

    PlainText {
      text: "Timers"
      font.pixelSize: Style.font.subtitle
      font.bold: true
      color: Commons.Color.accent
    }

    Row {
      width: parent.width
      spacing: Style.spacing.xs
      Repeater {
        model: [
          { label: "5m", sec: 300 },
          { label: "10m", sec: 600 },
          { label: "25m", sec: 1500 }
        ]
        delegate: Button {
          required property var modelData
          width: (col.width - Style.spacing.xs * 2) / 3
          text: "+" + modelData.label
          onClicked: service.addTimer(modelData.sec, modelData.label + " timer")
        }
      }
    }

    PlainText {
      visible: service.activeTimers.length === 0
      text: "No active timers"
      font.pixelSize: Style.font.caption
      color: Commons.Color.muted
    }

    Repeater {
      model: service.activeTimers
      delegate: Row {
        required property var modelData
        required property int index
        width: col.width
        spacing: Style.spacing.xs

        PlainText {
          width: col.width - Style.space(116)
          height: Style.space(26)
          verticalAlignment: Text.AlignVCenter
          text: String(modelData.label)
        }

        PlainText {
          width: Style.space(52)
          height: Style.space(26)
          verticalAlignment: Text.AlignVCenter
          horizontalAlignment: Text.AlignRight
          font.bold: true
          color: Commons.Color.accent
          text: root.formatSec(modelData.remaining)
        }

        Button {
          width: Style.space(26)
          height: Style.space(26)
          text: modelData.running ? "\u{F03E4}" : "\u{F040A}"
          onClicked: service.toggleTimerRunning(index)
        }

        Button {
          width: Style.space(26)
          height: Style.space(26)
          text: "\u{F0156}"
          onClicked: service.removeTimer(index)
        }
      }
    }
  }
}
