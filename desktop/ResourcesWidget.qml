import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../components"

WidgetCard {
  id: root
  required property var service

  width: Style.space(260)
  height: col.implicitHeight + padding * 2

  Column {
    id: col
    width: parent.width - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.sm

    PlainText {
      text: "System Resources"
      font.pixelSize: Style.font.subtitle
      font.bold: true
      color: Commons.Color.accent
    }

    Repeater {
      model: [
        { label: "CPU", value: service.cpuPercent, detail: service.cpuPercent + "%" },
        { label: "RAM", value: service.memPercent, detail: service.memUsedStr + " / " + service.memTotalStr },
        { label: "Disk", value: service.diskPercent, detail: service.diskPercent + "%" }
      ]
      delegate: Column {
        required property var modelData
        width: col.width
        spacing: Style.space(3)

        Row {
          width: parent.width
          PlainText {
            width: parent.width * 0.35
            text: modelData.label
            font.pixelSize: Style.font.caption
            font.bold: true
          }
          PlainText {
            width: parent.width * 0.65
            horizontalAlignment: Text.AlignRight
            text: modelData.detail
            font.pixelSize: Style.font.caption
            color: Commons.Color.muted
          }
        }

        Rectangle {
          width: parent.width
          height: Style.space(6)
          radius: Style.space(3)
          color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.14)

          Rectangle {
            width: Math.max(4, parent.width * Math.max(0, Math.min(100, modelData.value)) / 100)
            height: parent.height
            radius: Style.space(3)
            color: modelData.value > 85 ? Commons.Color.urgent : Commons.Color.accent
          }
        }
      }
    }
  }
}
