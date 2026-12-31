// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: BSD-3-Clause

import QtQuick
import QtTest

import Nemo
import Nemo.Filemuncher

// Theme icons are white files: the rows ask for them in the text color, so they show in a light theme too
TestCase {
    id: testCase
    name: "ThemeIcons"
    width: 480
    height: 800
    visible: true
    when: windowShown

    ListView {
        id: fileList
        anchors.fill: parent
        // The icons as DirectoryPage sets them; the picture has no thumbnailer here, so it gets the fallback icon
        model: ListModel {
            ListElement { fileName: "Music"; filePath: "/home/user/Music"; isDir: true; isFile: false
                mimeType: "inode/directory"; fileSize: ""; icon: "image://theme/folder-o" }
            ListElement { fileName: "notes.txt"; filePath: "/home/user/notes.txt"; isDir: false; isFile: true
                mimeType: "text/plain"; fileSize: "5 bytes"; icon: "image://theme/file-o" }
            ListElement { fileName: "a.png"; filePath: "/home/user/a.png"; isDir: false; isFile: true
                mimeType: "image/png"; fileSize: "182 bytes"; icon: "image://nemoThumbnail/file:///home/user/a.png" }
        }
        delegate: FileListDelegate {
            icon: model.icon
            iconColorized: icon.startsWith("image://theme/")
        }
    }

    // The Image of the row that shows the given icon, with or without a color after "?"
    function iconImage(item, icon) {
        if (item instanceof Image && String(item.source).startsWith(icon)) {
            return item
        }
        for (var i = 0; i < item.children.length; i++) {
            var found = iconImage(item.children[i], icon)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_icons_data() {
        return [
            { tag: "folder", row: 0, icon: "image://theme/folder-o" },
            { tag: "file", row: 1, icon: "image://theme/file-o" },
            { tag: "picture without thumbnail", row: 2, icon: "image://theme/file-image-o" }
        ]
    }

    function test_icons(data) {
        tryVerify(function() { return fileList.itemAtIndex(data.row) !== null })
        var row = fileList.itemAtIndex(data.row)
        tryVerify(function() { return iconImage(row, data.icon) !== null }, 5000, "the row shows " + data.icon)
        compare(String(iconImage(row, data.icon).source), data.icon + "?" + Theme.textColor)
    }
}
