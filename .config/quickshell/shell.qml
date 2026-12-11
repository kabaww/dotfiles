import Quickshell
import Quickshell.Io

// Popups are toggled over IPC, e.g. from waybar:
//   qs ipc call mixer toggle      qs ipc call power toggle
// (Avoid a function named "show": it collides with the `qs ipc show` subcommand.)
ShellRoot {
	Mixer { id: mixer }
	PowerMenu { id: power }
	ClipboardMenu { id: clipboard }
	BluetoothMenu { id: bluetooth }

	IpcHandler {
		target: "mixer"
		function toggle(): void { mixer.toggle() }
		function open(): void { mixer.show() }
		function close(): void { mixer.hide() }
	}

	IpcHandler {
		target: "power"
		function toggle(): void { power.toggle() }
		function open(): void { power.open() }
		function close(): void { power.close() }
	}

	IpcHandler {
		target: "clipboard"
		function toggle(): void { clipboard.toggle() }
		function open(): void { clipboard.show() }
		function close(): void { clipboard.hide() }
	}

	IpcHandler {
		target: "bluetooth"
		function toggle(): void { bluetooth.toggle() }
		function open(): void { bluetooth.show() }
		function close(): void { bluetooth.hide() }
	}
}
