import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

WidgetCard {
  id: root
  required property var service

  property int monthOffset: 0
  readonly property date today: new Date()
  readonly property date shownMonth: new Date(today.getFullYear(), today.getMonth() + monthOffset, 1)
  readonly property var dayCells: {
    var y = shownMonth.getFullYear()
    var m = shownMonth.getMonth()
    var firstDow = new Date(y, m, 1).getDay()
    var daysInMonth = new Date(y, m + 1, 0).getDate()
    var cells = []
    for (var i = 0; i < firstDow; i++) cells.push({ day: "", isToday: false })
    for (var d = 1; d <= daysInMonth; d++) {
      var isToday = (y === today.getFullYear() && m === today.getMonth() && d === today.getDate())
      cells.push({ day: String(d), isToday: isToday })
    }
    return cells
  }

  width: Style.space(250)
  height: col.implicitHeight + padding * 2

  Column {
    id: col
    width: parent.width - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.sm

    Row {
      width: parent.width
      spacing: Style.spacing.xs

      Button {
        width: Style.space(26)
        height: Style.space(26)
        text: "<"
        onClicked: root.monthOffset--
      }

      PlainText {
        width: parent.width - Style.space(64)
        height: Style.space(26)
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        font.bold: true
        color: Commons.Color.accent
        text: root.shownMonth.toLocaleDateString(Qt.locale(Commons.I18n.formatLocale), "MMMM yyyy")
      }

      Button {
        width: Style.space(26)
        height: Style.space(26)
        text: ">"
        onClicked: root.monthOffset++
      }
    }

    Grid {
      width: parent.width
      columns: 7
      rowSpacing: Style.space(4)
      columnSpacing: Style.space(2)

      Repeater {
        model: ["S", "M", "T", "W", "T", "F", "S"]
        delegate: PlainText {
          required property string modelData
          width: Math.floor(col.width / 7) - Style.space(2)
          horizontalAlignment: Text.AlignHCenter
          font.pixelSize: Style.font.caption
          color: Commons.Color.muted
          text: modelData
        }
      }

      Repeater {
        model: root.dayCells
        delegate: Rectangle {
          required property var modelData
          width: Math.floor(col.width / 7) - Style.space(2)
          height: Style.space(24)
          radius: Style.space(6)
          color: modelData.isToday ? Commons.Color.accent : "transparent"

          PlainText {
            anchors.centerIn: parent
            text: modelData.day
            font.pixelSize: Style.font.caption
            font.bold: modelData.isToday
            color: modelData.isToday ? Commons.Color.background : Commons.Color.foreground
          }
        }
      }
    }
  }
}
