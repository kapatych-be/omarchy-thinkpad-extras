import QtQuick
import qs.Ui
BarWidget {
  moduleName: "thinkpad.separator"
  implicitWidth: vertical ? 12 : 4
  implicitHeight: vertical ? 4 : barSize
  Rectangle {
    anchors.centerIn: parent
    width: parent.vertical ? 12 : 1
    height: parent.vertical ? 1 : 12
    color: parent.bar ? parent.bar.barForeground : "#888888"
    opacity: 0.3
  }
}
