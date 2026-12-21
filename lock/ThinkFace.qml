import QtQuick
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.UPower
import qs.Commons as C
import "KeyboardLayoutModel.js" as Keyboard

Item {
  id: face
  property real shift: 0
  readonly property real axis: 0.5 + shift / Math.max(1, width)
  property date now: new Date()
  property string layout: ""
  property string keyboard: ""
  readonly property var battery: UPower.displayDevice
  readonly property int percent: battery && battery.isPresent ? Math.round(battery.percentage * 100) : -1
  readonly property real unit: Math.min(1, height / 680, width / 470)
  readonly property color ink: C.Color.foreground
  readonly property color red: C.Color.accent

  Timer {
    running: face.visible
    repeat: true
    interval: 1000
    onTriggered: face.now = new Date()
  }
  Component.onCompleted: refresh.restart()
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "activelayout") {
        var name = Keyboard.eventKeyboardName(event)
        if (name) face.keyboard = name
        refresh.restart()
      } else if (event.name === "configreloaded" || event.name === "monitoradded") refresh.restart()
    }
  }
  Timer {
    id: refresh
    interval: 60
    onTriggered: {
      if (devices.running) restart()
      else devices.running = true
    }
  }
  Process {
    id: devices
    command: ["hyprctl","-j","devices"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          var list = JSON.parse(text).keyboards.filter(k => Keyboard.isTypedKeyboard(k.name))
          var kb = Keyboard.selectKeyboard(list, face.keyboard)
          var label = kb ? kb.active_keymap : ""
          face.layout = Keyboard.shortLabel(label, {"English (US)":"en","English (UK)":"en","Russian":"ru","Belarusian":"be"})
        } catch (e) { face.layout = "" }
      }
    }
  }

  Rectangle {
    anchors.fill: parent
    color: C.Color.background
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: C.Util.alpha(C.Color.background, 0.23) }
      GradientStop { position: face.axis - 0.11; color: C.Util.alpha(C.Color.background, 0.82) }
      GradientStop { position: face.axis; color: C.Util.alpha(C.Color.background, 0.94) }
      GradientStop { position: face.axis + 0.11; color: C.Util.alpha(C.Color.background, 0.82) }
      GradientStop { position: 1; color: C.Util.alpha(C.Color.background, 0.23) }
    }
  }
  component Label: Text {
    font.family: C.Style.font.family
    color: face.ink
    textFormat: Text.PlainText
    font.pixelSize: 16
  }
  Column {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.horizontalCenterOffset: face.shift
    anchors.bottom: parent.verticalCenter
    anchors.bottomMargin: 8 * face.unit
    spacing: 0
    scale: face.unit
    transformOrigin: Item.Bottom
    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      font.pixelSize: 84
      font.weight: Font.Medium
      font.letterSpacing: -4
      text: Qt.formatTime(face.now,"HH:mm")
    }
    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      text: {
        var date = face.now.toLocaleDateString(Qt.locale(C.I18n.formatLocale), "dddd, d MMMM")
        return date.charAt(0).toUpperCase()+date.slice(1)
      }
    }
    Item { width: 1; height: 38 }
    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: 5
      Label { text: "Think"; font.bold: true; font.pixelSize: 23; font.letterSpacing: -1 }
      Rectangle { width: 7; height: width; radius: width/2; color: face.red; anchors.bottom: parent.bottom; anchors.bottomMargin: 6 }
    }
  }
  Row {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.horizontalCenterOffset: face.shift
    anchors.top: parent.verticalCenter
    anchors.topMargin: 112 * face.unit + 14
    spacing: 16
    Label { text: face.layout; visible: text.length > 0; font.bold: true }
    Rectangle { width: 1; height: 14; anchors.verticalCenter: parent.verticalCenter; color: face.ink; opacity: 0.4; visible: face.layout !== "" && face.percent >= 0 }
    Row {
      visible: face.percent >= 0
      spacing: 7
      Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 23; height: 12; radius: 2; color: "transparent"; border.color: face.ink
        Rectangle { x: 2; y: 2; height: 8; width: Math.max(0, Math.round(19*face.percent/100)); color: face.percent <= 15 ? face.red : face.ink }
        Rectangle { x: 23; y: 4; width: 2; height: 4; color: face.ink }
      }
      Label { text: face.percent + "%" }
    }
  }
}
