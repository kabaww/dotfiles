import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

// Clipboard history popup (CopyQ backend). Click an item: it becomes the
// current clipboard and the popup closes; press Ctrl+V yourself.
PanelWindow {
	id: win

	property double closedAt: 0
	property var items: []

	visible: false
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
	WlrLayershell.namespace: "qs-clipboard"

	anchors { top: true; right: true }
	margins { top: 46; right: 177 }
	implicitWidth: 420
	implicitHeight: card.implicitHeight

	function pickScreen() {
		const m = Hyprland.focusedMonitor
		return Quickshell.screens.find(s => m && s.name === m.name) ?? Quickshell.screens[0]
	}
	function show() { win.screen = pickScreen(); loader.running = true; win.visible = true }
	function hide() { win.visible = false }
	function toggle() {
		if (win.visible) hide()
		else if (Date.now() - closedAt > 300) show()
	}
	onVisibleChanged: if (!visible) closedAt = Date.now()
	Component.onCompleted: win.screen = pickScreen()

	// Select by row AND text: if something was copied while the popup was open,
	// the rows have shifted and clip-select.sh finds the item by its text instead.
	function pick(item) {
		hide()
		Quickshell.execDetached([Quickshell.env("HOME") + "/.config/quickshell/scripts/clip-select.sh", String(item.i), item.t])
	}

	HyprlandFocusGrab { windows: [win]; active: win.visible; onCleared: win.hide() }

	Process {
		id: loader
		command: [Quickshell.env("HOME") + "/.config/quickshell/scripts/clip-list.sh"]
		stdout: StdioCollector {
			onStreamFinished: {
				try { win.items = JSON.parse(text) } catch (e) { win.items = [] }
			}
		}
	}

	Rectangle {
		id: card
		width: parent.width
		implicitHeight: Math.min(col.implicitHeight + 28, 520)
		radius: 12
		color: Theme.bg
		border.color: Theme.border
		border.width: 1
		focus: true
		Keys.onEscapePressed: win.hide()

		ColumnLayout {
			id: col
			anchors { fill: parent; margins: 14 }
			spacing: 8

			Text {
				text: "CLIPBOARD"
				font.family: Theme.font; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2
				color: Theme.dim
			}
			Text {
				visible: win.items.length === 0
				text: "Clipboard history is empty"
				font.family: Theme.font; font.pixelSize: 12; color: Theme.dim
			}
			ListView {
				id: list
				Layout.fillWidth: true
				Layout.preferredHeight: Math.min(contentHeight, 470)
				visible: win.items.length > 0
				clip: true
				spacing: 4
				model: win.items
				boundsBehavior: Flickable.StopAtBounds
				delegate: Rectangle {
					id: row
					required property var modelData
					width: list.width
					height: Math.min(txt.implicitHeight + 16, 64)
					radius: 8
					color: ma.containsMouse ? Theme.panelHover : Theme.panel
					Text {
						id: txt
						anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 10 }
						text: row.modelData.t.replace(/\s+/g, " ").trim()
						textFormat: Text.PlainText // clipboard text may look like HTML: never render it
						font.family: Theme.font; font.pixelSize: 12; color: Theme.text
						elide: Text.ElideRight
						maximumLineCount: 2
						wrapMode: Text.Wrap
					}
					MouseArea {
						id: ma
						anchors.fill: parent
						hoverEnabled: true
						onClicked: win.pick(row.modelData)
					}
				}
			}
		}
	}
}
