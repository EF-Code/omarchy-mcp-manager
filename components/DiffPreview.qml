import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Commons as Commons

ColumnLayout {
  id: root
  property var preview: null
  property color foreground: Commons.Color.foreground
  spacing: Commons.Style.space(5)
  Text { textFormat: Text.PlainText; text: "REDACTED PREVIEW"; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; font.bold: true }
  TextArea {
    Layout.fillWidth: true
    Layout.preferredHeight: Commons.Style.space(150)
    readOnly: true
    text: root.preview && Array.isArray(root.preview.textDiff) ? root.preview.textDiff.join("\n") : "No textual changes"
    color: root.foreground
    font.family: "monospace"
    font.pixelSize: Commons.Style.font.caption
    wrapMode: TextEdit.NoWrap
    background: Rectangle { color: Qt.alpha(root.foreground, 0.06); radius: Commons.Style.cornerRadius }
  }
  Repeater {
    model: root.preview && Array.isArray(root.preview.warnings) ? root.preview.warnings : []
    Text {
      textFormat: Text.PlainText
      required property string modelData
      Layout.fillWidth: true
      text: "• " + modelData
      color: Qt.alpha(root.foreground, 0.82)
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.caption
      wrapMode: Text.WordWrap
    }
  }
  Text { textFormat: Text.PlainText; Layout.fillWidth: true; text: "Secret values are not included in this preview."; color: Qt.alpha(root.foreground, 0.7); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; wrapMode: Text.WordWrap }
}
