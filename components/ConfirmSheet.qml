import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons
import qs.Ui

Rectangle {
  id: root
  property var preview: null
  property string title: "Confirm change"
  property color foreground: Commons.Color.foreground
  signal confirmed()
  signal cancelled()
  Layout.fillWidth: true
  implicitHeight: sheet.implicitHeight + Commons.Style.space(18)
  color: Qt.alpha(Commons.Color.accent, 0.10)
  radius: Commons.Style.cornerRadius
  border.width: 1
  border.color: Qt.alpha(Commons.Color.accent, 0.45)

  ColumnLayout {
    id: sheet
    anchors.fill: parent
    anchors.margins: Commons.Style.space(9)
    spacing: Commons.Style.space(8)
    Text { textFormat: Text.PlainText; text: root.title; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.body; font.bold: true }
    DiffPreview { Layout.fillWidth: true; preview: root.preview; foreground: root.foreground }
    RowLayout {
      Layout.fillWidth: true
      Item { Layout.fillWidth: true }
      Button { text: "Cancel"; focusable: true; onClicked: root.cancelled() }
      Button { text: "Apply"; focusable: true; onClicked: root.confirmed() }
    }
  }
}
