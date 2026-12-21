import QtQuick
import Quickshell
import Quickshell.Wayland
ShellRoot {
  Variants {
    model: Quickshell.screens
    PanelWindow {
      required property var modelData
      screen: modelData
      color: "#101113"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "thinkpad-pulse"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
      Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: Qt.quit()
        Logo { anchors.centerIn: parent; width: Math.min(780, parent.width * 0.65); height: width*19/81 }
        MouseArea {
          id: pad
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.BlankCursor
          onPressed: Qt.quit()
          onPositionChanged: if (!grace.running) Qt.quit()
        }
        Timer { id: grace; interval: 400; running: true }
      }
    }
  }
  Timer { interval: 120000; running: true; onTriggered: Qt.quit() }
}
