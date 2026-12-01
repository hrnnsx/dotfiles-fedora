import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import Quickshell.Networking
import Quickshell.Bluetooth
import qs.ascii
import qs.services

ShellRoot {
    Variants {
        model: Quickshell.screens

        delegate: AsciiBar {}
    }

    AsciiToasts {}
    AsciiOsd {}
    AsciiLauncher {}
    AsciiHistory {}
    AsciiClipboard {}
    AsciiConnectivity {}

    IpcHandler {
        target: "clipboard"

        function toggle(): void {
	    Clipboard.historyRequested()
        }
    }

    IpcHandler {
        target: "startmenu"

        function toggle(): void {
            Popups.startMenuRequested(Hyprland.focusedMonitor?.name ?? "")
        }
    }

    IpcHandler {
        target: "notifications"

        function toggleDnd(): void {
            Notifs.dnd = !Notifs.dnd
        }

        function clear(): void {
            Notifs.clear()
        }

        function history(): void {
            Notifs.historyRequested()
        }
    }

    IpcHandler {
        target: "connectivity"

        function toggleWifi(): void {
            Networking.wifiEnabled = !Networking.wifiEnabled
        }

        function toggleBluetooth(): void {
            if (Bluetooth.defaultAdapter)
                Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled
        }
    }
}
