import QtQuick
Item {
  id: logo
  property color color: "#ef332b"
  property color ink: "#e4e6e8"
  Row {
    anchors.centerIn: parent
    spacing: logo.height * 0.06
    Text {
      text: "Think"
      color: logo.ink
      font.family: "Noto Sans Mono"
      font.pixelSize: Math.round(logo.height * 0.68)
      font.bold: true
      font.letterSpacing: -logo.height * 0.055
    }
    Rectangle {
      width: logo.height * 0.13; height: width; radius: width/2
      color: logo.color
      anchors.bottom: parent.bottom
      anchors.bottomMargin: logo.height*0.21
      SequentialAnimation on opacity {
        loops: Animation.Infinite
        NumberAnimation { from: 1; to: 0.4; duration: 1300; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 1300; easing.type: Easing.InOutSine }
      }
    }
  }
}
