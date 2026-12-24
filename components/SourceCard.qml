import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons
import qs.Ui

Button {
  id: root
  property var source: null
  property bool selected: false
  property color foreground: Commons.Color.foreground
  signal chosen()
  Layout.fillWidth: true
  Layout.minimumWidth: 0
  Layout.preferredHeight: Commons.Style.space(48)
  Layout.maximumHeight: Commons.Style.space(48)
  verticalPadding: Commons.Style.space(4)
  hasCursor: selected
  activeFocusOnTab: true
  text: root.source ? String(root.source.pathDisplay || "Source") + " · " + String(root.source.scope || "user") + " · " + String(root.source.status || "unknown") : "Source"
  tooltipText: text
  leftAlign: true
  clip: true
  onClicked: root.chosen()
}
