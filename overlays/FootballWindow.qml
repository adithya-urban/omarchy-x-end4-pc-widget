import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

FloatingToolWindow {
  id: win
  overlayId: "football"
  title: "Football Tracker"
  cardWidth: Style.space(380)
  cardHeight: Style.space(360)

  Column {
    anchors.fill: parent
    spacing: Style.spacing.sm

    Row {
      width: parent.width
      spacing: Style.spacing.xs

      Repeater {
        model: [
          { code: "eng.1", label: "EPL" },
          { code: "esp.1", label: "LaLiga" },
          { code: "ita.1", label: "Serie A" },
          { code: "ger.1", label: "Bundes" },
          { code: "uefa.champions", label: "UCL" }
        ]
        delegate: Button {
          required property var modelData
          text: modelData.label
          selected: win.service.footballLeague === modelData.code
          onClicked: win.service.setFootballLeague(modelData.code)
        }
      }
    }

    PlainText {
      visible: win.service.footballLoading
      text: "Loading fixtures..."
      color: Commons.Color.muted
    }

    PlainText {
      visible: !win.service.footballLoading && win.service.footballMatches.length === 0
      text: "No fixtures available right now."
      color: Commons.Color.muted
    }

    ListView {
      width: parent.width
      height: parent.height - Style.space(76)
      model: win.service.footballMatches
      clip: true
      spacing: Style.spacing.xs

      delegate: Rectangle {
        required property var modelData
        width: parent ? parent.width : Style.space(340)
        height: Style.space(40)
        radius: Style.space(8)
        color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.06)

        Row {
          anchors.fill: parent
          anchors.margins: Style.spacing.sm
          spacing: Style.spacing.xs

          PlainText {
            width: parent.width * 0.48
            anchors.verticalCenter: parent.verticalCenter
            text: modelData.home + " vs " + modelData.away
            font.bold: true
          }

          PlainText {
            width: parent.width * 0.22
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            color: Commons.Color.accent
            font.bold: true
            text: modelData.homeScore + " - " + modelData.awayScore
          }

          PlainText {
            width: parent.width * 0.28
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            font.pixelSize: Style.font.caption
            color: Commons.Color.muted
            text: modelData.status
          }
        }
      }
    }

    Button {
      anchors.right: parent.right
      text: "Refresh"
      onClicked: win.service.refreshFootball()
    }
  }
}
