import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons as Commons
import qs.Ui
import "../denon.bar/panels" as Kit

// About reads this machine's details when opened and releases the panel
// when closed. Settings reuses the same components and local data source.
//
//   omarchy-shell denon.about open      show the card
//   omarchy-shell denon.about close
//   omarchy-shell denon.about toggle
//   omarchy-shell denon.about details   the facts as plain text (what Copy copies)
//   omarchy-shell denon.about state     JSON: open, loaded, update state (tests)
//   omarchy-shell denon.about dryRun on|off   Copy / Update log instead of acting (tests)
//
// Esc or a click outside closes it. The same facts are the Settings page
// denon.settings/pages/about.qml (Machine > About).
Item {
  id: root
  property var shell: null
  property bool dryRun: false

  function show() { loader.active = true; return "ok" }
  function hide() { loader.active = false; return "ok" }

  IpcHandler {
    target: "denon.about"
    function open(): string { return root.show() }
    function close(): string { return root.hide() }
    function toggle(): string {
      if (loader.active) { root.hide(); return "hidden" }
      root.show()
      return "shown"
    }
    function details(): string {
      var d = loader.item ? loader.item.aboutData : null
      return d && d.loaded ? d.details : "not open"
    }
    function state(): string {
      var d = loader.item ? loader.item.aboutData : null
      return JSON.stringify({ open: loader.active, loaded: !!(d && d.loaded), update: d ? d.updateState : "",
                              lastAction: d ? d.lastAction : "", dryRun: root.dryRun })
    }
    function dryRun(on: string): string { root.dryRun = on === "on"; return root.dryRun ? "dry run on" : "dry run off" }
    function check(): string {
      if (!loader.item) return "not open"
      loader.item.aboutData.checkUpdates()
      return "checking"
    }
  }

  LazyLoader {
    id: loader
    active: false

    OverlayWindow {
      id: win
      shown: true
      WlrLayershell.namespace: "denon-about"
      property alias aboutData: facts

      AboutData { id: facts; dryRun: root.dryRun }

      Rectangle { anchors.fill: parent; color: Commons.Color.menu.scrim }
      MouseArea { anchors.fill: parent; onClicked: root.hide() }

      FocusScope {
        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: root.hide()

        RectangularShadow {
          anchors.fill: card
          radius: card.radius
          offset.y: 12
          blur: 34
          color: Kit.SgTheme.light ? "#2e1f2d4c" : "#99000000"
        }
        Rectangle {
          id: card
          width: 480
          height: body.height + 28 + 24
          x: Math.round((parent.width - width) / 2)
          y: Math.round((parent.height - height) / 2)
          radius: Kit.SgTheme.radiusDialog
          color: Kit.SgTheme.pane
          border.width: 1
          border.color: Kit.SgTheme.paneBorder
          Kit.SolidEdge { force: true; edgeColor: "transparent"; rimColor: Kit.SgTheme.paneTop }
          MouseArea { anchors.fill: parent }

          Column {
            id: body
            x: 24
            y: 28
            width: parent.width - 48
            spacing: 22

            Item {
              width: parent.width
              height: titleCol.height
              Column {
                id: titleCol
                width: parent.width - status.width - 14
                spacing: 2
                Text {
                  text: "Omarchy"
                  color: Kit.SgTheme.text
                  font.family: Kit.SgTheme.font
                  font.pixelSize: 26
                  font.weight: Kit.SgTheme.pebble ? Font.Light : Font.DemiBold
                  font.letterSpacing: -0.52
                  height: 30
                  verticalAlignment: Text.AlignVCenter
                }
                Text {
                  width: parent.width
                  text: facts.loaded ? facts.version : " "
                  textFormat: Text.PlainText
                  elide: Text.ElideRight
                  color: Kit.SgTheme.faint
                  font.family: Kit.SgTheme.mono
                  font.pixelSize: 12
                  height: 16
                  verticalAlignment: Text.AlignVCenter
                }
              }
              AboutStatus {
                id: status
                about: facts
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
              }
            }

            AboutRows {
              width: parent.width
              rows: facts.rows
            }

            AboutActions {
              about: facts
              anchors.right: parent.right
            }
          }
        }
      }
    }
  }
}
