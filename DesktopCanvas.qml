import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons
import "components"
import "desktop"

PanelWindow {
  id: canvas

  required property var service
  required property var strings

  readonly property var monitor: Hyprland.monitorFor(screen)
  readonly property var workspace: monitor ? monitor.activeWorkspace : null
  readonly property int workspaceId: workspace ? workspace.id : -1

  readonly property bool hasFullscreen: {
    var toplevels = Hyprland.toplevels.values
    for (var i = 0; i < toplevels.length; i++) {
      var tl = toplevels[i]
      if (!tl.workspace || tl.workspace.id !== workspaceId) continue
      var ipc = tl.lastIpcObject
      if (ipc && ipc.fullscreen && ipc.fullscreen > 0) return true
    }
    return false
  }

  readonly property bool anyDesktopEnabled: service ? service.activeDesktopCount > 0 : false
  readonly property bool hiddenBySession: !!(service && service.shell && service.shell.sessionLocked)

  visible: anyDesktopEnabled && !hasFullscreen && !hiddenBySession
  color: "transparent"

  WlrLayershell.namespace: "omarchy-widget-studio-desktop"
  WlrLayershell.layer: WlrLayer.Bottom
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
  exclusionMode: ExclusionMode.Ignore
  exclusiveZone: 0

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  readonly property var desktopIds: [
    "clock", "worldClock", "calendar", "weather", "media", "visualizer",
    "resources", "todo", "notes", "timers", "userCard", "customText", "pinnedImage"
  ]

  function componentFor(id) {
    switch (id) {
      case "clock": return compClock
      case "worldClock": return compWorldClock
      case "calendar": return compCalendar
      case "weather": return compWeather
      case "media": return compMedia
      case "visualizer": return compVisualizer
      case "resources": return compResources
      case "todo": return compTodo
      case "notes": return compNotes
      case "timers": return compTimers
      case "userCard": return compUserCard
      case "customText": return compCustomText
      case "pinnedImage": return compPinnedImage
      default: return null
    }
  }

  Repeater {
    model: canvas.desktopIds

    delegate: Loader {
      id: slotLoader
      required property string modelData
      active: canvas.visible && !!canvas.service && canvas.service.isDesktopEnabled(modelData)

      sourceComponent: DraggableWidget {
        service: canvas.service
        widgetId: slotLoader.modelData
        screenWidth: canvas.width
        screenHeight: canvas.height

        Loader {
          sourceComponent: canvas.componentFor(slotLoader.modelData)
        }
      }
    }
  }

  Component { id: compClock; ClockWidget { service: canvas.service } }
  Component { id: compWorldClock; WorldClockWidget { service: canvas.service } }
  Component { id: compCalendar; CalendarWidget { service: canvas.service } }
  Component { id: compWeather; WeatherWidget { service: canvas.service } }
  Component { id: compMedia; MediaWidget { service: canvas.service } }
  Component { id: compVisualizer; VisualizerWidget { service: canvas.service; maxWidth: Math.min(Style.space(520), canvas.width - 32) } }
  Component { id: compResources; ResourcesWidget { service: canvas.service } }
  Component { id: compTodo; TodoWidget { service: canvas.service } }
  Component { id: compNotes; NotesWidget { service: canvas.service } }
  Component { id: compTimers; TimersWidget { service: canvas.service } }
  Component { id: compUserCard; UserCardWidget { service: canvas.service } }
  Component { id: compCustomText; CustomTextWidget { service: canvas.service } }
  Component { id: compPinnedImage; PinnedImageWidget { service: canvas.service } }
}
