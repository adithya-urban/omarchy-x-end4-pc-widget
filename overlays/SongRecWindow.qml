import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

FloatingToolWindow {
  id: win
  overlayId: "songRec"
  title: "Song Recognition"
  cardWidth: Style.space(320)
  cardHeight: Style.space(220)

  readonly property bool hasSongRec: win.service.binaryAvailable("songrec")

  Column {
    anchors.fill: parent
    spacing: Style.spacing.md

    Column {
      visible: !win.hasSongRec
      width: parent.width
      spacing: Style.spacing.sm

      PlainText {
        width: parent.width
        wrapMode: Text.WordWrap
        color: Commons.Color.warning
        text: "songrec is not installed yet."
      }
      PlainText {
        width: parent.width
        font.pixelSize: Style.font.caption
        color: Commons.Color.muted
        text: win.service.installCommandFor("songrec")
      }
      Button {
        text: "Copy install command"
        onClicked: win.service.copyToClipboard(win.service.installCommandFor("songrec"))
      }
    }

    Column {
      visible: win.hasSongRec
      width: parent.width
      spacing: Style.spacing.md

      Button {
        width: parent.width
        text: win.service.songRecListening ? "Listening..." : "Identify Playing Audio"
        active: win.service.songRecListening
        onClicked: win.service.startSongRecognition()
      }

      PlainText {
        width: parent.width
        wrapMode: Text.WordWrap
        text: win.service.songRecResult || "Press Identify to recognize audio."
      }
    }
  }
}
