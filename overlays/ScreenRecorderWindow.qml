import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

FloatingToolWindow {
  id: win
  overlayId: "screenRecorder"
  title: "Screen Recorder"
  cardWidth: Style.space(320)
  cardHeight: Style.space(210)

  Column {
    anchors.centerIn: parent
    width: parent.width
    spacing: Style.spacing.md

    PlainText {
      width: parent.width
      wrapMode: Text.WordWrap
      text: win.service.binaryAvailable("gpu-screen-recorder")
        ? "Uses Omarchy's gpu-screen-recorder pipeline. Saves to ~/Videos."
        : "gpu-screen-recorder is not on PATH."
      color: Commons.Color.muted
    }

    Row {
      width: parent.width
      spacing: Style.spacing.sm

      Button {
        width: (parent.width - Style.spacing.sm) / 2
        text: "Toggle Fullscreen"
        active: win.service.recordingActive
        onClicked: win.service.toggleScreenRecording("screen")
      }

      Button {
        width: (parent.width - Style.spacing.sm) / 2
        text: "Toggle Region"
        onClicked: win.service.toggleScreenRecording("region")
      }
    }

    PlainText {
      width: parent.width
      font.pixelSize: Style.font.caption
      color: Commons.Color.accent
      text: "Status: " + win.service.recordingStatus
    }
  }
}
