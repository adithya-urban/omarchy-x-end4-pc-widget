import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

PanelWindow {
  id: win

  required property var service
  required property string overlayId
  required property string title
  property int cardWidth: Style.space(340)
  property int cardHeight: Style.space(280)
  default property alias body: bodyBox.data

  visible: true
  color: "transparent"
  implicitWidth: cardWidth
  implicitHeight: cardHeight

  WlrLayershell.namespace: "omarchy-widget-studio-" + overlayId
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
  exclusionMode: ExclusionMode.Ignore

  WidgetCard {
    anchors.fill: parent
    surfaceOpacity: 0.94

    Column {
      anchors.fill: parent
      spacing: Style.spacing.sm

      Row {
        width: parent.width
        spacing: Style.spacing.xs

        PlainText {
          width: parent.width - Style.space(32)
          height: Style.space(26)
          verticalAlignment: Text.AlignVCenter
          text: win.title
          font.pixelSize: Style.font.subtitle
          font.bold: true
          color: Commons.Color.accent
        }

        Button {
          width: Style.space(28)
          height: Style.space(26)
          text: "\u{F0156}"
          tooltipText: "Close"
          onClicked: win.service.setOverlayOpen(win.overlayId, false)
        }
      }

      Item {
        id: bodyBox
        width: parent.width
        height: parent.height - Style.space(26) - Style.spacing.sm
      }
    }
  }
}
