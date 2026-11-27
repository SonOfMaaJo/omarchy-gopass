import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "sonofmaajo.gopass"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  property var entries: []
  readonly property string script: Qt.resolvedUrl("gp.sh").toString().replace("file://", "")
  readonly property var matches: {
    const q = nameField.text.trim().toLowerCase()
    return q ? entries.filter(e => e.toLowerCase().includes(q)).slice(0, 6) : []
  }

  function close() { popupOpen = false }
  function act(cmd) {
    const name = nameField.text.trim()
    if (!name || action.running) return
    action.environment = { GP_SECRET: cmd === "add" ? secretField.text : "" }
    action.command = [root.script, cmd, name]
    action.running = true
    secretField.text = ""
    nameField.text = ""
    close()
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: list
    command: ["gopass", "ls", "--flat"]
    stdout: StdioCollector { onStreamFinished: root.entries = text.split("\n").filter(l => l.length > 0) }
  }
  Process { id: action }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰌾"
    tooltipText: strings.t("tooltip")
    onPressed: function(mouseButton) {
      root.popupOpen = !root.popupOpen
      if (root.popupOpen) list.running = true
    }
  }

  KeyboardPanel {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    focusTarget: nameField
    contentWidth: popup.fittedContentWidth(Style.space(300))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(6)

      TextField {
        id: nameField
        width: parent.width
        placeholderText: strings.t("name")
        onAccepted: root.act("get")
        Keys.onEscapePressed: root.close()
      }

      Repeater {
        model: root.matches
        Button {
          required property string modelData
          width: column.width
          leftAlign: true
          text: modelData
          onClicked: { nameField.text = modelData; root.act("get") }
        }
      }

      Row {
        spacing: Style.space(6)
        Button { bordered: true; text: strings.t("copy"); onClicked: root.act("get") }
        Button { bordered: true; text: strings.t("gen"); onClicked: root.act("gen") }
      }

      Row {
        spacing: Style.space(6)
        TextField {
          id: secretField
          width: column.width - addButton.width - Style.space(6)
          password: true
          placeholderText: strings.t("secret")
          onAccepted: root.act("add")
        }
        Button { id: addButton; bordered: true; text: strings.t("add"); onClicked: root.act("add") }
      }
    }
  }
}
