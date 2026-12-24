import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons

RowLayout {
  id: root
  property string label: ""
  property color foreground: Commons.Color.foreground
  Layout.fillWidth: true
  Layout.topMargin: Commons.Style.space(5)
  Layout.bottomMargin: Commons.Style.space(2)
  spacing: Commons.Style.space(8)

  Rectangle {
    Layout.fillWidth: true
    Layout.preferredHeight: 1
    color: Qt.alpha(root.foreground, 0.16)
  }

  Text {

    textFormat: Text.PlainText
    visible: root.label !== ""
    text: root.label
    color: Qt.alpha(root.foreground, 0.62)
    font.family: Commons.Style.font.family
    font.pixelSize: Commons.Style.font.caption
    font.bold: true
    font.letterSpacing: 0.7
  }

  Rectangle {
    Layout.fillWidth: true
    Layout.preferredHeight: 1
    color: Qt.alpha(root.foreground, 0.16)
  }
}
