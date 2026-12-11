import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

// Volume mixer popup: master volume + output switcher + per-app volume.
PanelWindow {
	id: win

	property double closedAt: 0

	visible: false
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
	WlrLayershell.namespace: "qs-mixer"

	anchors { top: true; right: true }
	margins { top: 46; right: 150 }
	implicitWidth: 400
	implicitHeight: card.implicitHeight

	// ---- open / close -------------------------------------------------
	function pickScreen() {
		const m = Hyprland.focusedMonitor
		return Quickshell.screens.find(s => m && s.name === m.name) ?? Quickshell.screens[0]
	}
	function show() { win.screen = pickScreen(); win.visible = true }
	function hide() { win.visible = false }
	function toggle() {
		if (win.visible) hide()
		// The click that closes us (focus grab) is the same click that hits the
		// waybar button: don't immediately reopen.
		else if (Date.now() - closedAt > 300) show()
	}
	onVisibleChanged: if (!visible) closedAt = Date.now()
	Component.onCompleted: win.screen = pickScreen()


	HyprlandFocusGrab {
		windows: [win]
		active: win.visible
		onCleared: win.hide()
	}

	// ---- audio data ---------------------------------------------------
	// Bind every node so properties/volume are readable.
	PwObjectTracker { objects: Pipewire.nodes.values }

	// Playback streams report isSink=true like hardware sinks, so filter on media.class.
	function isApp(n) { return n.isStream && n.audio !== null && n.properties["media.class"] === "Stream/Output/Audio" }
	function isOutput(n) { return !n.isStream && n.isSink && n.audio !== null }
	function count(fn) {
		let c = 0
		for (const n of Pipewire.nodes.values) if (fn(n)) c++
		return c
	}
	function appName(n) {
		const p = n.properties
		return p["application.name"] || n.nickname || n.description || n.name
	}
	function shortDesc(n) {
		return (n.description || n.name)
			.replace(" High Definition Audio Controller", "")
			.replace(" HD Audio Controller", "")
			.replace(" Digital Stereo (HDMI)", " (HDMI)")
			.replace(" Analog Stereo", " (Analog)")
	}
	function setOutput(n) {
		Pipewire.preferredDefaultAudioSink = n
		Quickshell.execDetached([Quickshell.env("HOME") + "/.config/waybar/scripts/audio-output.sh", "set", n.name])
	}

	// ---- UI -----------------------------------------------------------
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

			// ---- master volume ----
			RowLayout {
				Layout.fillWidth: true
				spacing: 10
				property var sink: Pipewire.defaultAudioSink

				Text {
					text: parent.sink && parent.sink.audio && parent.sink.audio.muted ? Theme.volMute : Theme.volHigh
					font.family: Theme.iconFont; font.pixelSize: 20; color: Theme.text
					MouseArea {
						anchors.fill: parent
						onClicked: if (parent.parent.sink && parent.parent.sink.audio)
							parent.parent.sink.audio.muted = !parent.parent.sink.audio.muted
					}
				}
				ColumnLayout {
					Layout.fillWidth: true
					spacing: 0
					Text {
						text: parent.parent.sink ? win.shortDesc(parent.parent.sink) : "No output"
						font.family: Theme.font; font.pixelSize: 12; font.bold: true; color: Theme.text
						elide: Text.ElideRight; Layout.fillWidth: true
					}
					Slider {
						Layout.fillWidth: true
						visible: parent.parent.sink !== null && parent.parent.sink.audio !== null
						value: parent.parent.sink && parent.parent.sink.audio ? parent.parent.sink.audio.volume : 0
						muted: parent.parent.sink && parent.parent.sink.audio ? parent.parent.sink.audio.muted : false
						onMoved: v => { if (parent.parent.sink && parent.parent.sink.audio) parent.parent.sink.audio.volume = v }
					}
				}
				Text {
					text: Math.round((parent.sink && parent.sink.audio ? parent.sink.audio.volume : 0) * 100) + "%"
					font.family: Theme.font; font.pixelSize: 12; color: Theme.dim
					Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight
				}
			}

			// ---- apps ----
			Text {
				text: "APPS"
				font.family: Theme.font; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2
				color: Theme.dim; Layout.topMargin: 6
			}
			Text {
				visible: win.count(win.isApp) === 0
				text: "No app is playing audio"
				font.family: Theme.font; font.pixelSize: 12; color: Theme.dim
				Layout.leftMargin: 2
			}
			Repeater {
				model: Pipewire.nodes
				delegate: RowLayout {
					id: appRow
					required property var modelData
					visible: win.isApp(modelData)
					Layout.fillWidth: true
					spacing: 10

					Text {
						text: appRow.modelData.audio && appRow.modelData.audio.muted ? Theme.volMute : Theme.app
						font.family: Theme.iconFont; font.pixelSize: 16; color: Theme.text
						Layout.preferredWidth: 20; horizontalAlignment: Text.AlignHCenter
						MouseArea {
							anchors.fill: parent
							onClicked: if (appRow.modelData.audio) appRow.modelData.audio.muted = !appRow.modelData.audio.muted
						}
					}
					ColumnLayout {
						Layout.fillWidth: true
						spacing: 0
						Text {
							text: {
								const m = appRow.modelData.properties["media.name"]
								const a = win.appName(appRow.modelData)
								return m && m !== a ? a + "  ·  " + m : a
							}
							font.family: Theme.font; font.pixelSize: 12; font.bold: true; color: Theme.text
							elide: Text.ElideRight; Layout.fillWidth: true
						}
						Slider {
							Layout.fillWidth: true
							value: appRow.modelData.audio ? appRow.modelData.audio.volume : 0
							muted: appRow.modelData.audio ? appRow.modelData.audio.muted : false
							onMoved: v => { if (appRow.modelData.audio) appRow.modelData.audio.volume = v }
						}
					}
					Text {
						text: Math.round((appRow.modelData.audio ? appRow.modelData.audio.volume : 0) * 100) + "%"
						font.family: Theme.font; font.pixelSize: 12; color: Theme.dim
						Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight
					}
				}
			}

			// ---- outputs ----
			Text {
				text: "OUTPUT"
				font.family: Theme.font; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2
				color: Theme.dim; Layout.topMargin: 8
			}
			Repeater {
				model: Pipewire.nodes
				delegate: Rectangle {
					id: outRow
					required property var modelData
					readonly property bool current: Pipewire.defaultAudioSink !== null && Pipewire.defaultAudioSink.id === modelData.id
					visible: win.isOutput(modelData)
					Layout.fillWidth: true
					implicitHeight: 32
					radius: 8
					color: hover.containsMouse ? Theme.panelHover : (current ? Theme.panel : "transparent")

					RowLayout {
						anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
						spacing: 8
						Rectangle {
							width: 8; height: 8; radius: 4
							color: outRow.current ? Theme.accent : "transparent"
							border.color: outRow.current ? Theme.accent : Theme.dim
							border.width: 1
						}
						Text {
							text: win.shortDesc(outRow.modelData)
							font.family: Theme.font; font.pixelSize: 12
							font.bold: outRow.current
							color: Theme.text; elide: Text.ElideRight; Layout.fillWidth: true
						}
						Text {
							visible: outRow.modelData.audio && outRow.modelData.audio.muted
							text: "muted"
							font.family: Theme.font; font.pixelSize: 10; color: Theme.warn
						}
					}
					MouseArea {
						id: hover
						anchors.fill: parent
						hoverEnabled: true
						onClicked: win.setOutput(outRow.modelData)
					}
				}
			}
		}
	}
}
