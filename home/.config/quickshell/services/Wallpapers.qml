// Wallpapers: the images in ~/Pictures/Wallpapers, the one in use, and
// applying a new one. awww draws it and wallust picks the tint from it. Both run only when a wallpaper is applied.
pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

import qs.theme

Singleton {
    id: root

    readonly property string folder: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    // Written by wallust (see ~/.config/wallust/wallust.toml).
    readonly property string tintFile: Quickshell.env("HOME") + "/.cache/hakuna/tint.txt"

    // [{ path, name, animated }] in alphabetical order.
    readonly property var images: {
        const list = []
        for (let i = 0; i < files.count; i++) {
            const name = files.get(i, "fileName")
            list.push({
                path: files.get(i, "filePath"),
                name: name.replace(/\.[^.]+$/, ""),
                animated: /\.gif$/i.test(name)
            })
        }
        return list
    }
    property string current: ""
    readonly property int currentIndex: root.images.findIndex(image => image.path === root.current)

    // The cats' own wallpapers keep the theme's tint; the rest use wallust's.
    readonly property color tint: {
        const name = root.current.toLowerCase()
        if (name.includes("timon"))
            return Theme.tintTimon
        if (name.includes("zimba"))
            return Theme.tintZimba
        const fromWallust = tintView.text().trim()
        return /^#[0-9a-f]{6}$/i.test(fromWallust) ? fromWallust : Theme.tintTimon
    }

    // Apply `path` at once. The selector draws its own transition on top,
    // so awww does not animate (its transition would sit behind the windows).
    function apply(path: string): void {
        root.current = path
        awww.command = ["awww", "img", path, "--transition-type", "none"]
        awww.running = true
        wallust.command = ["wallust", "run", "--quiet", path]
        wallust.running = true
    }

    FolderListModel {
        id: files

        folder: "file://" + root.folder
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif"]
        caseSensitive: false
        showDirs: false
        sortField: FolderListModel.Name
    }

    FileView {
        id: tintView

        path: root.tintFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    // Ask awww which image it shows (it restores the last one on login).
    Process {
        running: true
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/image: (.+)$/m)
                if (match)
                    root.current = match[1].trim()
            }
        }
    }

    Process {
        id: awww
    }

    Process {
        id: wallust
    }
}
