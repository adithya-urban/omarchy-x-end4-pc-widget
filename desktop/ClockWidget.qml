import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../components"

WidgetCard {
  id: root
  required property var service

  property date now: new Date()
  width: Math.max(Style.space(220), col.implicitWidth + padding * 2)
  height: col.implicitHeight + padding * 2

  Timer {
    interval: 1000
    repeat: true
    running: root.visible
    onTriggered: root.now = new Date()
  }

  Column {
    id: col
    anchors.centerIn: parent
    spacing: Style.spacing.xs

    PlainText {
      text: Qt.formatTime(root.now, "HH:mm")
      font.pixelSize: Math.round(Style.font.display * 2.1)
      font.bold: true
      color: Commons.Color.accent
    }

    PlainText {
      text: root.now.toLocaleDateString(Qt.locale(Commons.I18n.formatLocale), "dddd, MMM d")
      font.pixelSize: Style.font.subtitle
      color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.8)
    }
  }
}
