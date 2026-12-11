import QtQuick

// Minimal themed slider. value is 0..1; emits moved(v) on drag / wheel.
Item {
	id: root
	property real value: 0
	property bool muted: false
	signal moved(real v)

	implicitHeight: 22

	function clamp(v) { return Math.max(0, Math.min(1, v)) }

	Rectangle {
		id: track
		anchors.verticalCenter: parent.verticalCenter
		width: parent.width
		height: 6
		radius: 3
		color: Theme.track

		Rectangle {
			width: parent.width * root.clamp(root.value)
			height: parent.height
			radius: 3
			color: root.muted ? Theme.dim : Theme.accent
		}
	}

	Rectangle {
		width: 14
		height: 14
		radius: 7
		anchors.verticalCenter: parent.verticalCenter
		x: (root.width - width) * root.clamp(root.value)
		color: root.muted ? Theme.dim : "white"
		visible: area.containsMouse || area.pressed
	}

	MouseArea {
		id: area
		anchors.fill: parent
		hoverEnabled: true
		onPressed: mouse => root.moved(root.clamp(mouse.x / width))
		onPositionChanged: mouse => { if (pressed) root.moved(root.clamp(mouse.x / width)) }
		onWheel: wheel => root.moved(root.clamp(root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)))
	}
}
