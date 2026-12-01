pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property color bg: "{{colors.surface.default.hex}}"
    readonly property color fg: "{{colors.on_surface.default.hex}}"
    readonly property color bright: "{{colors.on_surface.default.hex}}"
    readonly property color dim: "{{colors.outline.default.hex}}"
    readonly property color frame: "{{colors.outline_variant.default.hex}}"
    readonly property color line: "{{colors.surface_variant.default.hex}}"
    readonly property color acc: "{{colors.primary.default.hex}}"
    readonly property color red: "{{colors.error.default.hex}}"
    readonly property color mint: "{{colors.tertiary.default.hex}}"
}
