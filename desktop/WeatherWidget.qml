import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

WidgetCard {
  id: root
  required property var service

  width: Style.space(260)
  height: col.implicitHeight + padding * 2

  Column {
    id: col
    width: parent.width - parent.padding * 2
    anchors.centerIn: parent
    spacing: Style.spacing.xs

    Row {
      width: parent.width
      PlainText {
        width: parent.width - Style.space(32)
        text: service.weatherCity
        font.pixelSize: Style.font.subtitle
        font.bold: true
        color: Commons.Color.accent
      }
      Button {
        width: Style.space(28)
        height: Style.space(24)
        text: "\u{F0450}"
        tooltipText: "Refresh"
        onClicked: service.refreshWeather()
      }
    }

    PlainText {
      text: service.weatherTempC
      font.pixelSize: Math.round(Style.font.display * 1.4)
      font.bold: true
    }

    PlainText {
      width: parent.width
      text: service.weatherDesc
      color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.85)
    }

    PlainText {
      width: parent.width
      font.pixelSize: Style.font.caption
      color: Commons.Color.muted
      text: "Feels " + service.weatherFeelsC + " · Humidity " + service.weatherHumidity + " · Wind " + service.weatherWind
    }
  }
}
