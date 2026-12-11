pragma Singleton
import QtQuick

// Shared look. Colours match ~/.config/waybar/styles/base.css.
QtObject {
	readonly property color bg: Qt.rgba(0 / 255, 31 / 255, 48 / 255, 0.94)
	readonly property color panel: Qt.rgba(1, 1, 1, 0.06)
	readonly property color panelHover: Qt.rgba(1, 1, 1, 0.12)
	readonly property color border: Qt.rgba(1, 1, 1, 0.10)
	readonly property color accent: "#00dafc"
	readonly property color warn: "#ffcc66"
	readonly property color crit: "#ff6699"
	readonly property color text: "#ffffff"
	readonly property color dim: Qt.rgba(1, 1, 1, 0.6)
	readonly property color track: Qt.rgba(1, 1, 1, 0.16)

	readonly property string font: "SF Pro Display"
	readonly property string iconFont: "JetBrainsMono Nerd Font"

	// Nerd Font (Material Design) glyphs are outside the BMP: build from code points.
	function icon(cp) { return String.fromCodePoint(cp) }
	readonly property string volHigh: icon(0xF057E)
	readonly property string volMute: icon(0xF075F)
	readonly property string app: icon(0xF0387)
	readonly property string power: icon(0xF0425)
	readonly property string lock: icon(0xF033E)
	readonly property string logout: icon(0xF0343)
	readonly property string sleep: icon(0xF04B2)
	readonly property string hibernate: icon(0xF0904)
	readonly property string restart: icon(0xF0709)
}
