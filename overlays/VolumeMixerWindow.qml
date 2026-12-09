import QtQuick
import Quickshell.Services.Pipewire
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

FloatingToolWindow {
  id: win
  overlayId: "volumeMixer"
  title: "Volume Mixer"
  cardWidth: Style.space(350)
  cardHeight: Style.space(320)

  readonly property var defaultSink: Pipewire.defaultAudioSink
  readonly property var allNodes: Pipewire.nodes ? Pipewire.nodes.values : []
  readonly property var playbackStreams: {
    var out = []
    for (var i = 0; i < allNodes.length; i++) {
      var n = allNodes[i]
      if (n && n.isStream && n.isSink && n.audio) out.push(n)
    }
    return out
  }

  PwObjectTracker { objects: win.defaultSink ? [win.defaultSink] : [] }
  PwObjectTracker { objects: win.playbackStreams }

  Column {
    anchors.fill: parent
    spacing: Style.spacing.md

    Column {
      width: parent.width
      spacing: Style.spacing.xs
      visible: !!(win.defaultSink && win.defaultSink.audio)

      Row {
        width: parent.width
        PlainText {
          width: parent.width - Style.space(48)
          text: "Master Output"
          font.bold: true
          color: Commons.Color.accent
        }
        PlainText {
          width: Style.space(48)
          horizontalAlignment: Text.AlignRight
          text: (win.defaultSink && win.defaultSink.audio)
            ? Math.round(win.defaultSink.audio.volume * 100) + "%"
            : "0%"
        }
      }

      PanelSlider {
        width: parent.width
        minimum: 0
        maximum: 1.0
        value: (win.defaultSink && win.defaultSink.audio) ? win.defaultSink.audio.volume : 0
        onMoved: function(v) {
          if (win.defaultSink && win.defaultSink.audio) win.defaultSink.audio.volume = v
        }
        onRightClicked: {
          if (win.defaultSink && win.defaultSink.audio)
            win.defaultSink.audio.muted = !win.defaultSink.audio.muted
        }
      }
    }

    PlainText {
      text: "Applications"
      font.bold: true
      color: Commons.Color.muted
    }

    PlainText {
      visible: win.playbackStreams.length === 0
      text: "No active audio streams"
      color: Commons.Color.muted
    }

    ListView {
      width: parent.width
      height: parent.height - Style.space(106)
      model: win.playbackStreams
      clip: true
      spacing: Style.spacing.sm

      delegate: Column {
        required property var modelData
        width: parent ? parent.width : Style.space(310)
        spacing: Style.space(2)

        Row {
          width: parent.width
          PlainText {
            width: parent.width - Style.space(48)
            text: win.service.sanitizeText(modelData.description || modelData.name || "App", 32)
          }
          PlainText {
            width: Style.space(48)
            horizontalAlignment: Text.AlignRight
            font.pixelSize: Style.font.caption
            color: Commons.Color.muted
            text: modelData.audio ? Math.round(modelData.audio.volume * 100) + "%" : "0%"
          }
        }

        PanelSlider {
          width: parent.width
          minimum: 0
          maximum: 1.0
          value: modelData.audio ? modelData.audio.volume : 0
          onMoved: function(v) {
            if (modelData.audio) modelData.audio.volume = v
          }
        }
      }
    }
  }
}
