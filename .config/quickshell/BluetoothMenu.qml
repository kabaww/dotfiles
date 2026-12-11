import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Bluetooth

// Bluetooth popup: adapter power + paired devices (connect/disconnect, battery).
// Scan lists nearby unpaired devices; click one to pair, trust and connect.
// PIN/passkey prompts (rare; most headsets/gamepads are "just works") are answered by blueman-applet's agent.
PanelWindow {
	id: win

	property double closedAt: 0
	readonly property var adapter: Bluetooth.defaultAdapter

	visible: false
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
	WlrLayershell.namespace: "qs-bluetooth"

	anchors { top: true; right: true }
	margins { top: 46; right: 179 }
	implicitWidth: 360
	implicitHeight: card.implicitHeight

	function pickScreen() {
		const m = Hyprland.focusedMonitor
		return Quickshell.screens.find(s => m && s.name === m.name) ?? Quickshell.screens[0]
	}
	function show() { win.screen = pickScreen(); win.visible = true }
	function hide() { win.visible = false }
	function toggle() {
		if (win.visible) hide()
		else if (Date.now() - closedAt > 300) show()
	}
	onVisibleChanged: if (!visible) { closedAt = Date.now(); if (adapter && adapter.discovering) adapter.discovering = false }
	Component.onCompleted: win.screen = pickScreen()

	HyprlandFocusGrab { windows: [win]; active: win.visible; onCleared: win.hide() }

	function pairedCount() {
		let c = 0
		if (adapter) for (const d of adapter.devices.values) if (d.paired) c++
		return c
	}

	// Unpaired devices that advertise a real name (skips anonymous address-only noise).
	function isNearby(d) { return !d.paired && d.name && d.name !== d.address && d.name.length > 0 }
	function nearbyCount() {
		let c = 0
		if (adapter) for (const d of adapter.devices.values) if (isNearby(d)) c++
		return c
	}

	Rectangle {
		id: card
		width: parent.width
		implicitHeight: col.implicitHeight + 28
		radius: 12
		color: Theme.bg
		border.color: Theme.border
		border.width: 1
		focus: true
		Keys.onEscapePressed: win.hide()

		ColumnLayout {
			id: col
			anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
			spacing: 8

			RowLayout {
				Layout.fillWidth: true
				Text {
					text: "BLUETOOTH"
					font.family: Theme.font; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2
					color: Theme.dim
					Layout.fillWidth: true
				}
				Rectangle {
					visible: win.adapter !== null && win.adapter.enabled
					implicitWidth: scanLabel.implicitWidth + 20; implicitHeight: 22; radius: 11
					color: win.adapter && win.adapter.discovering ? Theme.accent : (scanMa.containsMouse ? Theme.panelHover : Theme.panel)
					Text {
						id: scanLabel
						anchors.centerIn: parent
						text: win.adapter && win.adapter.discovering ? "Scanning…" : "Scan"
						font.family: Theme.font; font.pixelSize: 11; font.bold: true
						color: win.adapter && win.adapter.discovering ? "#001f30" : Theme.text
					}
					MouseArea {
						id: scanMa
						anchors.fill: parent
						hoverEnabled: true
						onClicked: win.adapter.discovering = !win.adapter.discovering
					}
				}
				// power switch
				Rectangle {
					visible: win.adapter !== null
					width: 38; height: 20; radius: 10
					color: win.adapter && win.adapter.enabled ? Theme.accent : Theme.track
					Rectangle {
						width: 16; height: 16; radius: 8; y: 2
						x: win.adapter && win.adapter.enabled ? 20 : 2
						color: "#ffffff"
						Behavior on x { NumberAnimation { duration: 120 } }
					}
					MouseArea {
						anchors.fill: parent
						onClicked: if (win.adapter) win.adapter.enabled = !win.adapter.enabled
					}
				}
			}

			Text {
				visible: win.adapter === null
				text: "No Bluetooth adapter"
				font.family: Theme.font; font.pixelSize: 12; color: Theme.dim
			}
			Text {
				visible: win.adapter !== null && !win.adapter.enabled
				text: "Bluetooth is off"
				font.family: Theme.font; font.pixelSize: 12; color: Theme.dim
			}
			Text {
				visible: win.adapter !== null && win.adapter.enabled && win.pairedCount() === 0
				text: "No paired devices"
				font.family: Theme.font; font.pixelSize: 12; color: Theme.dim
			}

			Repeater {
				model: win.adapter && win.adapter.enabled ? win.adapter.devices : null
				delegate: Rectangle {
					id: row
					required property var modelData
					visible: modelData.paired
					Layout.fillWidth: true
					Layout.preferredHeight: visible ? 44 : 0
					radius: 8
					color: ma.containsMouse ? Theme.panelHover : (modelData.connected ? Theme.panel : "transparent")

					RowLayout {
						anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
						spacing: 10
						Rectangle {
							width: 8; height: 8; radius: 4
							color: row.modelData.connected ? Theme.accent : "transparent"
							border.color: row.modelData.connected ? Theme.accent : Theme.dim
							border.width: 1
						}
						ColumnLayout {
							Layout.fillWidth: true
							spacing: 0
							Text {
								text: row.modelData.name || row.modelData.address
								font.family: Theme.font; font.pixelSize: 13; font.bold: row.modelData.connected
								color: Theme.text; elide: Text.ElideRight; Layout.fillWidth: true
							}
							Text {
								text: row.modelData.pairing ? "Pairing…"
									: row.modelData.connected ? "Connected" : "Click to connect"
								font.family: Theme.font; font.pixelSize: 10; color: Theme.dim
							}
						}
						Text {
							visible: row.modelData.batteryAvailable
							text: Math.round(row.modelData.battery * 100) + "%"
							font.family: Theme.font; font.pixelSize: 12
							color: row.modelData.battery < 0.2 ? Theme.crit : Theme.dim
						}
					}
					MouseArea {
						id: ma
						anchors.fill: parent
						hoverEnabled: true
						onClicked: row.modelData.connected ? row.modelData.disconnect() : row.modelData.connect()
					}
				}
			}

			// ---- nearby (unpaired) devices, shown while scanning ----
			Text {
				visible: win.adapter !== null && win.adapter.enabled && (win.adapter.discovering || win.nearbyCount() > 0)
				text: "NEARBY"
				font.family: Theme.font; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2
				color: Theme.dim; Layout.topMargin: 6
			}
			Text {
				visible: win.adapter !== null && win.adapter.discovering && win.nearbyCount() === 0
				text: "Looking for devices… put yours in pairing mode"
				font.family: Theme.font; font.pixelSize: 12; color: Theme.dim
			}
			Repeater {
				model: win.adapter && win.adapter.enabled ? win.adapter.devices : null
				delegate: Rectangle {
					id: nrow
					required property var modelData
					property bool wantConnect: false
					visible: win.isNearby(modelData)
					Layout.fillWidth: true
					Layout.preferredHeight: visible ? 44 : 0
					radius: 8
					color: nma.containsMouse ? Theme.panelHover : "transparent"

					// After a successful pair, connect right away.
					Connections {
						target: nrow.modelData
						function onPairedChanged() {
							if (nrow.modelData.paired && nrow.wantConnect) {
								nrow.wantConnect = false
								nrow.modelData.trusted = true
								nrow.modelData.connect()
							}
						}
					}

					RowLayout {
						anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
						spacing: 10
						Text {
							text: "+"
							font.family: Theme.font; font.pixelSize: 16; color: Theme.accent
						}
						ColumnLayout {
							Layout.fillWidth: true
							spacing: 0
							Text {
								text: nrow.modelData.name || nrow.modelData.address
								font.family: Theme.font; font.pixelSize: 13; color: Theme.text
								elide: Text.ElideRight; Layout.fillWidth: true
							}
							Text {
								text: nrow.modelData.pairing ? "Pairing… (click to cancel)" : "Click to pair"
								font.family: Theme.font; font.pixelSize: 10; color: Theme.dim
							}
						}
					}
					MouseArea {
						id: nma
						anchors.fill: parent
						hoverEnabled: true
						onClicked: {
							if (nrow.modelData.pairing) { nrow.wantConnect = false; nrow.modelData.cancelPair() }
							else { nrow.wantConnect = true; nrow.modelData.pair() }
						}
					}
				}
			}
		}
	}
}
