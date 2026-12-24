import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs.Commons as Commons
import qs.Ui
import "McpModel.js" as Model
import "components"

Panel {
  id: root
  moduleName: "io.github.ef-code.omarchy-mcp-manager"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  property color foreground: bar ? bar.barForeground : Commons.Color.foreground
  property color surface: Commons.Color.popups.background
  property int selectedAgentIndex: 0
  property int selectedSourceIndex: 0
  property int selectedServerIndex: 0
  property string query: ""
  property string filter: "all"
  property bool helpOpen: false
  property bool editorOpen: false
  property bool importOpen: false
  property bool compareOpen: false
  property bool historyOpen: false
  property bool diagnosticsOpen: false
  property bool conversionOpen: false
  property var editingServer: null
  property string pendingForgetSourceId: ""
  property string pendingAction: ""
  property string conversionTarget: "codex"
  property string pendingCopyTargetName: ""
  property bool keyboardReturnPending: false

  property var backend: Controller { id: backendObject }
  readonly property var agents: Model.agentsFrom(backend.data)
  readonly property var selectedAgent: agents.length > 0 && selectedAgentIndex >= 0 && selectedAgentIndex < agents.length ? agents[selectedAgentIndex] : null
  readonly property var sources: Model.sourcesFrom(selectedAgent)
  readonly property var selectedSource: sources.length > 0 && selectedSourceIndex >= 0 && selectedSourceIndex < sources.length ? sources[selectedSourceIndex] : null
  readonly property var servers: Model.serversFrom(selectedSource, query, filter)
  readonly property var selectedServer: servers.length > 0 && selectedServerIndex >= 0 && selectedServerIndex < servers.length ? servers[selectedServerIndex] : null
  readonly property string mode: Model.responsiveMode(!!(bar && bar.vertical), panel.screenW, panel.screenH, Commons.Style.fontScale)
  readonly property var conversionTargets: Model.writableAgentIds(agents, selectedAgent ? String(selectedAgent.id) : "")
  readonly property string conversionTargetName: Model.agentNameById(agents, conversionTarget)

  function chooseUsefulSource() {
    if (sources.length === 0) return
    if (selectedSource && selectedSource.servers && selectedSource.servers.length > 0) return
    for (var i = 0; i < sources.length; i++) {
      if (sources[i].servers && sources[i].servers.length > 0) {
        selectedSourceIndex = i
        selectedServerIndex = 0
        return
      }
    }
  }

  onSourcesChanged: {
    if (selectedSourceIndex >= sources.length) selectedSourceIndex = Math.max(0, sources.length - 1)
    if (selectedSource && (!selectedSource.servers || selectedSource.servers.length === 0)) {
      for (var i = 0; i < sources.length; i++) {
        if (sources[i].servers && sources[i].servers.length > 0) {
          selectedSourceIndex = i
          break
        }
      }
    }
  }

  Connections {
    target: backend
    function onDataChanged() { Qt.callLater(root.chooseUsefulSource) }
  }

  function open() {
    root.controller.show()
  }

  function close() { root.controller.hide() }
  function toggle() { root.opened ? root.close() : root.open() }
  function closeForPopoutSwitch() {
    popoutSwitchClosing = true
    close()
    Qt.callLater(function() { popoutSwitchClosing = false })
  }
  function refresh() { backend.refresh() }

  function closeUtilityViews() {
    helpOpen = false
    editorOpen = false
    importOpen = false
    compareOpen = false
    historyOpen = false
    diagnosticsOpen = false
    conversionOpen = false
    backend.conversionPreview = null
  }

  function revealUtilityView() {
    Qt.callLater(function() { panelFlick.contentY = 0 })
  }

  function showImport() {
    closeUtilityViews()
    importOpen = true
    revealUtilityView()
  }

  function showComparison() {
    closeUtilityViews()
    compareOpen = true
    backend.compare()
    revealUtilityView()
  }

  function showDiagnostics() {
    closeUtilityViews()
    diagnosticsOpen = true
    backend.run(["doctor"], "doctor")
    revealUtilityView()
  }

  function showHistory() {
    closeUtilityViews()
    historyOpen = true
    backend.loadHistory()
    revealUtilityView()
  }

  function showConversionPreview() {
    if (!selectedServer || !selectedSource || conversionTargets.length === 0) return
    closeUtilityViews()
    conversionOpen = true
    backend.convertPreview(String(selectedSource.sourceId), String(selectedServer.name), conversionTarget)
    revealUtilityView()
  }

  function prepareConversionCopy() {
    var preview = backend.conversionPreview
    var request = Model.conversionPlanRequest(preview)
    if (!request) {
      backend.statusWarning = true
      backend.statusMessage = "This conversion cannot be applied safely"
      return
    }
    pendingCopyTargetName = String(preview.targetName || "target")
    conversionOpen = false
    backend.conversionPreview = null
    pendingAction = "copy-server"
    backend.requestPlan(request)
    revealUtilityView()
  }

  function toggleHelp() {
    var opening = !helpOpen
    closeUtilityViews()
    helpOpen = opening
    if (opening) revealUtilityView()
  }

  function selectAgent(index) {
    if (agents.length === 0) return
    selectedAgentIndex = Model.wrapIndex(index, agents.length)
    selectedSourceIndex = 0
    selectedServerIndex = 0
  }

  function selectSource(index) {
    if (sources.length === 0) return
    selectedSourceIndex = Model.wrapIndex(index, sources.length)
    selectedServerIndex = 0
  }

  function selectServer(index) {
    selectedServerIndex = Model.clampedIndex(index, servers.length)
    keyCatcher.forceActiveFocus()
  }

  function moveCursor(dx, dy) {
    if (dx !== 0) {
      selectAgent(selectedAgentIndex + dx)
      return
    }
    if (sources.length > 0 && selectedServerIndex < 0) selectedServerIndex = 0
    if (servers.length > 0) selectedServerIndex = Model.nextIndex(selectedServerIndex, dy, servers.length)
    else if (sources.length > 0) selectedSourceIndex = Model.nextIndex(selectedSourceIndex, dy, sources.length)
  }

  function selectedRequest(action, payload) {
    if (!selectedSource || !selectedServer) return
    pendingAction = action
    backend.requestPlan({ sourceId: String(selectedSource.sourceId), action: action, serverName: String(selectedServer.name), payload: payload || {} })
  }

  function prepareToggle() {
    if (selectedServer && selectedSource && selectedSource.writable) selectedRequest("set-enabled", { enabled: !selectedServer.enabled })
    else backend.statusMessage = "This source is read-only"
  }

  function prepareRemove() {
    if (selectedServer && selectedSource && selectedSource.writable) selectedRequest("remove-server", {})
    else backend.statusMessage = "This source is read-only"
  }

  function prepareDuplicate() {
    if (!selectedServer || !selectedSource || !selectedSource.writable) {
      backend.statusMessage = "Choose a writable server before duplicating"
      return
    }
    var payload = Model.duplicatePayload(selectedServer)
    if (!payload) return
    pendingAction = "duplicate-server"
    backend.requestPlan({ sourceId: String(selectedSource.sourceId), action: "duplicate-server", serverName: String(selectedServer.name), payload: payload })
  }

  function prepareForgetImport() {
    if (!selectedSource || !selectedSource.imported) return
    pendingForgetSourceId = String(selectedSource.sourceId)
  }

  function cycleConversionTarget() {
    if (conversionTargets.length === 0) {
      backend.statusMessage = "No other writable target agent is available"
      return
    }
    var index = conversionTargets.indexOf(conversionTarget)
    conversionTarget = conversionTargets[Model.nextIndex(index < 0 ? 0 : index, 1, conversionTargets.length)]
  }

  function prepareAdd() {
    if (!selectedSource || !selectedSource.writable) {
      backend.statusMessage = "Choose a writable source before adding a server"
      return
    }
    closeUtilityViews()
    editingServer = null
    editorOpen = true
  }

  function prepareEdit() {
    if (!selectedServer || !selectedSource || !selectedSource.writable) {
      backend.statusMessage = "This server is read-only"
      return
    }
    closeUtilityViews()
    editingServer = selectedServer
    editorOpen = true
  }

  function editorSave(value) {
    editorOpen = false
    if (!selectedSource) return
    var action = editingServer ? "upsert-server" : "upsert-server"
    pendingAction = action
    backend.requestPlan({ sourceId: String(selectedSource.sourceId), action: action, serverName: editingServer ? String(editingServer.name) : String(value.name), payload: value })
  }

  function activate() {
    if (helpOpen) { helpOpen = false; return }
    if (backend.pendingPlan) return
    if (editorOpen) return
    if (selectedServer) prepareEdit()
    else prepareAdd()
  }

  function keyText(text) {
    var value = String(text || "").toLowerCase()
    if (value === "r") refresh()
    else if (value === "a") prepareAdd()
    else if (value === "e") prepareEdit()
    else if (value === "u") prepareDuplicate()
    else if (value === "s") prepareToggle()
    else if (value === "d" || value === "x") prepareRemove()
    else if (value === "i") showImport()
    else if (value === "c") showComparison()
    else if (value === "o") showDiagnostics()
    else if (value === "y") showHistory()
    else if (value === "[") selectSource(selectedSourceIndex - 1)
    else if (value === "]") selectSource(selectedSourceIndex + 1)
    else if (value === "t") cycleConversionTarget()
    else if (value === "p") showConversionPreview()
    else if (value === "?" || value === "h") toggleHelp()
    else if (value === "/") searchField.forceActiveFocus()
  }

  onOpenedChanged: {
    if (opened) {
      Qt.callLater(function() { keyCatcher.forceActiveFocus() })
      backend.recoverAndRefresh()
    } else {
      editorOpen = false
      importOpen = false
      compareOpen = false
      historyOpen = false
      diagnosticsOpen = false
      conversionOpen = false
      helpOpen = false
      backend.pendingPlan = null
      pendingForgetSourceId = ""
    }
  }

  onConversionTargetsChanged: {
    if (conversionTargets.length > 0 && conversionTargets.indexOf(conversionTarget) < 0)
      conversionTarget = conversionTargets[0]
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.hostWidget || root
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: fittedContentWidth(Commons.Style.space(670))
    contentHeight: fittedContentHeight(contentColumn.implicitHeight, Commons.Style.space(690))

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      blocked: searchField.activeFocus || editorOpen || importOpen || historyOpen || compareOpen || diagnosticsOpen || conversionOpen || !!backend.pendingPlan || pendingForgetSourceId !== ""
      onMoveRequested: function(dx, dy) { root.moveCursor(dx, dy) }
      onReturnRequested: root.keyboardReturnPending = true
      onActivateRequested: {
        if (root.keyboardReturnPending) {
          root.keyboardReturnPending = false
          root.activate()
        } else {
          root.prepareToggle()
        }
      }
      onDeleteRequested: root.prepareRemove()
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      onTextKey: function(text) { root.keyText(text) }

      Flickable {
        id: panelFlick
        anchors.fill: parent
        contentWidth: width
        contentHeight: contentColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick
        interactive: contentHeight > height
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        ColumnLayout {
          id: contentColumn
          width: panelFlick.width
          spacing: Commons.Style.space(10)

          RowLayout {
            Layout.fillWidth: true
            Text {
              textFormat: Text.PlainText
              text: "MCP MANAGER"
              color: root.foreground
              font.family: Commons.Style.font.family
              font.pixelSize: Commons.Style.font.title
              font.bold: true
            }
            Item { Layout.fillWidth: true }
            Button { text: Model.summary(backend.data); tooltipText: "Open static diagnostics"; focusable: true; onClicked: root.showDiagnostics() }
            Button { text: "?"; focusable: true; onClicked: root.toggleHelp() }
          }

          StatusBanner { Layout.fillWidth: true; message: backend.statusMessage; warning: backend.statusWarning; foreground: root.foreground }

          ConfirmSheet {
            visible: !!backend.pendingPlan
            preview: backend.pendingPlan ? backend.pendingPlan.preview : null
            title: root.pendingAction === "remove-server" ? "Remove server?" : root.pendingAction === "restore" ? "Restore this backup?" : root.pendingAction === "copy-server" ? "Copy server to " + root.pendingCopyTargetName + "?" : "Apply MCP change?"
            foreground: root.foreground
            onCancelled: { backend.pendingPlan = null; root.pendingCopyTargetName = "" }
            onConfirmed: backend.applyPending()
          }
          ConfirmSheet {
            visible: root.pendingForgetSourceId !== ""
            preview: ({ textDiff: [], warnings: ["This removes only MCP Manager's import registration. The imported file is not changed."] })
            title: "Forget this import?"
            foreground: root.foreground
            onCancelled: root.pendingForgetSourceId = ""
            onConfirmed: {
              var sourceId = root.pendingForgetSourceId
              root.pendingForgetSourceId = ""
              backend.forgetImport(sourceId)
            }
          }

          RowLayout {
            Layout.fillWidth: true
            TextField {
              id: searchField
              Layout.fillWidth: true
              placeholderText: "Search servers and diagnostics…"
              text: root.query
              onTextChanged: { root.query = text; root.selectedServerIndex = 0 }
              activeFocusOnTab: true
            }
            Button { text: root.filter === "all" ? "All" : root.filter; focusable: true; onClicked: root.filter = root.filter === "all" ? "enabled" : root.filter === "enabled" ? "issues" : root.filter === "issues" ? "disabled" : "all" }
          }

          Flow {
            id: globalTools
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(Commons.Style.space(38), childrenRect.height)
            Layout.minimumHeight: Commons.Style.space(38)
            spacing: Commons.Style.space(5)
            Button { text: "Import"; focusable: true; onClicked: root.showImport() }
            Button { text: "Compare"; focusable: true; onClicked: root.showComparison() }
            Button { text: "Doctor"; tooltipText: "Open static diagnostics"; focusable: true; onClicked: root.showDiagnostics() }
            Button { text: "History"; focusable: true; enabled: !!root.selectedSource; onClicked: root.showHistory() }
            Button { text: "Refresh"; focusable: true; onClicked: root.refresh() }
            Button { text: "Copy to: " + root.conversionTargetName; tooltipText: "Destination agent; click to choose the next available destination"; focusable: true; enabled: root.conversionTargets.length > 0; onClicked: root.cycleConversionTarget() }
            Button { text: "Preview copy"; focusable: true; enabled: !!root.selectedServer && !!root.selectedSource && root.conversionTargets.length > 0; onClicked: root.showConversionPreview() }
          }

          ImportSheet { visible: root.importOpen; foreground: root.foreground; onRegisterRequested: function(path, adapter, mode) { root.importOpen = false; backend.registerImport(path, adapter, mode) }; onCancelled: root.importOpen = false }
          ComparisonMatrix { visible: root.compareOpen; comparison: backend.comparison; foreground: root.foreground; onClosed: root.compareOpen = false }
          DiagnosticsSheet {
            visible: root.diagnosticsOpen
            scanData: backend.data
            foreground: root.foreground
            onClosed: root.diagnosticsOpen = false
            onIgnoreRequested: function(diagnosticId) { backend.ignoreDiagnostic(diagnosticId) }
            onClearAllRequested: backend.ignoreAllDiagnostics()
            onRestoreAllRequested: backend.restoreAllDiagnostics()
          }
          ConversionPreview {
            visible: root.conversionOpen && !!backend.conversionPreview
            preview: backend.conversionPreview
            foreground: root.foreground
            onClosed: { root.conversionOpen = false; backend.conversionPreview = null }
            onCopyRequested: root.prepareConversionCopy()
          }
          HistorySheet {
            visible: root.historyOpen
            entries: backend.historyEntries
            sourceId: root.selectedSource ? String(root.selectedSource.sourceId) : ""
            foreground: root.foreground
            onClosed: root.historyOpen = false
            onRestoreRequested: function(backupId, sourceId) {
              root.historyOpen = false
              root.pendingAction = "restore"
              backend.requestRestore(backupId, sourceId)
            }
          }

          SectionDivider { label: "AGENTS & SOURCES"; foreground: root.foreground }

          Loader {
            Layout.fillWidth: true
            active: root.helpOpen
            sourceComponent: Component {
              Rectangle {
                width: parent ? parent.width : 0
                implicitHeight: helpColumn.implicitHeight + Commons.Style.space(16)
                color: Qt.alpha(root.foreground, 0.06)
                radius: Commons.Style.cornerRadius
                ColumnLayout {
                  id: helpColumn
                  anchors.fill: parent
                  anchors.margins: Commons.Style.space(8)
                  Repeater {
                    model: Model.keyHelp()
                    RowLayout {
                      required property var modelData
                      Layout.fillWidth: true
                      Text { textFormat: Text.PlainText; text: modelData.key; color: Commons.Color.accent; font.family: "monospace"; font.pixelSize: Commons.Style.font.caption; Layout.preferredWidth: Commons.Style.space(90) }
                      Text { textFormat: Text.PlainText; text: modelData.label; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption }
                    }
                  }
                }
              }
            }
          }

          Loader {
            Layout.fillWidth: true
            sourceComponent: root.mode === "wide" ? wideNavigation : compactNavigation
          }

          Component {
            id: wideNavigation
            RowLayout {
              spacing: Commons.Style.space(10)
              AgentRail {
                Layout.preferredWidth: Commons.Style.space(180)
                Layout.minimumWidth: Commons.Style.space(150)
                Layout.maximumWidth: Commons.Style.space(190)
                Layout.alignment: Qt.AlignTop
                agents: root.agents
                selectedIndex: root.selectedAgentIndex
                foreground: root.foreground
                onSelected: function(index) { root.selectAgent(index) }
              }
              Rectangle {
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                Layout.minimumHeight: Commons.Style.space(140)
                color: Qt.alpha(root.foreground, 0.16)
              }
              ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignTop
                Text { textFormat: Text.PlainText; text: root.selectedAgent ? String(root.selectedAgent.name) : "No configured agents"; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.subtitle; font.bold: true }
                Text { textFormat: Text.PlainText; Layout.fillWidth: true; text: root.selectedAgent ? String(root.selectedAgent.notes || "") : "Discovery is allowlisted and local-only."; color: Qt.alpha(root.foreground, 0.7); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; wrapMode: Text.WordWrap }
                Text { textFormat: Text.PlainText; visible: root.sources.length > 0; text: "SOURCE " + (root.selectedSourceIndex + 1) + " OF " + root.sources.length; color: Qt.alpha(root.foreground, 0.7); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; font.bold: true }
                RowLayout {
                  Layout.fillWidth: true
                  visible: root.sources.length > 0
                  Button { text: "‹"; tooltipText: "Previous source ([)"; focusable: true; onClicked: root.selectSource(root.selectedSourceIndex - 1) }
                  SourceCard { Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: Commons.Style.space(420); source: root.selectedSource; selected: true; foreground: root.foreground; onChosen: root.selectSource(root.selectedSourceIndex) }
                  Button { text: "›"; tooltipText: "Next source (])"; focusable: true; onClicked: root.selectSource(root.selectedSourceIndex + 1) }
                }
                Text { textFormat: Text.PlainText; visible: root.sources.length === 0; text: "No known source exists yet."; color: Qt.alpha(root.foreground, 0.7); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption }
              }
            }
          }

          Component {
            id: compactNavigation
            ColumnLayout {
              Layout.fillWidth: true
              Text { textFormat: Text.PlainText; text: root.selectedAgent ? String(root.selectedAgent.name) : "No configured agents"; color: root.foreground; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.subtitle; font.bold: true }
              Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Commons.Style.space(56)
                contentWidth: compactAgents.implicitWidth
                contentHeight: height
                clip: true
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                Row {
                  id: compactAgents
                  spacing: Commons.Style.space(5)
                  Repeater {
                    model: root.agents
                    AgentCard {
                      required property var modelData
                      required property int index
                      width: Commons.Style.space(150)
                      height: Commons.Style.space(46)
                      agent: modelData
                      selected: index === root.selectedAgentIndex
                      foreground: root.foreground
                      onChosen: root.selectAgent(index)
                    }
                  }
                }
              }
              Text { textFormat: Text.PlainText; visible: root.sources.length > 0; text: "SOURCE " + (root.selectedSourceIndex + 1) + " OF " + root.sources.length; color: Qt.alpha(root.foreground, 0.7); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption; font.bold: true }
              RowLayout {
                Layout.fillWidth: true
                visible: root.sources.length > 0
                Button { text: "‹"; tooltipText: "Previous source ([)"; focusable: true; onClicked: root.selectSource(root.selectedSourceIndex - 1) }
                SourceCard { Layout.fillWidth: true; Layout.minimumWidth: 0; source: root.selectedSource; selected: true; foreground: root.foreground; onChosen: root.selectSource(root.selectedSourceIndex) }
                Button { text: "›"; tooltipText: "Next source (])"; focusable: true; onClicked: root.selectSource(root.selectedSourceIndex + 1) }
              }
              Text { textFormat: Text.PlainText; visible: root.sources.length === 0; text: "No known source exists yet."; color: Qt.alpha(root.foreground, 0.7); font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.caption }
            }
          }

          SectionDivider { label: "MCP SERVERS"; foreground: root.foreground }

          Flow {
            id: sourceActions
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(Commons.Style.space(38), childrenRect.height)
            Layout.minimumHeight: Commons.Style.space(38)
            spacing: Commons.Style.space(5)
            Button { text: "Add"; focusable: true; enabled: !!(root.selectedSource && root.selectedSource.writable); onClicked: root.prepareAdd() }
            Button { text: "Edit"; focusable: true; enabled: !!(root.selectedServer && root.selectedSource && root.selectedSource.writable); onClicked: root.prepareEdit() }
            Button { text: "Duplicate"; focusable: true; enabled: !!(root.selectedServer && root.selectedSource && root.selectedSource.writable); onClicked: root.prepareDuplicate() }
            Button { text: root.selectedServer && root.selectedServer.enabled ? "Disable" : "Enable"; focusable: true; enabled: !!(root.selectedServer && root.selectedSource && root.selectedSource.writable); onClicked: root.prepareToggle() }
            Button { text: "Remove"; focusable: true; enabled: !!(root.selectedServer && root.selectedSource && root.selectedSource.writable); onClicked: root.prepareRemove() }
            Button { text: "Forget import"; focusable: true; visible: !!(root.selectedSource && root.selectedSource.imported); onClicked: root.prepareForgetImport() }
          }

          ColumnLayout {
            Layout.fillWidth: true
            visible: !root.editorOpen && !root.importOpen
            Repeater {
              model: root.servers
              ServerRow { required property var modelData; required property int index; server: modelData; selected: index === root.selectedServerIndex; foreground: root.foreground; onChosen: root.selectServer(index) }
            }
            EmptyState { visible: root.servers.length === 0; title: root.selectedSource ? "No servers in this source" : "No source selected"; description: root.selectedSource ? "Add a server when this source is writable, or import an explicit JSON, JSONC, or Codex TOML file." : "Select an agent and source to inspect its MCP definitions."; foreground: root.foreground }
          }

          SectionDivider { visible: !!root.selectedServer && !root.editorOpen && !root.importOpen; label: "SELECTED SERVER"; foreground: root.foreground }
          ServerDetails { visible: !!root.selectedServer && !root.editorOpen && !root.importOpen; server: root.selectedServer; foreground: root.foreground }

          ServerEditor { visible: root.editorOpen; server: root.editingServer; sourceId: root.selectedSource ? String(root.selectedSource.sourceId) : ""; foreground: root.foreground; onSaveRequested: root.editorSave(value); onCancelled: root.editorOpen = false }

        }
      }
    }
  }
}
