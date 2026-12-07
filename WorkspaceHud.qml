pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "WorkspaceModel.js" as Policy

PanelWindow {
  id: hud

  required property var hostWidget

  readonly property string barPosition: hostWidget.bar && hostWidget.bar.position ? hostWidget.bar.position : "top"
  readonly property bool vertical: barPosition === "left" || barPosition === "right"
  readonly property var workspaces: hostWidget.hudWorkspaces
  readonly property var barConfig: hostWidget.bar && hostWidget.bar.shell && hostWidget.bar.shell.barConfig
    ? hostWidget.bar.shell.barConfig : ({})
  readonly property string barLook: {
    var look = barConfig.background
    if (look === "opaque" || look === "glassy" || look === "none") return look
    if (barConfig.transparent === true || (hostWidget.bar && hostWidget.bar.transparent)) return "none"
    return "opaque"
  }
  readonly property bool barTransparent: barLook === "none" || !!(hostWidget.bar && hostWidget.bar.transparent)
  readonly property bool barGlassy: !barTransparent && barLook === "glassy"
  readonly property color baseBackground: hostWidget.bar ? hostWidget.bar.background : Commons.Color.bar.background
  readonly property color glassBackground: Qt.rgba(baseBackground.r, baseBackground.g, baseBackground.b, Math.min(baseBackground.a, 0.35))
  readonly property color pillBackground: barTransparent ? "transparent" : (barGlassy ? glassBackground : baseBackground)
  readonly property string fontFamily: hostWidget.bar && hostWidget.bar.fontFamily ? hostWidget.bar.fontFamily : Style.font.family
  readonly property real fontSize: Style.font.body
  readonly property color foreground: hostWidget.bar ? hostWidget.bar.barForeground : Commons.Color.bar.text
  readonly property int edgeGap: Style.spacing.xs
  readonly property int stripThickness: Math.max(hostWidget.barSize, (vertical ? pill.implicitWidth : pill.implicitHeight) + edgeGap * 2)

  color: "transparent"
  surfaceFormat.opaque: false
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "omarchy-bar"
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  anchors {
    top: hud.barPosition === "top" || hud.vertical
    bottom: hud.barPosition === "bottom" || hud.vertical
    left: hud.barPosition === "left" || !hud.vertical
    right: hud.barPosition === "right" || !hud.vertical
  }

  implicitWidth: hud.vertical ? hud.stripThickness : 0
  implicitHeight: hud.vertical ? 0 : hud.stripThickness

  Rectangle {
    id: pill
    anchors.horizontalCenter: hud.vertical ? undefined : parent.horizontalCenter
    anchors.verticalCenter: hud.vertical ? parent.verticalCenter : undefined
    anchors.top: hud.barPosition === "top" ? parent.top : undefined
    anchors.bottom: hud.barPosition === "bottom" ? parent.bottom : undefined
    anchors.left: hud.barPosition === "left" ? parent.left : undefined
    anchors.right: hud.barPosition === "right" ? parent.right : undefined
    anchors.topMargin: hud.barPosition === "top" ? hud.edgeGap : 0
    anchors.bottomMargin: hud.barPosition === "bottom" ? hud.edgeGap : 0
    anchors.leftMargin: hud.barPosition === "left" ? hud.edgeGap : 0
    anchors.rightMargin: hud.barPosition === "right" ? hud.edgeGap : 0

    readonly property real padX: hud.vertical ? Style.spacing.xs : Style.spacing.xl
    readonly property real padY: hud.vertical ? Style.spacing.xl : Style.spacing.xs

    implicitWidth: list.implicitWidth + padX * 2
    implicitHeight: list.implicitHeight + padY * 2
    width: implicitWidth
    height: implicitHeight
    radius: Math.round(Math.min(width, height) * 0.25)
    color: hud.pillBackground

    GridLayout {
      id: list
      anchors.centerIn: parent
      columns: hud.vertical ? 1 : Math.max(1, hud.workspaces.length)
      columnSpacing: hud.vertical ? 0 : Style.spacing.lg
      rowSpacing: hud.vertical ? Style.spacing.md : 0

      Repeater {
        model: hud.workspaces
        Item {
          id: entry
          required property var modelData

          readonly property bool viewed: Policy.isViewed(modelData, hud.hostWidget.activeWorkspaceId, hud.hostWidget.activeSpecial)
          readonly property string label: hud.hostWidget.workspaceLabel(modelData)
          readonly property string glyph: hud.hostWidget.workspaceIcon(modelData)
          readonly property real indicatorOpacity: viewed ? 1 : 0.4

          opacity: indicatorOpacity
          Behavior on opacity {
            NumberAnimation {
              duration: Style.duration(120)
              easing.type: Easing.OutCubic
            }
          }

          implicitWidth: glyph !== "" ? Style.bar.iconCanvas
            : Math.max(Style.space(12), Math.min(labelText.implicitWidth, Style.space(hud.vertical ? 24 : 90)))
          implicitHeight: Math.max(labelText.implicitHeight, Style.bar.iconCanvas)
          Layout.minimumWidth: implicitWidth
          Layout.preferredWidth: implicitWidth
          Layout.maximumWidth: implicitWidth
          Layout.alignment: Qt.AlignCenter

          Text {
            id: labelText
            anchors.fill: parent
            visible: entry.glyph === "" && entry.label !== ""
            textFormat: Text.PlainText
            text: entry.label
            color: hud.foreground
            font.family: hud.fontFamily
            font.pixelSize: hud.fontSize
            font.bold: entry.viewed
            renderType: Text.NativeRendering
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
          }

          OpticalGlyph {
            visible: entry.glyph !== ""
            width: Style.bar.iconCanvas
            height: Style.bar.iconCanvas
            anchors.centerIn: parent
            text: entry.glyph
            fontFamily: hud.fontFamily
            fontSize: hud.fontSize
            paintedSize: Style.bar.iconSize
            color: hud.foreground
          }
        }
      }
    }
  }
}
