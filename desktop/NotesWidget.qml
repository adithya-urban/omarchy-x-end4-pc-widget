import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../components"

WidgetCard {
  id: root
  required property var service

  width: Style.space(270)
  height: Style.space(180)

  Column {
    width: parent.width - parent.padding * 2
    height: parent.height - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.xs

    PlainText {
      text: "Desktop Notes"
      font.pixelSize: Style.font.subtitle
      font.bold: true
      color: Commons.Color.accent
    }

    Flickable {
      width: parent.width
      height: parent.height - Style.space(28)
      contentWidth: width
      contentHeight: noteEdit.paintedHeight + 8
      clip: true

      TextEdit {
        id: noteEdit
        width: parent.width
        height: Math.max(parent.height, paintedHeight)
        textFormat: TextEdit.PlainText
        wrapMode: TextEdit.Wrap
        color: Commons.Color.foreground
        selectionColor: Style.selectionFillFor(Commons.Color.foreground, Commons.Color.accent)
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        text: (service && service.settings && service.settings.notesText) ? String(service.settings.notesText) : ""
        onTextChanged: {
          if (service && activeFocus) {
            service.updateSetting("notesText", text)
          }
        }
      }
    }
  }
}
