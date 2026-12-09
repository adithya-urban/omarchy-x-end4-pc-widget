import QtQuick
import qs.Commons
import qs.Commons as Commons

Item {
  id: root

  required property var service
  required property string widgetId
  required property int screenWidth
  required property int screenHeight
  default property alias content: inner.data

  readonly property bool locked: service ? service.widgetsLocked : true
  readonly property var savedPos: service ? service.positionFor(widgetId) : ({ x: 40, y: 40 })

  function clampX(val) {
    var maxX = Math.max(8, screenWidth - width - 8)
    return Math.round(Math.max(8, Math.min(maxX, val)))
  }

  function clampY(val) {
    var maxY = Math.max(8, screenHeight - height - 8)
    return Math.round(Math.max(8, Math.min(maxY, val)))
  }

  x: clampX(savedPos.x)
  y: clampY(savedPos.y)
  width: inner.childrenRect.width
  height: inner.childrenRect.height

  scale: (!locked && dragArea.pressed) ? 1.03 : 1.0
  Behavior on scale {
    NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic }
  }

  Item {
    id: inner
    width: childrenRect.width
    height: childrenRect.height
  }

  Rectangle {
    anchors.fill: parent
    radius: Style.cornerRadius > 0 ? Style.cornerRadius : Style.space(12)
    color: "transparent"
    border.width: (!root.locked && dragArea.containsMouse) ? 2 : 0
    border.color: Commons.Color.accent
    z: 99
  }

  MouseArea {
    id: dragArea
    anchors.fill: parent
    enabled: !root.locked
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    cursorShape: enabled ? (pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor) : Qt.ArrowCursor
    propagateComposedEvents: true

    property real startMouseX: 0
    property real startMouseY: 0
    property real startItemX: 0
    property real startItemY: 0
    property bool moved: false

    onPressed: function(mouse) {
      var globalPt = mapToItem(root.parent, mouse.x, mouse.y)
      startMouseX = globalPt.x
      startMouseY = globalPt.y
      startItemX = root.x
      startItemY = root.y
      moved = false
      mouse.accepted = true
    }

    onPositionChanged: function(mouse) {
      if (!pressed) return
      var globalPt = mapToItem(root.parent, mouse.x, mouse.y)
      var dx = globalPt.x - startMouseX
      var dy = globalPt.y - startMouseY
      if (Math.abs(dx) > 4 || Math.abs(dy) > 4) moved = true
      if (moved) {
        root.x = root.clampX(startItemX + dx)
        root.y = root.clampY(startItemY + dy)
      }
    }

    onReleased: {
      if (moved && root.service) {
        root.service.setPosition(root.widgetId, root.x, root.y)
      }
    }
  }
}
