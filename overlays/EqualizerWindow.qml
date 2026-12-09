import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

FloatingToolWindow {
  id: win
  overlayId: "equalizer"
  title: "Equalizer (EasyEffects)"
  cardWidth: Style.space(330)
  cardHeight: Style.space(260)

  readonly property bool hasEq: win.service.binaryAvailable("easyeffects")

  Column {
    anchors.fill: parent
    spacing: Style.spacing.sm

    Column {
      visible: !win.hasEq
      width: parent.width
      spacing: Style.spacing.sm

      PlainText {
        width: parent.width
        wrapMode: Text.WordWrap
        color: Commons.Color.warning
        text: "easyeffects is not installed yet."
      }
      PlainText {
        width: parent.width
        font.pixelSize: Style.font.caption
        color: Commons.Color.muted
        text: win.service.installCommandFor("easyeffects")
      }
      Button {
        text: "Copy install command"
        onClicked: win.service.copyToClipboard(win.service.installCommandFor("easyeffects"))
      }
    }

    Column {
      visible: win.hasEq
      width: parent.width
      height: parent.height
      spacing: Style.spacing.sm

      Row {
        width: parent.width
        spacing: Style.spacing.xs
        Button {
          text: "Refresh Presets"
          onClicked: win.service.refreshEasyEffectsPresets()
        }
        Button {
          text: "Open EasyEffects"
          onClicked: Quickshell.execDetached(["easyeffects"])
        }
      }

      PlainText {
        visible: win.service.eqStatus.length > 0
        text: win.service.eqStatus
        font.pixelSize: Style.font.caption
        color: Commons.Color.accent
      }

      ListView {
        width: parent.width
        height: parent.height - Style.space(66)
        model: win.service.eqPresets
        clip: true
        spacing: Style.spacing.xs

        delegate: Button {
          required property string modelData
          width: parent ? parent.width : Style.space(290)
          text: modelData
          onClicked: win.service.applyEasyEffectsPreset(modelData)
        }
      }
    }
  }
}
