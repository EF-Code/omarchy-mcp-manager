import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons
import qs.Ui
import "../McpModel.js" as Model

Rectangle {
  id: root
  property var scanData: null
  property color foreground: Commons.Color.foreground
  readonly property var entries: Model.diagnosticEntries(scanData)
  readonly property int ignoredCount: Number(scanData && scanData.stats ? scanData.stats.ignoredDiagnostics || 0 : 0)
  signal closed()
  signal ignoreRequested(string diagnosticId)
  signal clearAllRequested()
  signal restoreAllRequested()
  Layout.fillWidth: true
  implicitHeight: content.implicitHeight + Commons.Style.space(18)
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
      Text {
        textFormat: Text.PlainText
        text: "STATIC DIAGNOSTICS · " + root.entries.length
        color: root.foreground
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.body
        font.bold: true
      }
      Item { Layout.fillWidth: true }
      Button { visible: root.entries.length > 0; text: "Clear all"; tooltipText: "Ignore all current diagnostics"; focusable: true; onClicked: root.clearAllRequested() }
      Button { visible: root.ignoredCount > 0; text: "Restore ignored"; focusable: true; onClicked: root.restoreAllRequested() }
      Button { text: "×"; tooltipText: "Close diagnostics"; focusable: true; onClicked: root.closed() }
    }

    Text {

      textFormat: Text.PlainText
      Layout.fillWidth: true
      text: "Configuration findings only. MCP Manager has not started a server or tested connectivity. Ignored findings are stored only as opaque IDs and can be restored."
      color: Qt.alpha(root.foreground, 0.72)
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.caption
      wrapMode: Text.WordWrap
    }

    Text {

      textFormat: Text.PlainText
      visible: root.entries.length === 0
      text: root.ignoredCount > 0 ? "No active diagnostics. " + root.ignoredCount + " ignored finding" + (root.ignoredCount === 1 ? " can" : "s can") + " be restored." : "No static diagnostics were found."
      color: Qt.alpha(root.foreground, 0.72)
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.caption
    }

    Repeater {
      model: root.entries
      ColumnLayout {
        id: diagnosticEntry
        required property var modelData
        required property int index
        Layout.fillWidth: true
        spacing: Commons.Style.space(4)

        Text {

          textFormat: Text.PlainText
          visible: diagnosticEntry.index === 0 || root.entries[diagnosticEntry.index - 1].severity !== diagnosticEntry.modelData.severity
          text: String(diagnosticEntry.modelData.severity || "info").toUpperCase()
          color: Qt.alpha(root.foreground, 0.62)
          font.family: Commons.Style.font.family
          font.pixelSize: Commons.Style.font.caption
          font.bold: true
          font.letterSpacing: 0.7
          Layout.topMargin: Commons.Style.space(4)
        }

        Rectangle {
          Layout.fillWidth: true
          implicitHeight: cardContent.implicitHeight + Commons.Style.space(14)
          color: Qt.alpha(root.foreground, 0.035)
          radius: Commons.Style.cornerRadius
          border.width: 1
          border.color: Qt.alpha(root.foreground, 0.14)

          ColumnLayout {
            id: cardContent
            anchors.fill: parent
            anchors.margins: Commons.Style.space(7)
            spacing: Commons.Style.space(3)
            RowLayout {
              Layout.fillWidth: true
              DiagnosticBadge { label: String(diagnosticEntry.modelData.severity || "info"); severity: String(diagnosticEntry.modelData.severity || "info"); foreground: root.foreground }
              Text { textFormat: Text.PlainText; Layout.fillWidth: true; text: String(diagnosticEntry.modelData.label || "Diagnostic"); color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.body; font.bold: true; wrapMode: Text.WordWrap }
              Button { text: "Ignore"; tooltipText: "Hide this finding until ignored diagnostics are restored"; focusable: true; onClicked: root.ignoreRequested(String(diagnosticEntry.modelData.diagnosticId || "")) }
            }
            Text {
              textFormat: Text.PlainText
              Layout.fillWidth: true
              text: String(diagnosticEntry.modelData.agentName || "General")
                + (diagnosticEntry.modelData.sourceName ? " · " + String(diagnosticEntry.modelData.sourceName) : "")
                + (diagnosticEntry.modelData.serverName ? " · " + String(diagnosticEntry.modelData.serverName) : "")
              color: Qt.alpha(root.foreground, 0.68)
              font.family: "monospace"
              font.pixelSize: Commons.Style.font.caption
              elide: Text.ElideMiddle
            }
            Text { textFormat: Text.PlainText; Layout.fillWidth: true; text: String(diagnosticEntry.modelData.guidance || ""); color: Qt.alpha(root.foreground, 0.76); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; wrapMode: Text.WordWrap }
          }
        }
      }
    }
  }
}
