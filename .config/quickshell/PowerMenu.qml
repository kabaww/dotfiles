import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Full-screen power menu. Keys: L lock, E logout, S suspend, H hibernate,
// R reboot, P shutdown; arrows + Enter; Esc / click outside closes.
// Logout, reboot and shutdown need a second press to confirm.
PanelWindow {
	id: win

	visible: false
	color: Qt.rgba(0, 0.02, 0.035, 0.80)
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
	WlrLayershell.namespace: "qs-power"
	anchors { top: true; bottom: true; left: true; right: true }

	property int selected: 0
	property int armed: -1   // index awaiting confirmation, or -1

	readonly property var actions: [
		{ icon: Theme.lock,      label: "Lock",      hint: "L", key: Qt.Key_L, danger: false, cmd: "pidof hyprlock || hyprlock" },
		{ icon: Theme.logout,    label: "Logout",    hint: "E", key: Qt.Key_E, danger: true, cmd: "hyprctl dispatch 'hl.dsp.exit()'" },
		{ icon: Theme.sleep,     label: "Suspend",   hint: "S", key: Qt.Key_S, danger: false, cmd: "systemctl suspend" },
		{ icon: Theme.hibernate, label: "Hibernate", hint: "H", key: Qt.Key_H, danger: false, cmd: "systemctl hibernate" },
		{ icon: Theme.restart,   label: "Reboot",    hint: "R", key: Qt.Key_R, danger: true,  cmd: "systemctl reboot" },
		{ icon: Theme.power,     label: "Shutdown",  hint: "P", key: Qt.Key_P, danger: true,  cmd: "systemctl poweroff" }
	]

	function pickScreen() {
		const m = Hyprland.focusedMonitor
		return Quickshell.screens.find(s => m && s.name === m.name) ?? Quickshell.screens[0]
	}
	function open() { selected = 0; armed = -1; win.screen = pickScreen(); win.visible = true; keys.forceActiveFocus() }
	function close() { win.visible = false; armed = -1 }
	function toggle() { win.visible ? close() : open() }

	function run(i) {
		const a = actions[i]
		if (a.danger && armed !== i) { armed = i; selected = i; return }
		close()
		Quickshell.execDetached(["sh", "-c", a.cmd])
	}

	Component.onCompleted: win.screen = pickScreen()

	// Click on the backdrop closes the menu.
	MouseArea { anchors.fill: parent; onClicked: win.close() }

	Item {
		id: keys
		anchors.fill: parent
		focus: true
		Keys.onPressed: event => {
			if (event.key === Qt.Key_Escape) { win.close(); event.accepted = true; return }
			if (event.key === Qt.Key_Left) { win.selected = (win.selected + win.actions.length - 1) % win.actions.length; win.armed = -1; event.accepted = true; return }
			if (event.key === Qt.Key_Right) { win.selected = (win.selected + 1) % win.actions.length; win.armed = -1; event.accepted = true; return }
			if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) { win.run(win.selected); event.accepted = true; return }
			for (let i = 0; i < win.actions.length; i++)
				if (event.key === win.actions[i].key) { win.selected = i; win.run(i); event.accepted = true; return }
		}
	}

	RowLayout {
		anchors.centerIn: parent
		spacing: 18

		Repeater {
			model: win.actions
			delegate: Rectangle {
				id: tile
				required property var modelData
				required property int index
				readonly property bool sel: win.selected === index
				readonly property bool armedNow: win.armed === index

				implicitWidth: 128
				implicitHeight: 150
				radius: 16
				color: armedNow ? Qt.rgba(1, 0.4, 0.6, 0.25) : (sel ? Theme.panelHover : Theme.panel)
				border.width: sel ? 2 : 1
				border.color: sel ? (modelData.danger ? Theme.crit : Theme.accent) : Theme.border

				ColumnLayout {
					anchors.centerIn: parent
					spacing: 10
					Text {
						text: tile.modelData.icon
						font.family: Theme.iconFont; font.pixelSize: 44
						color: tile.armedNow || (tile.sel && tile.modelData.danger) ? Theme.crit : (tile.sel ? Theme.accent : Theme.text)
						Layout.alignment: Qt.AlignHCenter
					}
					Text {
						text: tile.armedNow ? "Confirm?" : tile.modelData.label
						font.family: Theme.font; font.pixelSize: 15; font.bold: true
						color: tile.armedNow ? Theme.crit : Theme.text
						Layout.alignment: Qt.AlignHCenter
					}
					Text {
						text: tile.modelData.hint
						font.family: Theme.font; font.pixelSize: 11
						color: Theme.dim
						Layout.alignment: Qt.AlignHCenter
					}
				}

				MouseArea {
					anchors.fill: parent
					hoverEnabled: true
					onEntered: { win.selected = tile.index; if (win.armed !== tile.index) win.armed = -1 }
					onClicked: win.run(tile.index)
				}
			}
		}
	}
}
