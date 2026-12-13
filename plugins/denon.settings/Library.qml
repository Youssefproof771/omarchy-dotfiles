import QtQuick
import Quickshell.Io
import "../denon.bar/panels" as Kit

// Both libraries are on-device. Only choosing a tile runs a theme command.
Column {
  id: library
  property var host: null
  required property string kind
  readonly property bool backgrounds: kind === "wallpaper"
  readonly property int columns: backgrounds ? 4 : 3
  property var catalog: []
  property string issue: ""
  readonly property var tiles: {
    var q = filter.text.toLowerCase().trim()
    return q ? catalog.filter(function(t) { return t.name.toLowerCase().indexOf(q) !== -1 }) : catalog
  }
  spacing: 20

  Process {
    id: scan
    running: true
    command: ["/usr/bin/python3", decodeURIComponent(Qt.resolvedUrl("tools/library.py").toString().replace(/^file:\/\//, "")), library.kind]
    stdout: StdioCollector {
      onStreamFinished: {
        try { library.catalog = JSON.parse(text) }
        catch (e) { library.issue = "Could not read the local library." }
      }
    }
    stderr: StdioCollector {}
  }

  Process {
    id: applyChoice
    stdout: StdioCollector {}
    stderr: StdioCollector {}
    onExited: (code) => {
      if (code !== 0) library.issue = "Could not apply the selection."
      scan.running = true
    }
  }

  PageHeader {
    title: library.backgrounds ? "Wallpaper" : "Theme"
    subtitle: library.backgrounds ? "Choose a background for the current theme." : "Choose a palette from your installed themes."
  }

  Row {
    width: parent.width
    spacing: 12
    Kit.SgSearchField {
      id: filter
      small: true
      width: parent.width - refresh.width - parent.spacing
      count: library.tiles.length
      placeholderText: library.backgrounds ? "Find a background" : "Find a theme"
    }
    Kit.SgButton {
      id: refresh
      icon: "refresh"
      text: "Refresh"
      small: true
      enabled: !scan.running && !applyChoice.running
      onClicked: { library.issue = ""; scan.running = true }
    }
  }

  Text {
    width: parent.width
    visible: text !== ""
    text: library.issue || (applyChoice.running ? "Applying…" : scan.running ? "Loading…"
          : library.tiles.length ? "" : filter.text.trim() ? "No matches."
          : library.backgrounds ? "No local backgrounds for this theme." : "No installed themes found.")
    font.family: Kit.SgTheme.font
    font.pixelSize: 13
    color: library.issue ? Kit.SgTheme.error : Kit.SgTheme.muted
  }

  Grid {
    width: parent.width
    columns: library.columns
    spacing: 10
    Repeater {
      model: library.tiles
      Kit.SgChoiceCard {
        id: tile
        required property var modelData
        width: Math.floor((library.width - 10 * (library.columns - 1)) / library.columns)
        checked: modelData.current
        text: modelData.name
        previewHeight: Math.round((width - 20) * 0.61)
        enabled: !applyChoice.running && !scan.running
        onClicked: {
          if (checked) return
          library.issue = ""
          applyChoice.command = [library.backgrounds ? "omarchy-theme-bg-set" : "omarchy-theme-set", modelData.value]
          applyChoice.running = true
        }
        Rectangle {
          anchors.fill: parent
          radius: Kit.SgTheme.radiusSmall
          color: library.backgrounds ? Kit.SgTheme.tile : tile.modelData.background
          clip: true
          Image {
            anchors.fill: parent
            source: library.backgrounds && !tile.modelData.video ? tile.modelData.url : ""
            sourceSize.width: 320
            sourceSize.height: 200
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
          }
          Kit.SgIcon {
            visible: library.backgrounds && tile.modelData.video
            anchors.centerIn: parent
            name: "play"
            size: 20
            color: Kit.SgTheme.muted
          }
          Column {
            visible: !library.backgrounds
            anchors.fill: parent
            anchors.margins: 15
            spacing: 8
            Rectangle { width: parent.width * 0.53; height: 5; radius: 2.5; color: tile.modelData.accent || "transparent" }
            Rectangle { width: parent.width * 0.82; height: 4; radius: 2; color: tile.modelData.foreground || "transparent"; opacity: 0.7 }
            Rectangle { width: parent.width * 0.66; height: 4; radius: 2; color: tile.modelData.foreground || "transparent"; opacity: 0.4 }
            Row {
              spacing: 7
              topPadding: 5
              Repeater {
                model: tile.modelData.chips || []
                Rectangle {
                  required property string modelData
                  width: 12; height: width; radius: 6
                  color: modelData
                }
              }
            }
          }
        }
      }
    }
  }
}
