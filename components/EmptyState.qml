import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons

ColumnLayout {
  id: root
  property string title: "Nothing here"
  property string description: ""
  property color foreground: Commons.Color.foreground
  Layout.fillWidth: true
  Layout.fillHeight: true
  spacing: Commons.Style.space(8)
  Text { textFormat: Text.PlainText; text: root.title; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.subtitle; font.bold: true }
  Text { textFormat: Text.PlainText; Layout.fillWidth: true; text: root.description; color: Qt.alpha(root.foreground, 0.7); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; wrapMode: Text.WordWrap }
}
