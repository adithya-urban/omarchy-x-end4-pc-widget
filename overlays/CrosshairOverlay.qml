import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

PanelWindow {
  id: win
  required property var service

  readonly property int sizePx: (service && service.settings && service.settings.crosshairSize) ? Number(service.settings.crosshairSize) : 18

  visible: true
  color: "transparent"
  WlrLayershell.namespace: "omarchy-widget-studio-crosshair"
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

  Item {
    anchors.centerIn: parent
    width: win.sizePx * 2 + 4
    height: win.sizePx * 2 + 4

    Rectangle {
      anchors.centerIn: parent
      width: 2
      height: win.sizePx * 2
      color: Commons.Color.accent
    }

    Rectangle {
      anchors.centerIn: parent
      width: win.sizePx * 2
      height: 2
      color: Commons.Color.accent
    }

    Rectangle {
      anchors.centerIn: parent
      width: 4
      height: 4
      radius: 2
      color: Commons.Color.urgent
    }
  }
}
