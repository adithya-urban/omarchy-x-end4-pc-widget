import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../components"

WidgetCard {
  id: root
  required property var service

  property date now: new Date()
  readonly property var zones: (service && service.settings && service.settings.worldClocks) ? service.settings.worldClocks : []

  width: Style.space(240)
  height: col.implicitHeight + padding * 2

  Timer {
    interval: 15000
    repeat: true
    running: root.visible
    onTriggered: root.now = new Date()
  }

  function timeForOffset(offsetMin) {
    var utcMs = now.getTime() + now.getTimezoneOffset() * 60000
    var d = new Date(utcMs + offsetMin * 60000)
    var hh = String(d.getHours()).padStart(2, "0")
    var mm = String(d.getMinutes()).padStart(2, "0")
    return hh + ":" + mm
  }

  Column {
    id: col
    width: parent.width - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.sm

    PlainText {
      text: "World Clock"
      font.pixelSize: Style.font.subtitle
      font.bold: true
      color: Commons.Color.accent
    }

    Repeater {
      model: root.zones
      delegate: Row {
        required property var modelData
        width: col.width
        spacing: Style.spacing.sm

        PlainText {
          width: col.width * 0.5
          text: String(modelData.label || "UTC")
          font.bold: true
        }

        PlainText {
          width: col.width * 0.5
          horizontalAlignment: Text.AlignRight
          text: root.timeForOffset(Number(modelData.offsetMinutes || 0))
          color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.85)
        }
      }
    }
  }
}
