import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons
import qs.Ui

Rectangle {
  id: root
  property var preview: null
  property color foreground: Commons.Color.foreground
  signal closed()
  signal copyRequested()
  Layout.fillWidth: true
  implicitHeight: body.implicitHeight + Commons.Style.space(16)
  color: Qt.alpha(root.preview && root.preview.lossy ? Commons.Color.urgent : Commons.Color.accent, 0.10)
  radius: Commons.Style.cornerRadius
  border.width: 1
  border.color: Qt.alpha(root.preview && root.preview.lossy ? Commons.Color.urgent : Commons.Color.accent, 0.45)
  ColumnLayout {
    id: body
    anchors.fill: parent
    anchors.margins: Commons.Style.space(8)
    spacing: Commons.Style.space(5)
    RowLayout {
      Layout.fillWidth: true
      Text { textFormat: Text.PlainText; text: "CONVERSION PREVIEW"; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; font.bold: true }
      Item { Layout.fillWidth: true }
      Button { text: "Close"; onClicked: root.closed() }
    }
    Text {
      textFormat: Text.PlainText
      Layout.fillWidth: true
      text: root.preview ? String(root.preview.targetName || "Target") + " · " + (root.preview.lossy ? "lossy warnings" : "representable") : ""
      color: root.foreground
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.body
    }
    Text {
      textFormat: Text.PlainText
      Layout.fillWidth: true
      visible: !!(root.preview && root.preview.targetSourceDisplay)
      text: root.preview ? "Destination: " + String(root.preview.targetSourceDisplay) + " · " + String(root.preview.targetScope || "source") : ""
      color: Qt.alpha(root.foreground, 0.72)
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.caption
      wrapMode: Text.WordWrap
    }
    Text {
      textFormat: Text.PlainText
      Layout.fillWidth: true
      text: root.preview && root.preview.payload ? JSON.stringify(root.preview.payload, null, 2) : ""
      color: Qt.alpha(root.foreground, 0.78)
      font.family: "monospace"
      font.pixelSize: Commons.Style.font.caption
      wrapMode: Text.Wrap
    }
    Repeater {
      model: root.preview && Array.isArray(root.preview.warnings) ? root.preview.warnings : []
      Text {
        textFormat: Text.PlainText
        required property string modelData
        Layout.fillWidth: true
        text: "• " + modelData
        color: Commons.Color.urgent
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.caption
        wrapMode: Text.WordWrap
      }
    }
    Text {
      textFormat: Text.PlainText
      Layout.fillWidth: true
      text: "No embedded secret values are copied."
      color: Qt.alpha(root.foreground, 0.7)
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.caption
    }
    Text {
      textFormat: Text.PlainText
      Layout.fillWidth: true
      visible: !!(root.preview && root.preview.canApply)
      text: "A redacted destination diff and final Apply confirmation follow."
      color: Qt.alpha(root.foreground, 0.7)
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.caption
      wrapMode: Text.WordWrap
    }
    RowLayout {
      Layout.fillWidth: true
      Item { Layout.fillWidth: true }
      Button {
        text: root.preview && root.preview.canApply ? "Copy to " + String(root.preview.targetName || "target") : "Copy unavailable"
        enabled: !!(root.preview && root.preview.canApply)
        focusable: true
        onClicked: root.copyRequested()
      }
    }
  }
}
