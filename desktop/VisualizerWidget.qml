import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

WidgetCard {
  id: root
  required property var service
  property int maxWidth: Style.space(480)

  readonly property bool hasCava: service ? service.binaryAvailable("cava") : false
  property var bars: [6, 12, 20, 14, 8, 22, 28, 18, 10, 16, 24, 14, 9, 19, 26, 15, 11, 18, 21, 13, 8, 16, 12, 7]

  width: Math.min(maxWidth, Style.space(440))
  height: hasCava ? Style.space(96) : (missingCol.implicitHeight + padding * 2)

  Process {
    id: cavaProc
    running: root.visible && root.hasCava
    command: ["sh", "-c", "printf '[general]\\nbars = 24\\nframerate = 30\\n[output]\\nmethod = raw\\nraw_target = /dev/stdout\\ndata_format = ascii\\nascii_max_range = 60\\n' | cava -p /dev/stdin"]
    stdout: SplitParser {
      onRead: function(line) {
        var parts = line.trim().split(";")
        var out = []
        for (var i = 0; i < parts.length && out.length < 24; i++) {
          if (parts[i].length > 0) out.push(Math.max(3, Math.min(60, parseInt(parts[i], 10) || 3)))
        }
        if (out.length > 0) root.bars = out
      }
    }
  }

  Row {
    anchors.bottom: parent.bottom
    anchors.bottomMargin: root.padding
    anchors.horizontalCenter: parent.horizontalCenter
    visible: root.hasCava
    spacing: Style.space(5)
    height: Style.space(64)

    Repeater {
      model: root.bars
      delegate: Rectangle {
        required property int modelData
        width: Style.space(10)
        height: Math.max(4, modelData)
        anchors.bottom: parent.bottom
        radius: Style.space(4)
        color: Commons.Color.accent

        Behavior on height {
          NumberAnimation { duration: 60 }
        }
      }
    }
  }

  Column {
    id: missingCol
    visible: !root.hasCava
    width: parent.width - root.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.xs

    PlainText {
      text: "Audio Visualizer (cava missing)"
      font.bold: true
      color: Commons.Color.warning
    }
    PlainText {
      width: parent.width
      font.pixelSize: Style.font.caption
      text: service.installCommandFor("cava")
      color: Commons.Color.muted
    }
    Button {
      text: "Copy install command"
      onClicked: service.copyToClipboard(service.installCommandFor("cava"))
    }
  }
}
