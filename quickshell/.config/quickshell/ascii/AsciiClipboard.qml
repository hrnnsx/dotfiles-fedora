
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    id: root

    readonly property int cols: 52
    readonly property int listRows: 12

    readonly property var results: {
        const query = input.text.trim().toLowerCase()

        if (query === "")
            return Clipboard.items

        return Clipboard.items.filter(item =>
            item.preview.toLowerCase().includes(query)
        )
    }

    function toggle(screenName) {
        if (visible) {
            visible = false
            return
        }

        screen = [...Quickshell.screens].find(
            s => s.name === screenName
        ) ?? Quickshell.screens[0]

        input.text = ""
        list.currentIndex = 0
        visible = true
        Clipboard.refresh()
        input.forceActiveFocus()
    }

    function selectItem(item) {
        if (!item)
            return

        Clipboard.copyItem(item.id)
        visible = false
    }

    visible: false

    anchors {
        top: true
        left: true
    }

    margins {
        top: 4
        left: 9
    }

    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "asciibar-clipboard"
    WlrLayershell.keyboardFocus: visible
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None

    implicitWidth: box.width
    implicitHeight: box.height

    Connections {
        target: Clipboard

        function onHistoryRequested() {
            root.toggle(Hyprland.focusedMonitor?.name ?? "")
        }
    }

    HyprlandFocusGrab {
        active: root.visible
        windows: [root]

        onCleared: root.visible = false
    }

    Box {
        id: box

        cols: root.cols
        rows: root.listRows + 6
        title: "clipboard " + Clipboard.items.length

        AsciiText {
            x: 2 * Ascii.cw
            y: Ascii.ch

            text: ">"
            color: Ascii.acc
        }

        TextInput {
            id: input

            x: 4 * Ascii.cw
            y: Ascii.ch

            width: (root.cols - 6) * Ascii.cw
            height: Ascii.ch

            verticalAlignment: TextInput.AlignVCenter

            color: Ascii.fg
            selectionColor: Ascii.acc
            selectedTextColor: Ascii.bg

            font.family: Ascii.family
            font.pixelSize: Ascii.pixelSize

            clip: true

            Keys.onEscapePressed: root.visible = false

            Keys.onUpPressed: {
                list.currentIndex = Math.max(
                    0,
                    list.currentIndex - 1
                )
            }

            Keys.onDownPressed: {
                list.currentIndex = Math.min(
                    list.count - 1,
                    list.currentIndex + 1
                )
            }

            Keys.onReturnPressed: {
                root.selectItem(root.results[list.currentIndex])
            }

            Keys.onEnterPressed: {
                root.selectItem(root.results[list.currentIndex])
            }

            Keys.onDeletePressed: {
                const item = root.results[list.currentIndex]
                if (item)
                    Clipboard.deleteItem(item.id)
            }

            onTextChanged: list.currentIndex = 0
        }

        AsciiText {
            x: 4 * Ascii.cw
            y: Ascii.ch

            visible: input.text === ""
            text: "search clipboard..."
            color: Ascii.dim
        }

        Repeater {
            model: [2, root.listRows + 3]

            delegate: AsciiText {
                required property int modelData

                y: modelData * Ascii.ch
                text: "├" + "─".repeat(root.cols - 2) + "┤"
                color: Ascii.frame
            }
        }

        ListView {
            id: list

            x: Ascii.cw
            y: 3 * Ascii.ch

            width: (root.cols - 2) * Ascii.cw
            height: root.listRows * Ascii.ch

            clip: true
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0

            model: root.results

            delegate: Item {
                id: entry

                required property var modelData
                required property int index

                readonly property bool current: ListView.isCurrentItem

                width: list.width
                height: Ascii.ch

                Rectangle {
                    anchors.fill: parent
                    visible: entry.current
                    color: Ascii.acc
                }

                AsciiText {
                    x: Ascii.cw
                    width: parent.width - 2 * Ascii.cw

                    elide: Text.ElideRight

                    text: (entry.current ? "▸ " : "  ")
                        + (entry.modelData.isImage
                            ? "[image] "
                            : "")
                        + entry.modelData.preview

                    color: entry.current ? Ascii.bg : Ascii.fg
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true

                    onEntered: list.currentIndex = entry.index

                    onClicked: root.selectItem(entry.modelData)
                }
            }
        }

        AsciiText {
            x: 2 * Ascii.cw
            y: 3 * Ascii.ch

            visible: root.results.length === 0

            text: Clipboard.loading
                ? "loading..."
                : input.text.trim() !== ""
                    ? "no matching entries"
                    : "clipboard is empty"

            color: Ascii.dim
        }

        Row {
            x: 2 * Ascii.cw
            y: (root.listRows + 4) * Ascii.ch

            spacing: 3 * Ascii.cw

            AsciiText {
                text: "clear all"
                color: Ascii.dim

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true

                    onEntered: parent.color = Ascii.red
                    onExited: parent.color = Ascii.dim
                    onClicked: Clipboard.clear()
                }
            }

            AsciiText {
                text: "refresh"
                color: Ascii.dim

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true

                    onEntered: parent.color = Ascii.acc
                    onExited: parent.color = Ascii.dim
                    onClicked: Clipboard.refresh()
                }
            }
        }

        AsciiText {
            x: (root.cols - 5) * Ascii.cw
            y: (root.listRows + 4) * Ascii.ch

            text: "esc"
            color: Ascii.dim

            MouseArea {
                anchors.fill: parent
                onClicked: root.visible = false
            }
        }
    }
}
