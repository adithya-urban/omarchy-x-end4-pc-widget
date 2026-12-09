import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../components"

WidgetCard {
  id: root
  required property var service

  readonly property string imgPath: (service && service.settings && service.settings.pinnedImagePath)
    ? String(service.settings.pinnedImagePath).trim()
    : ""
  readonly property string imgUrl: imgPath
    ? (imgPath.indexOf("file://") === 0 ? imgPath : "file://" + imgPath)
    : ""

  width: Style.space(240)
  height: Style.space(180)

  Rectangle {
    anchors.fill: parent
    anchors.margins: root.padding
    radius: Style.space(8)
    color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.08)
    clip: true

    Image {
      anchors.fill: parent
      source: root.imgUrl
      fillMode: Image.PreserveAspectCrop
      asynchronous: true
      visible: root.imgUrl.length > 0 && status === Image.Ready
    }

    PlainText {
      anchors.centerIn: parent
      width: parent.width - 16
      horizontalAlignment: Text.AlignHCenter
      wrapMode: Text.WordWrap
      visible: root.imgUrl.length === 0
      font.pixelSize: Style.font.caption
      color: Commons.Color.muted
      text: "Set an image path in Widget Studio -> Quick Customize"
    }
  }
}
