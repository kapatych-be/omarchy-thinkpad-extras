import QtQuick
import qs.Ui

BarWidget {
  id: root
  moduleName: "thinkpad.trackpoint"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "●"
    active: true
    tooltipText: "ThinkPad Settings · средняя кнопка"
    onPressed: function(button) {
      if (!root.bar) return
      if (button === Qt.MiddleButton) root.bar.run("omarchy-menu summon thinkpad")
      else if (button === Qt.RightButton) root.bar.run("xdg-terminal-exec")
      else if (!root.bar.shell || typeof root.bar.shell.toggle !== "function" || !root.bar.shell.toggle("omarchy.menu", JSON.stringify({ menu: "root" })))
        root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
    }
  }
}
