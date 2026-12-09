import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

WidgetCard {
  id: root
  required property var service

  width: Style.space(310)
  height: col.implicitHeight + padding * 2

  Column {
    id: col
    width: parent.width - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.sm

    Row {
      width: parent.width
      spacing: Style.spacing.sm

      Rectangle {
        width: Style.space(52)
        height: Style.space(52)
        radius: Style.space(8)
        color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.1)
        clip: true

        Image {
          anchors.fill: parent
          source: service.mediaArt
          fillMode: Image.PreserveAspectCrop
          visible: service.mediaArt.length > 0
          asynchronous: true
        }

        PlainText {
          anchors.centerIn: parent
          visible: service.mediaArt.length === 0
          text: "\u{F075A}"
          font.pixelSize: Style.font.title
          color: Commons.Color.accent
        }
      }

      Column {
        width: parent.width - Style.space(52) - Style.spacing.sm
        spacing: Style.space(2)
        anchors.verticalCenter: parent.verticalCenter

        PlainText {
          width: parent.width
          text: service.mediaTitle
          font.bold: true
        }

        PlainText {
          width: parent.width
          text: service.mediaArtist || "MPRIS"
          font.pixelSize: Style.font.caption
          color: Commons.Color.muted
        }
      }
    }

    PlainText {
      width: parent.width
      visible: service.currentLyricLine.length > 0
      text: service.currentLyricLine
      font.pixelSize: Style.font.caption
      font.italic: true
      color: Commons.Color.accent
      wrapMode: Text.WordWrap
      maximumLineCount: 2
    }

    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: Style.spacing.sm

      Button {
        width: Style.space(34)
        height: Style.space(28)
        text: "\u{F04AE}"
        enabled: !!(service.activePlayer && service.activePlayer.canGoPrevious)
        onClicked: if (service.activePlayer) service.activePlayer.previous()
      }

      Button {
        width: Style.space(42)
        height: Style.space(28)
        text: service.mediaPlaying ? "\u{F03E4}" : "\u{F040A}"
        active: service.mediaPlaying
        enabled: !!service.activePlayer
        onClicked: if (service.activePlayer) service.activePlayer.togglePlaying()
      }

      Button {
        width: Style.space(34)
        height: Style.space(28)
        text: "\u{F04AD}"
        enabled: !!(service.activePlayer && service.activePlayer.canGoNext)
        onClicked: if (service.activePlayer) service.activePlayer.next()
      }
    }
  }
}
