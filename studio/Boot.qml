import QtQuick
Item {
  id: boot
  property var palette: parent.paletteSource
  Logo {
    id: logo
    anchors.centerIn: parent
    width: Math.min(810, parent.width - 80)
    height: width * 19 / 81
    color: boot.palette.red
    ink: boot.palette.ink
  }
  Rectangle {
    width: 280; height: 2; color: boot.palette.muted
    anchors.top: logo.bottom
    anchors.topMargin: 30
    anchors.horizontalCenter: parent.horizontalCenter
    Rectangle {
      height: parent.height; color: boot.palette.red
      NumberAnimation on width { from: 0; to: 280; duration: 3500; loops: Animation.Infinite; easing.type: Easing.OutCubic }
    }
  }
}
