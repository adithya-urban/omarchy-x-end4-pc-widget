import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../components"

FloatingToolWindow {
  id: win
  overlayId: "overlayNotes"
  title: "Scratchpad"
  cardWidth: Style.space(340)
  cardHeight: Style.space(260)

  Flickable {
    anchors.fill: parent
    contentWidth: width
    contentHeight: padEdit.paintedHeight + 12
    clip: true

    TextEdit {
      id: padEdit
      width: parent.width
      height: Math.max(parent.height, paintedHeight)
      textFormat: TextEdit.PlainText
      wrapMode: TextEdit.Wrap
      color: Commons.Color.foreground
      selectionColor: Style.selectionFillFor(Commons.Color.foreground, Commons.Color.accent)
      font.family: Style.font.family
      font.pixelSize: Style.font.body
      text: (win.service && win.service.settings && win.service.settings.overlayNotesText)
        ? String(win.service.settings.overlayNotesText)
        : ""
      onTextChanged: {
        if (win.service && activeFocus) {
          win.service.updateSetting("overlayNotesText", text)
        }
      }
    }
  }
}
