import QtQuick
import Quickshell
import Quickshell.Io
ShellRoot {
  id: app
  readonly property string home: Quickshell.env("HOME")
  readonly property string shot: Quickshell.env("TP_CAPTURE") || ""
  readonly property bool splash: Quickshell.env("TP_MODE") === "splash"
  property var data: ({})
  property bool light: false
  readonly property color ink: light ? "#181a1f" : "#e4e6e8"
  readonly property color muted: light ? "#515968" : "#a3abb5"
  readonly property color red: light ? "#c62828" : "#ef443d"
  readonly property color paper: light ? "#f4f4f2" : "#101113"
  FileView {
    path: app.home + "/.local/state/omarchy/current/theme.name"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: app.light = text().trim().endsWith("light")
  }
  Process {
    id: query
    running: !app.splash
    command: ["python3", Qt.resolvedUrl("stats.py").toString().replace("file://","")]
    stdout: StdioCollector {
      onStreamFinished: { try { app.data=JSON.parse(text) } catch(e) {} }
    }
  }
  Timer { interval: 3000; repeat: true; running: !app.splash; onTriggered: if (!query.running) query.running=true }
  component Label: Text {
    font.family: "BlexMono Nerd Font Mono"
    font.pixelSize: 15
    color: app.ink
    textFormat: Text.PlainText
  }
  FloatingWindow {
    id: win
    title: app.splash ? "Think · Boot preview" : "ThinkPad Dashboard"
    color: app.paper
    implicitWidth: app.splash ? 910 : 490
    implicitHeight: app.splash ? 510 : 550
    onVisibleChanged: if (!visible) Qt.quit()
    Rectangle {
      id: body
      color: app.paper
      anchors.fill: parent
      focus: true
      Keys.onEscapePressed: Qt.quit()
      Keys.onPressed: event => { if (event.key === Qt.Key_Q) Qt.quit() }
      Column {
        visible: !app.splash
        width: Math.min(510, parent.width-64)
        anchors.centerIn: parent
        spacing: 18
        Row {
          spacing: 6
          Label { text: "Think"; font.bold: true; font.pixelSize: 30; font.letterSpacing: -2 }
          Rectangle { color: app.red; width: 9; height: 9; radius: 5; y: 23 }
        }
        Label { text: app.data.model || "…"; color: app.muted; font.pixelSize: 16 }
        Rectangle { width: parent.width; height: 1; color: app.muted; opacity: .35 }
        Repeater {
          model: ["CPU", "RAM", "Температура", "Батарея", "Ёмкость", "Циклы", "Профиль"]
          delegate: Item {
            required property string modelData
            required property int index
            width: parent.width; height: 30
            readonly property var val: [app.data.cpu,app.data.ram,app.data.temp,app.data.charge,app.data.health,app.data.cycles,app.data.profile][index]
            readonly property bool gauge: index<5 && val!=null
            Label { text: parent.modelData; color: app.muted; anchors.verticalCenter: parent.verticalCenter }
            Row {
              visible: parent.gauge
              x: 120; anchors.verticalCenter: parent.verticalCenter; spacing: 3
              Repeater {
                model: 20
                Rectangle {
                  required property int index
                  width: Math.max(1,(body.width-320)/20); height: 12
                  color: index < Math.round(parent.parent.val/5) ? (parent.parent.index===2 && parent.parent.val>=85 ? app.red : app.ink) : app.muted
                  opacity: index < Math.round(parent.parent.val/5) ? 1 : .22
                }
              }
            }
            Label {
              anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
              text: parent.val==null ? "—" : parent.val + (parent.index===2 ? "°C" : parent.gauge ? "%" : "")
              color: parent.index===6 ? app.red : app.ink
            }
          }
        }
        Rectangle { width: parent.width; height: 1; color: app.muted; opacity: .35 }
        Label { text: "RAM  "+(app.data.memory || "…")+"    ·    "+({"Charging":"Зарядка","Discharging":"От батареи","Full":"Заряжено","Not charging":"От сети"}[app.data.status] || app.data.status || ""); color: app.muted; font.pixelSize: 13 }
      }
      Loader { anchors.fill: parent; active: app.splash; source: "Boot.qml"; property var paletteSource: app }
      Timer { running: app.shot!==""; interval: 1300; onTriggered: body.grabToImage(img=>{ img.saveToFile(app.shot); Qt.quit() }) }
    }
  }
}
