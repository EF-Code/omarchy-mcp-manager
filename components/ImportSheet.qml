import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons
import qs.Ui

Rectangle {
  id: root
  property color foreground: Commons.Color.foreground
  signal registerRequested(string path, string adapter, string mode)
  signal cancelled()
  implicitHeight: content.implicitHeight + Commons.Style.space(18)
  Layout.fillWidth: true
  color: Qt.alpha(root.foreground, 0.06)
  radius: Commons.Style.cornerRadius
  border.width: 1
  border.color: Qt.alpha(Commons.Color.accent, 0.35)
  ColumnLayout {
    id: content
    anchors.fill: parent
    anchors.margins: Commons.Style.space(9)
    spacing: Commons.Style.space(7)
    RowLayout {
      Layout.fillWidth: true
      Text { textFormat: Text.PlainText; text: "IMPORT CONFIG"; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.body; font.bold: true }
      Item { Layout.fillWidth: true }
      Button { text: "×"; tooltipText: "Close import"; focusable: true; onClicked: root.cancelled() }
    }
    TextField { id: pathField; Layout.fillWidth: true; placeholderText: "Absolute JSON, JSONC, or Codex TOML path" }
    Text { textFormat: Text.PlainText; Layout.fillWidth: true; text: "Read-only is the default. Manage in place authorizes only this exact file."; color: Qt.alpha(root.foreground, 0.7); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; wrapMode: Text.WordWrap }
    RowLayout {
      Layout.fillWidth: true
      Item { Layout.fillWidth: true }
      Button { text: "Cancel"; onClicked: root.cancelled() }
      Button { text: "Register read-only"; onClicked: root.registerRequested(String(pathField.text), "generic", "read") }
      Button { text: "Manage in place"; onClicked: root.registerRequested(String(pathField.text), "generic", "manage") }
    }
  }
}
