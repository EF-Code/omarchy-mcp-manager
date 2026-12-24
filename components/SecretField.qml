import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons
import qs.Ui

ColumnLayout {
  id: root
  property string label: "Secret"
  property string state: "set"
  property color foreground: Commons.Color.foreground
  spacing: Commons.Style.space(2)
  Text { textFormat: Text.PlainText; text: root.label; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption }
  Text {
    textFormat: Text.PlainText
    text: root.state === "environment-reference" ? "Environment reference (value hidden)" : root.state === "set" ? "Set (value hidden)" : "Not set"
    color: Qt.alpha(root.foreground, 0.72)
    font.family: Commons.Style.font.family
    font.pixelSize: Commons.Style.font.caption
  }
}
