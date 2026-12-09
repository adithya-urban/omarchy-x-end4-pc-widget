import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../components"

WidgetCard {
  id: root
  required property var service

  readonly property string banner: (service && service.settings && service.settings.customText)
    ? String(service.settings.customText)
    : "Stay sharp."

  width: Math.min(Style.space(420), Math.max(Style.space(180), label.implicitWidth + padding * 2))
  height: label.implicitHeight + padding * 2

  PlainText {
    id: label
    anchors.centerIn: parent
    width: Math.min(Style.space(390), implicitWidth)
    text: root.banner
    font.pixelSize: Style.font.title
    font.bold: true
    wrapMode: Text.WordWrap
    color: Commons.Color.foreground
  }
}
