import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "components"

Item {
  id: root

  property var shell: null
  property var manifest: null

  property bool opened: false
  property string filterText: ""
  property string activeTab: "all"
  property string copiedId: ""
  property bool customizeOpen: false

  readonly property var studioService: (shell && typeof shell.serviceFor === "function")
    ? shell.serviceFor("adithya.widget-studio")
    : null

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  property color background: Commons.Color.menu.background
  property color foreground: Commons.Color.menu.text
  property color borderColor: Commons.Color.menu.border
  property var borderSpec: Border.surfaceSpec("menu", "border", borderColor, Math.max(1, Style.space(2)))
  property color scrim: Commons.Color.menu.scrim
  readonly property int cornerRadius: Style.cornerRadius > 0 ? Style.cornerRadius : Style.space(12)

  readonly property var filteredCatalog: {
    if (!studioService) return []
    var list = studioService.catalog || []
    var q = filterText.trim().toLowerCase()
    var out = []
    for (var i = 0; i < list.length; i++) {
      var item = list[i]
      if (activeTab === "desktop" && item.kind !== "desktop") continue
      if (activeTab === "overlay" && item.kind !== "overlay") continue
      if (activeTab === "active" && !studioService.isWidgetActive(item)) continue
      if (q.length > 0) {
        var hay = (item.name + " " + item.desc + " " + item.category + " " + item.kind).toLowerCase()
        if (hay.indexOf(q) === -1) continue
      }
      out.push(item)
    }
    return out
  }

  function open(payloadJson) {
    root.opened = true
    if (root.studioService && typeof root.studioService.refreshBinaries === "function") {
      root.studioService.refreshBinaries()
    }
    Qt.callLater(function() { searchInput.forceActiveFocus() })
  }

  function close() {
    root.opened = false
  }

  function dismiss() {
    root.opened = false
    if (root.shell && typeof root.shell.hide === "function") {
      root.shell.hide((root.manifest && root.manifest.id) || "adithya.widget-studio")
    }
  }

  function toggle() {
    if (root.opened) root.dismiss()
    else root.open("{}")
  }

  OverlayWindow {
    id: panel
    shown: root.opened
    WlrLayershell.namespace: "omarchy-widget-studio"

    Rectangle {
      anchors.fill: parent
      color: root.scrim
    }

    MouseArea {
      anchors.fill: parent
      onClicked: root.dismiss()
    }

    BorderSurface {
      id: card
      width: Math.min(Style.space(820), panel.width - Style.gapsOut * 4)
      height: Math.min(Style.space(620), panel.height - Style.gapsOut * 4)
      radius: root.cornerRadius
      anchors.centerIn: parent
      color: root.background
      borderSpec: root.borderSpec
      padding: Style.spacing.panelPadding

      MouseArea { anchors.fill: parent; onClicked: {} }

      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) {
          if (root.filterText.length > 0) {
            root.filterText = ""
            searchInput.text = ""
          } else {
            root.dismiss()
          }
          event.accepted = true
        }
      }

      Column {
        anchors.fill: parent
        anchors.margins: card.padding
        spacing: Style.spacing.md

        // Header bar
        Row {
          width: parent.width
          spacing: Style.spacing.sm

          Column {
            width: Math.max(Style.space(180), parent.width - controlsRow.implicitWidth - Style.spacing.sm)
            spacing: Style.space(2)

            PlainText {
              text: strings.t("studio.title")
              font.pixelSize: Style.font.title
              font.bold: true
              color: Commons.Color.accent
            }

            PlainText {
              font.pixelSize: Style.font.caption
              color: Commons.Color.muted
              text: root.studioService
                ? strings.t("studio.subtitle")
                    .arg(Commons.I18n.formatNumber(root.studioService.activeDesktopCount))
                    .arg(Commons.I18n.formatNumber(root.studioService.activeOverlayCount))
                : ""
            }
          }

          Row {
            id: controlsRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.spacing.xs

            Button {
              text: root.studioService && root.studioService.widgetsLocked
                ? strings.t("studio.lock")
                : strings.t("studio.unlock")
              active: !!(root.studioService && root.studioService.widgetsLocked)
              onClicked: if (root.studioService) root.studioService.toggleLock()
            }

            Button {
              text: strings.t("studio.quickSettings")
              selected: root.customizeOpen
              onClicked: root.customizeOpen = !root.customizeOpen
            }

            Button {
              text: strings.t("studio.reset")
              onClicked: if (root.studioService) root.studioService.resetPositions()
            }

            Button {
              text: "\u{F0156}"
              tooltipText: strings.t("studio.close")
              onClicked: root.dismiss()
            }
          }
        }

        // Filter row + tabs
        Row {
          width: parent.width
          spacing: Style.spacing.sm

          TextField {
            id: searchInput
            width: Math.max(Style.space(180), parent.width - tabsRow.implicitWidth - Style.spacing.sm)
            placeholderText: strings.t("studio.search")
            onTextChanged: root.filterText = text
          }

          Row {
            id: tabsRow
            spacing: Style.spacing.xs

            Repeater {
              model: [
                { id: "all", label: strings.t("studio.tab.all") },
                { id: "desktop", label: strings.t("studio.tab.desktop") },
                { id: "overlay", label: strings.t("studio.tab.overlay") },
                { id: "active", label: strings.t("studio.tab.active") }
              ]
              delegate: Button {
                required property var modelData
                text: modelData.label
                selected: root.activeTab === modelData.id
                onClicked: root.activeTab = modelData.id
              }
            }
          }
        }

        // Quick Customize drawer
        BorderSurface {
          visible: root.customizeOpen && !!root.studioService
          width: parent.width
          height: visible ? customCol.implicitHeight + Style.spacing.md * 2 : 0
          radius: Style.space(8)
          color: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.05)
          padding: Style.spacing.md

          Column {
            id: customCol
            anchors.fill: parent
            anchors.margins: Style.spacing.md
            spacing: Style.spacing.xs

            Row {
              width: parent.width
              spacing: Style.spacing.sm

              TextField {
                width: (parent.width - Style.spacing.sm) / 2
                placeholderText: strings.t("studio.weatherCityPlaceholder")
                text: (root.studioService && root.studioService.settings.weatherCity) ? String(root.studioService.settings.weatherCity) : ""
                onEditingFinished: if (root.studioService) root.studioService.updateSetting("weatherCity", text)
              }

              TextField {
                width: (parent.width - Style.spacing.sm) / 2
                placeholderText: strings.t("studio.customTextPlaceholder")
                text: (root.studioService && root.studioService.settings.customText) ? String(root.studioService.settings.customText) : ""
                onEditingFinished: if (root.studioService) root.studioService.updateSetting("customText", text)
              }
            }

            Row {
              width: parent.width
              spacing: Style.spacing.sm

              TextField {
                width: parent.width * 0.62
                placeholderText: strings.t("studio.pinnedImagePlaceholder")
                text: (root.studioService && root.studioService.settings.pinnedImagePath) ? String(root.studioService.settings.pinnedImagePath) : ""
                onEditingFinished: if (root.studioService) root.studioService.updateSetting("pinnedImagePath", text)
              }

              PlainText {
                width: parent.width * 0.16
                height: Style.spacing.controlHeight
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: Style.font.caption
                text: strings.t("studio.crosshairSize").arg(
                  Commons.I18n.formatNumber(root.studioService ? Number(root.studioService.settings.crosshairSize || 18) : 18)
                )
              }

              PanelSlider {
                width: parent.width * 0.2
                minimum: 8
                maximum: 40
                step: 2
                integer: true
                value: root.studioService ? Number(root.studioService.settings.crosshairSize || 18) : 18
                onMoved: function(v) {
                  if (root.studioService) root.studioService.updateSetting("crosshairSize", Math.round(v))
                }
              }
            }
          }
        }

        // Empty state
        PlainText {
          visible: root.filteredCatalog.length === 0
          width: parent.width
          horizontalAlignment: Text.AlignHCenter
          color: Commons.Color.muted
          text: strings.t("studio.noMatches")
        }

        // Widget Grid (2 columns)
        GridView {
          id: grid
          width: parent.width
          height: parent.height - y
          clip: true
          model: root.filteredCatalog
          cellWidth: Math.floor(width / 2)
          cellHeight: Style.space(94)

          delegate: Item {
            required property var modelData
            width: grid.cellWidth
            height: grid.cellHeight

            readonly property bool isActive: root.studioService ? root.studioService.isWidgetActive(modelData) : false
            readonly property bool hasBinary: root.studioService ? root.studioService.binaryAvailable(modelData.bin) : true

            Rectangle {
              anchors.fill: parent
              anchors.margins: Style.space(4)
              radius: Style.space(10)
              color: isActive
                ? Qt.rgba(Commons.Color.accent.r, Commons.Color.accent.g, Commons.Color.accent.b, 0.12)
                : Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.05)
              border.width: isActive ? 2 : 1
              border.color: isActive
                ? Commons.Color.accent
                : Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.14)

              MouseArea {
                anchors.fill: parent
                onClicked: if (root.studioService) root.studioService.toggleAny(modelData)
              }

              Column {
                anchors.fill: parent
                anchors.margins: Style.spacing.sm
                spacing: Style.space(4)

                Row {
                  width: parent.width
                  spacing: Style.spacing.xs

                  PlainText {
                    width: Style.space(22)
                    text: modelData.icon
                    font.pixelSize: Style.font.subtitle
                    color: isActive ? Commons.Color.accent : root.foreground
                  }

                  PlainText {
                    width: parent.width - Style.space(138)
                    text: modelData.name
                    font.bold: true
                  }

                  Rectangle {
                    width: badgeLabel.implicitWidth + Style.space(10)
                    height: Style.space(20)
                    radius: Style.space(4)
                    color: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.1)

                    PlainText {
                      id: badgeLabel
                      anchors.centerIn: parent
                      font.pixelSize: Style.font.caption
                      color: Commons.Color.muted
                      text: modelData.kind === "desktop"
                        ? strings.t("studio.desktopBadge")
                        : strings.t("studio.overlayBadge")
                    }
                  }

                  ToggleSwitch {
                    checked: isActive
                    interactive: true
                    onToggled: if (root.studioService) root.studioService.toggleAny(modelData)
                  }
                }

                PlainText {
                  width: parent.width
                  font.pixelSize: Style.font.caption
                  color: Commons.Color.muted
                  text: modelData.desc
                }

                Row {
                  visible: !hasBinary
                  width: parent.width
                  spacing: Style.spacing.xs

                  PlainText {
                    height: Style.space(22)
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: Style.font.caption
                    color: Commons.Color.warning
                    text: strings.t("studio.missingBinary").arg(modelData.bin)
                  }

                  Button {
                    height: Style.space(22)
                    fontSize: Style.font.caption
                    text: root.copiedId === modelData.id
                      ? strings.t("studio.copiedInstall")
                      : strings.t("studio.copyInstall")
                    onClicked: {
                      if (root.studioService) {
                        root.studioService.copyToClipboard(root.studioService.installCommandFor(modelData.pkg))
                        root.copiedId = modelData.id
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
