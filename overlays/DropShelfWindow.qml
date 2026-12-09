import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

FloatingToolWindow {
  id: win
  overlayId: "dropShelf"
  title: "Drop Shelf"
  cardWidth: Style.space(340)
  cardHeight: Style.space(300)

  Column {
    anchors.fill: parent
    spacing: Style.spacing.sm

    Rectangle {
      width: parent.width
      height: Style.space(70)
      radius: Style.space(8)
      color: dropArea.containsDrag
        ? Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 0.2)
        : Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.06)
      border.width: 1
      border.color: dropArea.containsDrag ? Commons.Color.accent : Commons.Color.muted

      PlainText {
        anchors.centerIn: parent
        text: "Drop files here to stage paths"
        color: Commons.Color.muted
      }

      DropArea {
        id: dropArea
        anchors.fill: parent
        onDropped: function(drop) {
          if (drop.hasUrls) {
            for (var i = 0; i < drop.urls.length; i++) {
              win.service.addShelfUrl(drop.urls[i])
            }
          }
        }
      }
    }

    ListView {
      width: parent.width
      height: parent.height - Style.space(114)
      model: win.service.shelfFiles
      clip: true
      spacing: Style.spacing.xs

      delegate: Row {
        required property string modelData
        required property int index
        width: parent ? parent.width : Style.space(300)
        spacing: Style.spacing.xs

        PlainText {
          width: parent.width - Style.space(86)
          height: Style.space(26)
          verticalAlignment: Text.AlignVCenter
          text: modelData.split("/").pop() || modelData
        }

        Button {
          width: Style.space(52)
          height: Style.space(26)
          text: "Copy"
          onClicked: win.service.copyToClipboard(modelData)
        }

        Button {
          width: Style.space(26)
          height: Style.space(26)
          text: "\u{F0156}"
          onClicked: win.service.removeShelfFile(index)
        }
      }
    }

    Row {
      width: parent.width
      spacing: Style.spacing.sm

      PlainText {
        width: parent.width - Style.space(76)
        height: Style.space(28)
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: Style.font.caption
        color: Commons.Color.muted
        text: win.service.shelfFiles.length + " staged"
      }

      Button {
        width: Style.space(68)
        height: Style.space(28)
        text: "Clear"
        onClicked: win.service.clearShelf()
      }
    }
  }
}
