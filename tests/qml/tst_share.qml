import QtQuick
import QtTest

import Nemo.Filemuncher

// A file has a share action, a folder has none; the share page gets the URL and the MIME type of the file
TestCase {
    id: testCase
    name: "Share"
    width: 480
    height: 800
    visible: true
    when: windowShown

    ListView {
        id: fileList
        anchors.fill: parent
        model: ListModel {
            ListElement { fileName: "Pictures"; filePath: "/home/user/Pictures"; isDir: true; isFile: false
                mimeType: "inode/directory"; fileSize: "" }
            ListElement { fileName: "a b#1%.png"; filePath: "/home/user/Pictures/a b#1%.png"; isDir: false
                isFile: true; mimeType: "image/png"; fileSize: "182 bytes" }
        }
        delegate: FileListDelegate {}
    }

    SignalSpy {
        id: shareSpy
        signalName: "whantShare"
    }

    function findItem(item, test) {
        if (test(item)) {
            return item
        }
        for (var i = 0; i < item.children.length; i++) {
            var found = findItem(item.children[i], test)
            if (found) {
                return found
            }
        }
        return null
    }

    function shareButton(row) {
        return findItem(fileList.itemAtIndex(row), function(item) {
            return String(item.iconSource).endsWith("/share-alt")
        })
    }

    function test_folderHasNoShareAction() {
        tryVerify(function() { return fileList.itemAtIndex(0) !== null })
        var button = shareButton(0)
        verify(button === null || !button.visible, "a folder has no share action")
    }

    function test_fileShares() {
        tryVerify(function() { return fileList.itemAtIndex(1) !== null })
        var button = shareButton(1)
        verify(button !== null, "a file has a share action")
        verify(button.visible)
        shareSpy.target = fileList.itemAtIndex(1)
        button.clicked()
        compare(shareSpy.count, 1)
        compare(shareSpy.signalArguments[0][0], "/home/user/Pictures/a b#1%.png")
        compare(shareSpy.signalArguments[0][1], "image/png")
    }

    function textItem(row, text) {
        return findItem(fileList.itemAtIndex(row), function(item) { return item.text === text && item.visible })
    }

    // The size of the file stays clear of the name, also when the actions of the row are open
    function test_sizeBesideName() {
        tryVerify(function() { return fileList.itemAtIndex(1) !== null })
        var row = fileList.itemAtIndex(1)
        mousePress(row, row.width / 2, row.height / 2)
        wait(1500)
        mouseRelease(row, row.width / 2, row.height / 2)
        var button = shareButton(1)
        tryVerify(function() { return button.mapToItem(testCase, 0, 0).x >= 0 }, 2000, "the actions are open")
        wait(500)
        var name = textItem(1, "a b#1%.png")
        var size = textItem(1, "182 bytes")
        verify(name !== null && size !== null)
        var namePos = name.mapToItem(testCase, 0, 0)
        var sizePos = size.mapToItem(testCase, 0, 0)
        var overlapX = namePos.x < sizePos.x + size.contentWidth && sizePos.x < namePos.x + name.contentWidth
        var overlapY = namePos.y < sizePos.y + size.contentHeight && sizePos.y < namePos.y + name.contentHeight
        verify(!(overlapX && overlapY), "the size covers the name")
    }

    function test_sharePage() {
        var component = Qt.createComponent(Qt.resolvedUrl("../../src/qml/SharePage.qml"))
        compare(component.status, Component.Ready, component.errorString())
        var page = createTemporaryObject(component, testCase,
                                         {"filePath": "/home/user/Pictures/a b#1%.png", "mimeType": "image/png"})
        var sheet = findItem(page, function(item) { return String(item).startsWith("ShareSheet") })
        verify(sheet !== null, "the page has a share sheet")
        compare(sheet.resources.length, 1)
        compare(sheet.resources[0].url, "file:///home/user/Pictures/a%20b%231%25.png")
        compare(sheet.resources[0].mimeType, "image/png")
    }
}
