
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property var items: []
    property bool loading: false

    signal historyRequested()

    function refresh() {
        loading = true
        listProcess.exec(["cliphist", "list"])
    }

    function parseItems(output) {
        const parsed = []

        for (const line of output.split("\n")) {
            if (line.trim() === "")
                continue

            const separator = line.indexOf("\t")
            if (separator === -1)
                continue

            const id = Number(line.slice(0, separator))
            if (!Number.isFinite(id))
                continue

            const content = line.slice(separator + 1)
            const isImage = /binary data|image\//i.test(content)

            parsed.push({
                id: id,
                content: content,
                preview: isImage
                    ? "[image]"
                    : content.replace(/\\n/g, " ").replace(/\s+/g, " ").trim(),
                isImage: isImage
            })
        }

        items = parsed
        loading = false
    }

    function copyItem(id) {
        Quickshell.execDetached([
            "sh",
            "-c",
            'cliphist decode "$1" | wl-copy',
            "cliphist-copy",
            String(id)
        ])
    }

    function deleteItem(id) {
        deleteProcess.exec([
            "sh",
            "-c",
            'printf "%s\\n" "$1" | cliphist delete',
            "cliphist-delete",
            String(id)
        ])
    }

    function clear() {
        clearProcess.exec(["cliphist", "wipe"])
    }

    Process {
        id: listProcess

        command: ["cliphist", "list"]

        stdout: StdioCollector {
            onStreamFinished: root.parseItems(this.text)
        }

        onExited: (exitCode) => {
            root.loading = false
        }
    }

    Process {
        id: deleteProcess

        onExited: (exitCode) => root.refresh()
    }

    Process {
        id: clearProcess

        onExited: (exitCode) => root.refresh()
    }
}
