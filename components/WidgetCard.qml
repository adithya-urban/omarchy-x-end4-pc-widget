import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BorderSurface {
  id: root

  property bool elevated: true
  property real surfaceOpacity: 0.88

  radius: Style.cornerRadius > 0 ? Style.cornerRadius : Style.space(12)
  color: Qt.rgba(
    Commons.Color.background.r,
    Commons.Color.background.g,
    Commons.Color.background.b,
    surfaceOpacity
  )
  borderSpec: Border.surfaceSpec(
    "panel",
    "border",
    Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.18),
    Math.max(1, Style.space(1))
  )
  padding: Style.spacing.panelPadding
}
