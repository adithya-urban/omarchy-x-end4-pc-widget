import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

FloatingToolWindow {
  id: win
  overlayId: "pomodoro"
  title: "Pomodoro"
  cardWidth: Style.space(280)
  cardHeight: Style.space(220)

  function fmt(sec) {
    var m = Math.floor(sec / 60)
    var s = sec % 60
    return String(m).padStart(2, "0") + ":" + String(s).padStart(2, "0")
  }

  Column {
    anchors.centerIn: parent
    width: parent.width
    spacing: Style.spacing.md

    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: Style.spacing.xs

      Button {
        text: "Focus (25m)"
        selected: win.service.pomodoroPhase === "Focus"
        onClicked: win.service.setPomodoroMode("Focus")
      }
      Button {
        text: "Break (5m)"
        selected: win.service.pomodoroPhase === "Break"
        onClicked: win.service.setPomodoroMode("Break")
      }
    }

    PlainText {
      anchors.horizontalCenter: parent.horizontalCenter
      text: win.fmt(win.service.pomodoroSeconds)
      font.pixelSize: Math.round(Style.font.display * 1.8)
      font.bold: true
      color: Commons.Color.accent
    }

    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: Style.spacing.sm

      Button {
        text: win.service.pomodoroRunning ? "Pause" : "Start"
        active: win.service.pomodoroRunning
        onClicked: win.service.togglePomodoro()
      }
      Button {
        text: "Reset"
        onClicked: win.service.resetPomodoro()
      }
    }
  }
}
