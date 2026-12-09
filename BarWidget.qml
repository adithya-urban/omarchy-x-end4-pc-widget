import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "adithya.widget-studio"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property var studioService: (root.bar && root.bar.shell && typeof root.bar.shell.serviceFor === "function")
    ? root.bar.shell.serviceFor("adithya.widget-studio")
    : null
  readonly property int activeCount: studioService ? studioService.totalActiveCount : 0

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F056E}"
    active: !!(root.bar && root.bar.shell && typeof root.bar.shell.isPluginOpen === "function" && root.bar.shell.isPluginOpen("adithya.widget-studio"))
    tooltipText: strings.t("studio.barTooltip").arg(Commons.I18n.formatNumber(root.activeCount))

    onPressed: function(mouseButton) {
      if (!root.bar) return
      if (mouseButton === Qt.RightButton && root.studioService) {
        root.studioService.toggleLock()
        return
      }
      if (root.bar.shell && typeof root.bar.shell.toggle === "function") {
        if (!root.bar.shell.toggle("adithya.widget-studio", "{}")) {
          root.bar.run("omarchy-shell shell toggle adithya.widget-studio")
        }
      } else {
        root.bar.run("omarchy-shell shell toggle adithya.widget-studio")
      }
    }
  }
}
