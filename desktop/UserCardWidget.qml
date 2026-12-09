import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../components"

WidgetCard {
  id: root
  required property var service

  width: Style.space(250)
  height: row.implicitHeight + padding * 2

  Row {
    id: row
    width: parent.width - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.md

    Rectangle {
      width: Style.space(44)
      height: Style.space(44)
      radius: Style.space(22)
      color: Commons.Color.accent

      PlainText {
        anchors.centerIn: parent
        text: service.username.slice(0, 1).toUpperCase()
        font.pixelSize: Style.font.title
        font.bold: true
        color: Commons.Color.background
      }
    }

    Column {
      width: parent.width - Style.space(44) - Style.spacing.md
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(2)

      PlainText {
        width: parent.width
        text: service.username + "@" + service.hostnameStr
        font.bold: true
      }

      PlainText {
        width: parent.width
        font.pixelSize: Style.font.caption
        color: Commons.Color.muted
        text: "Up " + service.uptimeStr
      }
    }
  }
}
