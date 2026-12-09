import QtQuick
import Quickshell
import "overlays"

Item {
  id: root
  required property var service
  required property var strings

  Loader {
    active: service.isOverlayOpen("dropShelf")
    sourceComponent: DropShelfWindow { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("overlayNotes")
    sourceComponent: OverlayNotesWindow { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("pomodoro")
    sourceComponent: PomodoroWindow { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("volumeMixer")
    sourceComponent: VolumeMixerWindow { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("screenRecorder")
    sourceComponent: ScreenRecorderWindow { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("football")
    sourceComponent: FootballWindow { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("crosshair")
    sourceComponent: CrosshairOverlay { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("screenFrame")
    sourceComponent: ScreenFrameOverlay { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("equalizer")
    sourceComponent: EqualizerWindow { service: root.service }
  }

  Loader {
    active: service.isOverlayOpen("songRec")
    sourceComponent: SongRecWindow { service: root.service }
  }
}
