import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

PanelWindow {
  id: win
  required property var service

  visible: true
  color: "transparent"
  WlrLayershell.namespace: "omarchy-widget-studio-frame"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore
  mask: Region {}

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  Rectangle {
    anchors.fill: parent
    anchors.margins: 4
    radius: Style.cornerRadius > 0 ? Style.cornerRadius + 6 : 16
    color: "transparent"
    border.width: 3
    border.color: Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 0.55)
  }
}
