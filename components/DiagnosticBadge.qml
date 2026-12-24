import QtQuick
import qs.Commons as Commons
import qs.Ui

Rectangle {
  id: root
  property string label: "Info"
  property string severity: "info"
  property color foreground: Commons.Color.foreground
  implicitWidth: badgeText.implicitWidth + Commons.Style.space(12)
  implicitHeight: badgeText.implicitHeight + Commons.Style.space(4)
  radius: Commons.Style.cornerRadius
  color: severity === "error" ? Qt.alpha(Commons.Color.urgent, 0.18)
    : severity === "warning" ? Qt.alpha(Commons.Color.urgent, 0.18)
    : Qt.alpha(Commons.Color.accent, 0.16)
  border.width: 1
  border.color: severity === "error" ? Qt.alpha(Commons.Color.urgent, 0.55)
    : severity === "warning" ? Qt.alpha(Commons.Color.urgent, 0.55)
    : Qt.alpha(Commons.Color.accent, 0.45)

  Text {

    textFormat: Text.PlainText
    id: badgeText
    anchors.centerIn: parent
    text: root.label
    color: root.foreground
    font.family: Commons.Style.font.family
    font.pixelSize: Commons.Style.font.caption
    elide: Text.ElideRight
  }
}
