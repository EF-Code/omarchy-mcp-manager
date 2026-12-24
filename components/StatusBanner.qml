import QtQuick
import qs.Commons as Commons
import qs.Ui

Rectangle {
  id: root
  property string message: ""
  property bool warning: false
  property color foreground: Commons.Color.foreground
  visible: message !== ""
  implicitHeight: messageText.implicitHeight + Commons.Style.space(14)
  radius: Commons.Style.cornerRadius
  color: warning ? Qt.alpha(Commons.Color.urgent, 0.14) : Qt.alpha(Commons.Color.accent, 0.12)
  border.width: 1
  border.color: warning ? Qt.alpha(Commons.Color.urgent, 0.55) : Qt.alpha(Commons.Color.accent, 0.35)

  Text {

    textFormat: Text.PlainText
    id: messageText
    anchors.fill: parent
    anchors.margins: Commons.Style.space(7)
    text: root.message
    color: root.foreground
    font.family: Commons.Style.font.family
    font.pixelSize: Commons.Style.font.caption
    wrapMode: Text.WordWrap
    verticalAlignment: Text.AlignVCenter
  }
}
